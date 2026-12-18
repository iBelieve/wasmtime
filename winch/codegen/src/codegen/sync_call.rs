//! Inline translation of the component model's `{enter,exit}-sync-call`
//! intrinsics, which fused adapters call around a synchronous call into
//! another component instance.
//!
//! This mirrors `wasmtime-cranelift`'s `component_sync_call.rs`: rather than
//! call out to the host to do the task bookkeeping that entering a sync call
//! entails, the adapter pushes a `VMDeferredThread` in its own stack frame and
//! publishes it as the store's current thread. The host only promotes it into a
//! real `GuestTask` if it ever needs one (see
//! `StoreOpaque::force_current_thread`), and `exit` only calls out to the host
//! if it did. The layout and the save, zero and restore of the
//! `context.{get,set}` slots must match Cranelift's code and the host's.
//!
//! The deferred thread lives in a slot that the [`Frame`](crate::frame::Frame)
//! sets aside in every function of a module that imports `enter-sync-call`, so
//! that its address is fixed for the whole call whatever the value stack does.
//! A fused adapter has at most one sync call in flight, so one slot suffices.

use super::{Callee, CodeGen, Emission, FnCall};
use crate::{
    Result,
    abi::{ABI, vmctx},
    masm::{IntCmpKind, MacroAssembler, OperandSize, RegImm},
    reg::{Reg, writable},
};
use wasmtime_environ::{
    FactInlineIntrinsic, FuncIndex, KnownFunc, ModuleTranslation, NUM_COMPONENT_CONTEXT_SLOTS,
    PtrSize, Tunables,
};

/// Returns the size of a `VMDeferredThread`, if functions of `translation` need
/// a slot for one: that is, if the module is a fused adapter module that
/// imports `enter-sync-call` and concurrency support is on (deferred threads
/// only exist then).
pub(crate) fn deferred_thread_size(
    translation: &ModuleTranslation,
    tunables: &Tunables,
    ptr: impl PtrSize,
) -> Option<u32> {
    let imports_enter = translation.known_imported_functions.values().any(|known| {
        matches!(
            known,
            Some(KnownFunc::FactIntrinsic(FactInlineIntrinsic::EnterSyncCall))
        )
    });
    (tunables.concurrency_support && imports_enter)
        .then(|| u32::from(ptr.vm_deferred_thread().size()))
}

/// Offsets of the `VMStoreContext` and `VMDeferredThread` fields that the
/// inline sync call code uses.
struct Offsets {
    current_thread: u32,
    component_context: u32,
    lazy_lenders_len: u32,
    parent: u32,
    callee_async: u32,
    callee_instance: u32,
    saved_context: u32,
    lazy_lenders_start: u32,
}

impl Offsets {
    fn new(ptr: &impl PtrSize) -> Self {
        let store = ptr.vm_store_context();
        let thread = ptr.vm_deferred_thread();
        Self {
            current_thread: store.current_thread().into(),
            component_context: store.component_context().into(),
            lazy_lenders_len: store.lazy_lenders_len().into(),
            parent: thread.parent().into(),
            callee_async: thread.callee_async().into(),
            callee_instance: thread.callee_instance().into(),
            saved_context: thread.saved_context().into(),
            lazy_lenders_start: thread.lazy_lenders_start().into(),
        }
    }
}

impl<'a, 'translation, 'data, M> CodeGen<'a, 'translation, 'data, M, Emission>
where
    M: MacroAssembler,
{
    /// Emits a call to the imported function `index` inline if it is a sync
    /// call intrinsic that Winch inlines, returning whether it did.
    pub(crate) fn emit_inline_sync_call(&mut self, index: FuncIndex) -> Result<bool> {
        let Some(slot) = self.context.frame.deferred_thread_slot else {
            return Ok(false);
        };
        match self.env.translation.known_imported_functions[index] {
            Some(KnownFunc::FactIntrinsic(FactInlineIntrinsic::EnterSyncCall)) => {
                self.emit_enter_sync_call(slot)?;
                Ok(true)
            }
            Some(KnownFunc::FactIntrinsic(FactInlineIntrinsic::ExitSyncCall)) => {
                self.emit_exit_sync_call(slot, index)?;
                Ok(true)
            }
            _ => Ok(false),
        }
    }

    /// Loads the deferred thread's address and the `VMStoreContext` pointer
    /// into fresh registers.
    fn deferred_thread_and_store(&mut self, slot: crate::abi::LocalSlot) -> Result<(Reg, Reg)> {
        let thread = self.context.any_gpr(self.masm)?;
        let addr = self.masm.local_address(&slot)?;
        self.masm
            .compute_addr(addr, writable!(thread), OperandSize::S64)?;

        let store = self.context.any_gpr(self.masm)?;
        let store_context = u32::from(self.env.vmoffsets.ptr.vmctx().store_context());
        self.masm.load_ptr(
            self.masm.address_at_reg(vmctx!(M), store_context)?,
            writable!(store),
        )?;
        Ok((thread, store))
    }

    /// Copies a pointer-sized or 32-bit value between two addresses by way of
    /// `tmp`.
    fn copy(
        &mut self,
        (src, src_offset): (Reg, u32),
        (dst, dst_offset): (Reg, u32),
        tmp: Reg,
        size: OperandSize,
    ) -> Result<()> {
        self.masm.load(
            self.masm.address_at_reg(src, src_offset)?,
            writable!(tmp),
            size,
        )?;
        self.masm
            .store(tmp.into(), self.masm.address_at_reg(dst, dst_offset)?, size)
    }

    /// Translates `enter-sync-call`, whose `callee_async` and
    /// `callee_instance` arguments are on the value stack: records them in the
    /// frame's `VMDeferredThread` along with the caller's thread and context
    /// slots, zeroes the context slots for the callee, and publishes the
    /// deferred thread as the store's current thread.
    fn emit_enter_sync_call(&mut self, slot: crate::abi::LocalSlot) -> Result<()> {
        let callee_instance = self.context.pop_to_reg(self.masm, None)?;
        let callee_async = self.context.pop_to_reg(self.masm, None)?;
        let (thread, store) = self.deferred_thread_and_store(slot)?;
        let tmp = self.context.any_gpr(self.masm)?;
        let o = Offsets::new(&self.env.vmoffsets.ptr);
        let word = OperandSize::from_bytes(<M::ABI as ABI>::word_bytes());

        // Link the previous current thread in as this frame's parent.
        self.copy((store, o.current_thread), (thread, o.parent), tmp, word)?;

        // Record the deferred `enter_sync_call` arguments.
        self.masm.store(
            callee_async.reg.into(),
            self.masm.address_at_reg(thread, o.callee_async)?,
            OperandSize::S32,
        )?;
        self.masm.store(
            callee_instance.reg.into(),
            self.masm.address_at_reg(thread, o.callee_instance)?,
            OperandSize::S32,
        )?;
        self.context.free_reg(callee_async);
        self.context.free_reg(callee_instance);

        // Save the caller's context slots into the frame and reset the live
        // values to 0 for the freshly-entered (deferred) thread.
        for i in 0..u32::try_from(NUM_COMPONENT_CONTEXT_SLOTS).unwrap() {
            let live = o.component_context + 4 * i;
            self.copy(
                (store, live),
                (thread, o.saved_context + 4 * i),
                tmp,
                OperandSize::S32,
            )?;
            self.masm.store(
                RegImm::i32(0),
                self.masm.address_at_reg(store, live)?,
                OperandSize::S32,
            )?;
        }

        // Record where this frame's lazy lends will start, so that `exit` can
        // discard them and the host can find exactly this frame's entries if
        // it has to promote them into real lends.
        self.copy(
            (store, o.lazy_lenders_len),
            (thread, o.lazy_lenders_start),
            tmp,
            word,
        )?;

        // Publish the deferred thread as the store's current thread.
        self.masm.store(
            thread.into(),
            self.masm.address_at_reg(store, o.current_thread)?,
            word,
        )?;

        self.context.free_reg(tmp);
        self.context.free_reg(store);
        self.context.free_reg(thread);
        Ok(())
    }

    /// Translates `exit-sync-call`, the counterpart to `enter-sync-call`.
    ///
    /// If the frame's deferred thread is still the store's current thread,
    /// meaning nothing forced it into a real one, it is popped, its lazy lends
    /// discarded, and the caller's context slots restored inline. Otherwise
    /// the host has state to tear down, so this calls the imported
    /// `exit-sync-call` intrinsic, `index`, as it would without inlining.
    fn emit_exit_sync_call(&mut self, slot: crate::abi::LocalSlot, index: FuncIndex) -> Result<()> {
        // Spill first, so that the machine stack is the same on both paths:
        // the call on the slow path would otherwise spill on that path only.
        self.context.spill(self.masm)?;

        let (thread, store) = self.deferred_thread_and_store(slot)?;
        let tmp = self.context.any_gpr(self.masm)?;
        let o = Offsets::new(&self.env.vmoffsets.ptr);
        let word = OperandSize::from_bytes(<M::ABI as ABI>::word_bytes());
        let slow = self.masm.get_label()?;
        let done = self.masm.get_label()?;

        self.masm.load(
            self.masm.address_at_reg(store, o.current_thread)?,
            writable!(tmp),
            word,
        )?;
        self.masm
            .branch(IntCmpKind::Ne, tmp, thread.into(), slow, word)?;

        // Fast path: pop the deferred thread and restore the caller's context.
        self.copy((thread, o.parent), (store, o.current_thread), tmp, word)?;
        // Discard the lazy lends this frame recorded: they were never
        // materialized, so resetting the length is all it takes.
        self.copy(
            (thread, o.lazy_lenders_start),
            (store, o.lazy_lenders_len),
            tmp,
            word,
        )?;
        for i in 0..u32::try_from(NUM_COMPONENT_CONTEXT_SLOTS).unwrap() {
            self.copy(
                (thread, o.saved_context + 4 * i),
                (store, o.component_context + 4 * i),
                tmp,
                OperandSize::S32,
            )?;
        }
        self.masm.jmp(done)?;

        self.context.free_reg(tmp);
        self.context.free_reg(store);
        self.context.free_reg(thread);

        // Slow path: the thread was promoted to a real one, so the host does
        // the equivalent teardown.
        self.masm.bind(slow)?;
        FnCall::emit::<M>(
            &mut self.env,
            self.masm,
            &mut self.context,
            Callee::Import(index),
        )?;

        self.masm.bind(done)?;
        Ok(())
    }
}
