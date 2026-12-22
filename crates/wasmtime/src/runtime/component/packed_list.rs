use crate::component::Val;
use crate::component::func::{LiftContext, LowerContext};
use crate::prelude::*;
use alloc::sync::Arc;
use core::fmt;
use wasmtime_environ::component::InterfaceType;

/// A `list` of numbers whose elements are packed as they are in linear
/// memory, rather than each in a [`Val`] of its own.
///
/// This is how a `list` of integers or floats that is lifted out of a
/// component dynamically is represented, in [`Val::PackedList`]. Lifting,
/// lowering and cloning one are each at most a single copy of its bytes.
#[derive(Clone)]
pub struct PackedList {
    /// One of the types that [`element_size`] knows.
    element: InterfaceType,
    /// The elements in the canonical ABI's format: little-endian, with no
    /// padding.
    bytes: Arc<TryVec<u8>>,
}

/// The size of a number of type `ty` in linear memory, or `None` if `ty` is
/// not a type whose values a [`PackedList`] holds: one where every bit pattern
/// is a value.
fn element_size(ty: &InterfaceType) -> Option<usize> {
    match ty {
        InterfaceType::U8 | InterfaceType::S8 => Some(1),
        InterfaceType::U16 | InterfaceType::S16 => Some(2),
        InterfaceType::U32 | InterfaceType::S32 | InterfaceType::Float32 => Some(4),
        InterfaceType::U64 | InterfaceType::S64 | InterfaceType::Float64 => Some(8),
        _ => None,
    }
}

impl PackedList {
    /// Whether a `list` of `element` is lifted to a `PackedList`.
    pub(crate) fn can_hold(element: &InterfaceType) -> bool {
        element_size(element).is_some()
    }

    /// Lifts the list of `element` whose bytes are at `ptr..ptr + size`, which
    /// must be aligned, in bounds, and a whole number of elements. Fails if
    /// there is no memory for them on the host: the guest decides how much.
    pub(crate) fn load(
        cx: &mut LiftContext<'_>,
        element: InterfaceType,
        ptr: usize,
        size: usize,
    ) -> Result<PackedList> {
        debug_assert!(Self::can_hold(&element));
        let mut bytes = TryVec::new();
        bytes.reserve_exact(size)?;
        bytes.extend_from_slice(&cx.memory()[ptr..][..size])?;
        Ok(PackedList {
            element,
            bytes: try_new::<Arc<_>>(bytes)?,
        })
    }

    /// Lowers this into a new allocation, as a list of `element`. Returns its
    /// pointer and its length in elements.
    pub(crate) fn lower<T>(
        &self,
        cx: &mut LowerContext<'_, T>,
        element: InterfaceType,
    ) -> Result<(usize, usize)> {
        if element != self.element {
            bail!("type mismatch: expected a list of another type of number");
        }
        let align = cx.types.canonical_abi(&element).align32;
        let ptr = cx.realloc(0, 0, align, self.bytes.len())?;
        cx.as_slice_mut()[ptr..][..self.bytes.len()].copy_from_slice(&self.bytes);
        Ok((ptr, self.len()))
    }

    fn element_size(&self) -> usize {
        element_size(&self.element).unwrap()
    }

    /// The number of elements in this list.
    pub fn len(&self) -> usize {
        self.bytes.len() / self.element_size()
    }

    /// Whether this list has no elements.
    pub fn is_empty(&self) -> bool {
        self.bytes.is_empty()
    }

    /// The elements of this list, each as a [`Val`].
    pub fn iter(&self) -> impl ExactSizeIterator<Item = Val> + '_ {
        macro_rules! val {
            ($case:ident, $ty:ty, $bytes:ident) => {
                Val::$case(<$ty>::from_le_bytes($bytes.try_into().unwrap()))
            };
        }
        self.bytes
            .chunks_exact(self.element_size())
            .map(|bytes| match self.element {
                InterfaceType::U8 => val!(U8, u8, bytes),
                InterfaceType::S8 => val!(S8, i8, bytes),
                InterfaceType::U16 => val!(U16, u16, bytes),
                InterfaceType::S16 => val!(S16, i16, bytes),
                InterfaceType::U32 => val!(U32, u32, bytes),
                InterfaceType::S32 => val!(S32, i32, bytes),
                InterfaceType::U64 => val!(U64, u64, bytes),
                InterfaceType::S64 => val!(S64, i64, bytes),
                InterfaceType::Float32 => val!(Float32, f32, bytes),
                InterfaceType::Float64 => val!(Float64, f64, bytes),
                _ => unreachable!(),
            })
    }
}

impl fmt::Debug for PackedList {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_list().entries(self.iter()).finish()
    }
}

/// Elements are compared as [`Val`]s are.
impl PartialEq for PackedList {
    fn eq(&self, other: &Self) -> bool {
        self.iter().eq(other.iter())
    }
}

impl PartialEq<[Val]> for PackedList {
    fn eq(&self, other: &[Val]) -> bool {
        self.len() == other.len() && self.iter().zip(other).all(|(a, b)| a == *b)
    }
}
