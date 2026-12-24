;;! target = "x86_64"
;;! flags = "-W function-references,gc -C collector=copying"
;;! test = "optimize"
(module
  (type $ty (array (mut i64)))

  (func (param i64 i64 i64) (result (ref $ty))
    (array.new_fixed $ty 3 (local.get 0) (local.get 1) (local.get 2))
  )
)
;; function u0:0(i64 vmctx, i64, i64, i64, i64) -> i32 tail {
;;     region0 = 123 ""
;;     region1 = 25 ""
;;     region2 = 65 ""
;;     region3 = 210 ""
;;     region4 = 115 ""
;;     region5 = 130 ""
;;     region6 = 134 ""
;;     region7 = 160 ""
;;     region8 = 77 ""
;;     region9 = 87 ""
;;     region10 = 175 ""
;;     region11 = 108 ""
;;     region12 = 196 ""
;;     region13 = 5 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx, i32, i32, i32, i32) -> i32 tail
;;     fn0 = colocated u805306368:23 sig0
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i64, v3: i64, v4: i64):
;; @0025                               v14 = load.i64 notrap aligned readonly can_move region2 v0+32
;; @0025                               v15 = load.i32 notrap aligned region3 v14
;; @0025                               v16 = load.i32 notrap aligned region4 v14+4
;; @0025                               v22 = uextend.i64 v15
;;                                     v112 = iconst.i64 40
;; @0025                               v23 = iadd v22, v112  ; v112 = 40
;; @0025                               v24 = uextend.i64 v16
;; @0025                               v25 = icmp ule v23, v24
;; @0025                               brif v25, block2, block3
;;
;;                                 block2:
;;                                     v160 = iconst.i32 40
;;                                     v126 = iadd.i32 v15, v160  ; v160 = 40
;; @0025                               store notrap aligned region3 v126, v14
;; @0025                               v161 = iconst.i32 -1476395002
;; @0025                               v162 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v163 = load.i64 notrap aligned readonly can_move region7 v162+24
;; @0025                               v39 = iadd v163, v22
;; @0025                               store user2 region8 v161, v39  ; v161 = -1476395002
;; @0025                               v164 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v165 = load.i32 notrap aligned readonly can_move region6 v164
;; @0025                               store user2 region9 v165, v39+4
;;                                     v166 = iconst.i64 40
;; @0025                               istore32 user2 region10 v166, v39+8  ; v166 = 40
;; @0025                               jump block4(v15, v39)
;;
;;                                 block3 cold:
;; @0025                               v26 = iconst.i32 -1476395002
;; @0025                               v27 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v28 = load.i32 notrap aligned readonly can_move region6 v27
;;                                     v111 = iconst.i32 40
;; @0025                               v29 = iconst.i32 8
;; @0025                               v30 = call fn0(v0, v26, v28, v111, v29)  ; v26 = -1476395002, v111 = 40, v29 = 8
;; @0025                               v31 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v32 = load.i64 notrap aligned readonly can_move region7 v31+24
;; @0025                               v33 = uextend.i64 v30
;; @0025                               v34 = iadd v32, v33
;; @0025                               jump block4(v30, v34)
;;
;;                                 block4(v43: i32, v44: i64):
;; @0025                               v5 = iconst.i32 3
;; @0025                               v45 = iconst.i64 12
;; @0025                               v46 = iadd v44, v45  ; v45 = 12
;; @0025                               store user2 region11 v5, v46  ; v5 = 3
;; @0025                               trapz v43, user16
;; @0025                               v167 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v168 = load.i64 notrap aligned readonly can_move region7 v167+24
;; @0025                               v48 = uextend.i64 v43
;; @0025                               v51 = iadd v168, v48
;; @0025                               v53 = iadd v51, v45  ; v45 = 12
;; @0025                               v54 = load.i32 user2 readonly region11 v53
;; @0025                               trapz v54, user17
;; @0025                               v63 = iconst.i64 16
;; @0025                               v64 = iadd v51, v63  ; v63 = 16
;; @0025                               store.i64 user2 little region13 v2, v64
;; @0025                               v65 = iconst.i32 1
;;                                     v138 = icmp ugt v54, v65  ; v65 = 1
;; @0025                               trapz v138, user17
;; @0025                               v169 = iconst.i32 8
;; @0025                               v76 = iadd v43, v169  ; v169 = 8
;; @0025                               v77 = uextend.i64 v76
;; @0025                               v80 = iadd v168, v77
;; @0025                               v82 = iadd v80, v63  ; v63 = 16
;; @0025                               store.i64 user2 little region13 v3, v82
;; @0025                               v83 = iconst.i32 2
;;                                     v147 = icmp ugt v54, v83  ; v83 = 2
;; @0025                               trapz v147, user17
;; @0025                               v6 = iconst.i32 16
;; @0025                               v94 = iadd v43, v6  ; v6 = 16
;; @0025                               v95 = uextend.i64 v94
;; @0025                               v98 = iadd v168, v95
;; @0025                               v100 = iadd v98, v63  ; v63 = 16
;; @0025                               store.i64 user2 little region13 v4, v100
;; @0029                               jump block1
;;
;;                                 block1:
;; @0029                               return v43
;; }
