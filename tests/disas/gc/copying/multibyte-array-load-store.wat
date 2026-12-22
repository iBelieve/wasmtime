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
;;     region1 = 160 ""
;;     region2 = 196 ""
;;     region3 = 206 ""
;;     region4 = 108 ""
;;     region5 = 5 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+24
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32):
;; @002a                               trapz v2, user16
;; @002a                               v5 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @002a                               v6 = load.i64 notrap aligned readonly can_move region2 v5+32
;; @002a                               v4 = uextend.i64 v2
;; @002a                               v7 = iadd v6, v4
;; @002a                               v8 = iconst.i64 16
;; @002a                               v9 = iadd v7, v8  ; v8 = 16
;; @002a                               v10 = load.i32 user2 readonly region4 v9
;; @002a                               v14 = uextend.i64 v3
;; @002a                               v15 = iconst.i64 12
;; @002a                               v16 = iadd v14, v15  ; v15 = 12
;; @002a                               v11 = uextend.i64 v10
;; @002a                               v17 = icmp ule v16, v11
;; @002a                               trapz v17, user17
;; @002a                               v22 = iconst.i64 32
;; @002a                               v23 = ushr v11, v22  ; v22 = 32
;; @002a                               trapnz v23, user2
;; @002a                               v25 = iconst.i32 20
;; @002a                               v26 = uadd_overflow_trap v10, v25, user2  ; v25 = 20
;; @002a                               v32 = uadd_overflow_trap v2, v26, user2
;; @002a                               v35 = uextend.i64 v32
;; @002a                               v38 = iadd v6, v35
;;                                     v51 = iconst.i32 24
;;                                     v56 = iadd v3, v51  ; v51 = 24
;; @002a                               v33 = isub v26, v56
;; @002a                               v34 = uextend.i64 v33
;; @002a                               v39 = isub v38, v34
;; @002a                               v40 = load.i64 user2 little region5 v39
;; @002e                               jump block1
;;
;;                                 block1:
;; @002e                               return v40
;; }
;;
;; function u0:1(i64 vmctx, i64, i32, i32, i64) tail {
;;     region0 = 123 ""
;;     region1 = 160 ""
;;     region2 = 196 ""
;;     region3 = 206 ""
;;     region4 = 108 ""
;;     region5 = 5 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+24
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i64):
;; @0037                               trapz v2, user16
;; @0037                               v6 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0037                               v7 = load.i64 notrap aligned readonly can_move region2 v6+32
;; @0037                               v5 = uextend.i64 v2
;; @0037                               v8 = iadd v7, v5
;; @0037                               v9 = iconst.i64 16
;; @0037                               v10 = iadd v8, v9  ; v9 = 16
;; @0037                               v11 = load.i32 user2 readonly region4 v10
;; @0037                               v15 = uextend.i64 v3
;; @0037                               v16 = iconst.i64 8
;; @0037                               v17 = iadd v15, v16  ; v16 = 8
;; @0037                               v12 = uextend.i64 v11
;; @0037                               v18 = icmp ule v17, v12
;; @0037                               trapz v18, user17
;; @0037                               v23 = iconst.i64 32
;; @0037                               v24 = ushr v12, v23  ; v23 = 32
;; @0037                               trapnz v24, user2
;; @0037                               v26 = iconst.i32 20
;; @0037                               v27 = uadd_overflow_trap v11, v26, user2  ; v26 = 20
;; @0037                               v33 = uadd_overflow_trap v2, v27, user2
;; @0037                               v36 = uextend.i64 v33
;; @0037                               v39 = iadd v7, v36
;; @0037                               v32 = iadd v3, v26  ; v26 = 20
;; @0037                               v34 = isub v27, v32
;; @0037                               v35 = uextend.i64 v34
;; @0037                               v40 = isub v39, v35
;; @0037                               store user2 little region5 v4, v40
;; @003b                               jump block1
;;
;;                                 block1:
;; @003b                               return
;; }
