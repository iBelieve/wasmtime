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
;;                                     v142 = iconst.i64 40
;; @0025                               v23 = iadd v22, v142  ; v142 = 40
;; @0025                               v24 = uextend.i64 v16
;; @0025                               v25 = icmp ule v23, v24
;; @0025                               brif v25, block2, block3
;;
;;                                 block2:
;;                                     v218 = iconst.i32 40
;;                                     v156 = iadd.i32 v15, v218  ; v218 = 40
;; @0025                               store notrap aligned region3 v156, v14
;; @0025                               v219 = iconst.i32 -1476395002
;; @0025                               v220 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v221 = load.i64 notrap aligned readonly can_move region7 v220+24
;; @0025                               v39 = iadd v221, v22
;; @0025                               store user2 region8 v219, v39  ; v219 = -1476395002
;; @0025                               v222 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v223 = load.i32 notrap aligned readonly can_move region6 v222
;; @0025                               store user2 region9 v223, v39+4
;;                                     v224 = iconst.i64 40
;; @0025                               istore32 user2 region10 v224, v39+8  ; v224 = 40
;; @0025                               jump block4(v15, v39)
;;
;;                                 block3 cold:
;; @0025                               v26 = iconst.i32 -1476395002
;; @0025                               v27 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v28 = load.i32 notrap aligned readonly can_move region6 v27
;;                                     v141 = iconst.i32 40
;; @0025                               v29 = iconst.i32 8
;; @0025                               v30 = call fn0(v0, v26, v28, v141, v29)  ; v26 = -1476395002, v141 = 40, v29 = 8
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
;; @0025                               v225 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v226 = load.i64 notrap aligned readonly can_move region7 v225+24
;; @0025                               v48 = uextend.i64 v43
;; @0025                               v51 = iadd v226, v48
;; @0025                               v53 = iadd v51, v45  ; v45 = 12
;; @0025                               v54 = load.i32 user2 readonly region11 v53
;; @0025                               trapz v54, user17
;; @0025                               v57 = uextend.i64 v54
;;                                     v131 = iconst.i64 3
;;                                     v163 = ishl v57, v131  ; v131 = 3
;; @0025                               v10 = iconst.i64 32
;; @0025                               v60 = ushr v163, v10  ; v10 = 32
;; @0025                               trapnz v60, user2
;;                                     v169 = ishl v54, v5  ; v5 = 3
;; @0025                               v6 = iconst.i32 16
;; @0025                               v63 = uadd_overflow_trap v169, v6, user2  ; v6 = 16
;; @0025                               v67 = uadd_overflow_trap v43, v63, user2
;; @0025                               v70 = uextend.i64 v67
;; @0025                               v73 = iadd v226, v70
;; @0025                               v68 = isub v63, v6  ; v6 = 16
;; @0025                               v69 = uextend.i64 v68
;; @0025                               v74 = isub v73, v69
;; @0025                               store.i64 user2 little region13 v2, v74
;; @0025                               v75 = iconst.i32 1
;;                                     v185 = icmp ugt v54, v75  ; v75 = 1
;; @0025                               trapz v185, user17
;;                                     v140 = iconst.i32 24
;; @0025                               v96 = isub v63, v140  ; v140 = 24
;; @0025                               v97 = uextend.i64 v96
;; @0025                               v102 = isub v73, v97
;; @0025                               store.i64 user2 little region13 v3, v102
;; @0025                               v103 = iconst.i32 2
;;                                     v199 = icmp ugt v54, v103  ; v103 = 2
;; @0025                               trapz v199, user17
;;                                     v212 = iconst.i32 32
;; @0025                               v124 = isub v63, v212  ; v212 = 32
;; @0025                               v125 = uextend.i64 v124
;; @0025                               v130 = isub v73, v125
;; @0025                               store.i64 user2 little region13 v4, v130
;; @0029                               jump block1
;;
;;                                 block1:
;; @0029                               return v43
;; }
