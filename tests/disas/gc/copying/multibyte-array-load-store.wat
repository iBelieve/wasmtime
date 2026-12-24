;;! target = "x86_64"
;;! flags = "-W function-references,gc,multibyte-array-access -C collector=copying"
;;! test = "optimize"
(module
  (type $ty (array (mut i8)))

  (func (param (ref $ty) i32) (result i64)
    (i64.load (type $ty) offset=4 (local.get 0) (local.get 1))
  )

  (func (param (ref $ty) i32 i64)
    (i64.store (type $ty) (local.get 0) (local.get 1) (local.get 2))
  )
)
;; function u0:0(i64 vmctx, i64, i32, i32) -> i64 tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 160 ""
;;     region3 = 196 ""
;;     region4 = 108 ""
;;     region5 = 5 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32):
;; @002a                               trapz v2, user16
;; @002a                               v5 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @002a                               v6 = load.i64 notrap aligned readonly can_move region2 v5+24
;; @002a                               v4 = uextend.i64 v2
;; @002a                               v7 = iadd v6, v4
;; @002a                               v8 = iconst.i64 12
;; @002a                               v9 = iadd v7, v8  ; v8 = 12
;; @002a                               v10 = load.i32 user2 readonly region4 v9
;; @002a                               v14 = uextend.i64 v3
;; @002a                               v16 = iadd v14, v8  ; v8 = 12
;; @002a                               v11 = uextend.i64 v10
;; @002a                               v17 = icmp ule v16, v11
;; @002a                               trapz v17, user17
;;                                     v34 = iconst.i32 4
;;                                     v35 = iadd v3, v34  ; v34 = 4
;; @002a                               v21 = iadd v2, v35
;; @002a                               v22 = uextend.i64 v21
;; @002a                               v25 = iadd v6, v22
;; @002a                               v26 = iconst.i64 16
;; @002a                               v27 = iadd v25, v26  ; v26 = 16
;; @002a                               v28 = load.i64 user2 little region5 v27
;; @002e                               jump block1
;;
;;                                 block1:
;; @002e                               return v28
;; }
;;
;; function u0:1(i64 vmctx, i64, i32, i32, i64) tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 160 ""
;;     region3 = 196 ""
;;     region4 = 108 ""
;;     region5 = 5 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i64):
;; @0037                               trapz v2, user16
;; @0037                               v6 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0037                               v7 = load.i64 notrap aligned readonly can_move region2 v6+24
;; @0037                               v5 = uextend.i64 v2
;; @0037                               v8 = iadd v7, v5
;; @0037                               v9 = iconst.i64 12
;; @0037                               v10 = iadd v8, v9  ; v9 = 12
;; @0037                               v11 = load.i32 user2 readonly region4 v10
;; @0037                               v15 = uextend.i64 v3
;; @0037                               v16 = iconst.i64 8
;; @0037                               v17 = iadd v15, v16  ; v16 = 8
;; @0037                               v12 = uextend.i64 v11
;; @0037                               v18 = icmp ule v17, v12
;; @0037                               trapz v18, user17
;; @0037                               v22 = iadd v2, v3
;; @0037                               v23 = uextend.i64 v22
;; @0037                               v26 = iadd v7, v23
;; @0037                               v27 = iconst.i64 16
;; @0037                               v28 = iadd v26, v27  ; v27 = 16
;; @0037                               store user2 little region5 v4, v28
;; @003b                               jump block1
;;
;;                                 block1:
;; @003b                               return
;; }
