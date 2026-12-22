;;! component_model_memory64 = true
;;! memory64 = true
;;! multi_memory = true
;;! bulk_memory = true

;; Lists of numbers go from one component's memory to another's in one copy.

(component definition $C
  (component $A
    (core module $m
      (memory (export "memory") 1)
      (global $next (mut i32) (i32.const 1024))
      ;; Allocates upwards, so that lists land at different places.
      (func (export "realloc") (param i32 i32 i32 i32) (result i32)
        (local $at i32)
        (local.set $at (i32.and
          (i32.add (global.get $next) (i32.sub (local.get 2) (i32.const 1)))
          (i32.sub (i32.const 0) (local.get 2))))
        (global.set $next (i32.add (local.get $at) (local.get 3)))
        (local.get $at))
      (func (export "sum-u8") (param $at i32) (param $len i32) (result i32) (local $sum i32)
        (block (loop
          (br_if 1 (i32.eqz (local.get $len)))
          (local.set $sum (i32.add (local.get $sum) (i32.load8_u (local.get $at))))
          (local.set $at (i32.add (local.get $at) (i32.const 1)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br 0)))
        (local.get $sum))
      (func (export "sum-f64") (param $at i32) (param $len i32) (result f64) (local $sum f64)
        (block (loop
          (br_if 1 (i32.eqz (local.get $len)))
          (local.set $sum (f64.add (local.get $sum) (f64.load (local.get $at))))
          (local.set $at (i32.add (local.get $at) (i32.const 8)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br 0)))
        (local.get $sum)))
    (core instance $i (instantiate $m))
    (func (export "sum-u8") (param "x" (list u8)) (result u32)
      (canon lift (core func $i "sum-u8") (memory (core memory $i "memory")) (realloc (core func $i "realloc"))))
    (func (export "sum-f64") (param "x" (list f64)) (result f64)
      (canon lift (core func $i "sum-f64") (memory (core memory $i "memory")) (realloc (core func $i "realloc")))))

  (component $B
    (import "sum-u8" (func $sum-u8 (param "x" (list u8)) (result u32)))
    (import "sum-f64" (func $sum-f64 (param "x" (list f64)) (result f64)))
    (core module $libc
      (memory (export "memory") 1)
      (data (i32.const 3) "\01\02\03\ff")
      ;; 1.5 and 2.25
      (data (i32.const 16) "\00\00\00\00\00\00\f8\3f\00\00\00\00\00\00\02\40"))
    (core instance $libc (instantiate $libc))
    (core func $sum-u8 (canon lower (func $sum-u8) (memory (core memory $libc "memory"))))
    (core func $sum-f64 (canon lower (func $sum-f64) (memory (core memory $libc "memory"))))
    (core module $m
      (import "" "sum-u8" (func $sum-u8 (param i32 i32) (result i32)))
      (import "" "sum-f64" (func $sum-f64 (param i32 i32) (result f64)))
      (export "sum-u8" (func $sum-u8))
      (export "sum-f64" (func $sum-f64)))
    (core instance $i (instantiate $m (with "" (instance
      (export "sum-u8" (func $sum-u8))
      (export "sum-f64" (func $sum-f64))))))
    (func (export "u8s") (param "at" u32) (param "len" u32) (result u32) (canon lift (core func $i "sum-u8")))
    (func (export "f64s") (param "at" u32) (param "len" u32) (result f64) (canon lift (core func $i "sum-f64"))))

  (instance $a (instantiate $A))
  (instance $b (instantiate $B
    (with "sum-u8" (func $a "sum-u8"))
    (with "sum-f64" (func $a "sum-f64"))))
  (export "u8s" (func $b "u8s"))
  (export "f64s" (func $b "f64s")))

(component instance $c $C)
(assert_return (invoke "u8s" (u32.const 3) (u32.const 4)) (u32.const 261))
(assert_return (invoke "u8s" (u32.const 5) (u32.const 1)) (u32.const 3))
(assert_return (invoke "u8s" (u32.const 3) (u32.const 0)) (u32.const 0))
(assert_return (invoke "f64s" (u32.const 16) (u32.const 2)) (f64.const 3.75))

;; Up to the end of the memory, and past it.
(assert_return (invoke "u8s" (u32.const 65535) (u32.const 1)) (u32.const 0))
(assert_return (invoke "u8s" (u32.const 65536) (u32.const 0)) (u32.const 0))
(component instance $c $C)
(assert_trap (invoke "u8s" (u32.const 65535) (u32.const 2)) "list content out-of-bounds")
(component instance $c $C)
(assert_trap (invoke "f64s" (u32.const 16) (u32.const 0x20000000)) "list content out-of-bounds")
(component instance $c $C)
(assert_trap (invoke "f64s" (u32.const 20) (u32.const 1)) "unaligned pointer")

;; From a 64-bit memory to a 32-bit one.
(component
  (component $A
    (core module $m
      (memory (export "memory") 1)
      (func (export "realloc") (param i32 i32 i32 i32) (result i32) (i32.const 64))
      (func (export "second") (param $at i32) (param $len i32) (result i32)
        (i32.load offset=4 (local.get $at))))
    (core instance $i (instantiate $m))
    (func (export "second") (param "x" (list u32)) (result u32)
      (canon lift (core func $i "second") (memory (core memory $i "memory")) (realloc (core func $i "realloc")))))
  (component $B
    (import "second" (func $second (param "x" (list u32)) (result u32)))
    (core module $libc
      (memory (export "memory") i64 1)
      (data (i64.const 8) "\07\00\00\00\2a\00\00\00"))
    (core instance $libc (instantiate $libc))
    (core func $second (canon lower (func $second) (memory (core memory $libc "memory"))))
    (core module $m
      (import "" "second" (func $second (param i64 i64) (result i32)))
      (func (export "run") (result i32) (call $second (i64.const 8) (i64.const 2))))
    (core instance $i (instantiate $m (with "" (instance (export "second" (func $second))))))
    (func (export "run") (result u32) (canon lift (core func $i "run"))))
  (instance $a (instantiate $A))
  (instance $b (instantiate $B (with "second" (func $a "second"))))
  (export "run" (func $b "run")))
(assert_return (invoke "run") (u32.const 42))
