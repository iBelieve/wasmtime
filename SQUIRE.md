# Squire's Wasmtime

This branch, `squire_patched`, is Wasmtime as [Squire OS](https://github.com/iBelieve/squire)
uses it: an upstream release with a few patches on top, one commit each.

    git log <release tag>..squire_patched    # the patches

Squire pins one of the `squire-X.Y.Z` tags in this fork (its root
`Cargo.toml`, `[patch.crates-io]`), never the branch itself, so every Squire
commit keeps building whatever happens to the branch later. A patch added on
top of the same release gets the next `squire-X.Y.Z-N` tag (`-2`, `-3`, ...).

## Patches

- `Config::winch_callable`: lets an engine without a compiler (Squire's
  `no_std` kernel) load code that Winch compiled.
- Winch inlines fused adapters' `enter-sync-call` and `exit-sync-call`, as
  Cranelift does, instead of calling the host for every cross-component call.
- A call the host makes starts without yielding to the executor first. Wasmtime
  52 made it yield, so a call over one of Squire's kernel links waited for a
  time slice of every busy task (about 2 ms instead of 26 us).
- `Val::PackedList`: a `list` of numbers that is lifted dynamically (as Squire's
  kernel links do) is one block of bytes instead of a `Val` per element.
- `Config::wasm_multibyte_array_access`: Cranelift compiles the loads and stores
  of GC arrays' bytes from the [multibyte-array-access] proposal, so that
  Squire's compiled code copies between `Bytes` and linear memory 16 bytes at a
  time. Drop this patch once Wasmtime implements the proposal itself.
- Fused adapters copy a `list` of integers or floats from one component's memory
  to the other's with one `memory.copy`, not an element at a time.
- Objects of the copying collector take less room: their data starts right after
  the 12 bytes the header uses, not at 16, and they are aligned to 8 bytes, not
  16. This changes the expected output of many `tests/disas` files: after a
  rebase, write them again with `WASMTIME_TEST_BLESS=1 cargo test --test disas`.
- Where accesses to the GC heap are not checked against its size (its addresses
  are reserved, as in Squire's kernel), Cranelift gets to an array's element
  without working out the size of the whole array first: a sum of 32 bits stays
  in the heap or its guard even if the array's length is corrupt. That is about
  ten instructions less for each access. It changes the expected output of
  `tests/disas` files too.

[multibyte-array-access]: https://github.com/WebAssembly/multibyte-array-access

## Moving to a new Wasmtime release

1. Fetch upstream's tags: `git fetch upstream --tags`.
2. Rebase this branch onto the release: `git rebase --onto vX.Y.Z vOLD squire_patched`
   (fix conflicts patch by patch).
3. In Squire, point `[patch.crates-io]` at the new commit, bump the exact
   Wasmtime, Cranelift and Winch versions in its `Cargo.toml` files, and run
   `tools/check.sh`.
4. Tag the branch `squire-X.Y.Z`, push the branch (`--force-with-lease`)
   and the tag, and point Squire at the tag.

Keep every `squire-*` tag: old Squire commits build from them.
