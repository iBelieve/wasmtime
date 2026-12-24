;;! target = "x86_64"
;;! flags = "-W function-references,gc -C collector=copying"
;;! test = "optimize"
(module
  (type $ty (array (mut anyref)))

  (func (param anyref anyref anyref) (result (ref $ty))
    (array.new_fixed $ty 3 (local.get 0) (local.get 1) (local.get 2))
  )
)
;; function u0:0(i64 vmctx, i64, i32, i32, i32) -> i32 tail {
;;     ss0 = explicit_slot 4, align = 4
;;     ss1 = explicit_slot 4, align = 4
;;     ss2 = explicit_slot 4, align = 4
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
;;     region14 = 135 ""
;;     region15 = 187 ""
;;     region16 = 26 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx, i32, i32, i32, i32) -> i32 tail
;;     fn0 = colocated u805306368:23 sig0
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i32):
;;                                     v107 = stack_addr.i64 ss2
;;                                     store notrap aligned region16 v2, v107
;;                                     v108 = stack_addr.i64 ss1
;;                                     store notrap aligned region15 v3, v108
;;                                     v109 = stack_addr.i64 ss0
;;                                     store notrap aligned region14 v4, v109
;; @0025                               v14 = load.i64 notrap aligned readonly can_move region2 v0+32
;; @0025                               v15 = load.i32 notrap aligned region3 v14
;; @0025                               v16 = load.i32 notrap aligned region4 v14+4
;; @0025                               v22 = uextend.i64 v15
;; @0025                               v10 = iconst.i64 32
;; @0025                               v23 = iadd v22, v10  ; v10 = 32
;; @0025                               v24 = uextend.i64 v16
;; @0025                               v25 = icmp ule v23, v24
;; @0025                               brif v25, block2, block3
;;
;;                                 block2:
;;                                     v136 = iconst.i32 32
;;                                     v137 = iadd.i32 v15, v136  ; v136 = 32
;; @0025                               store notrap aligned region3 v137, v14
;; @0025                               v172 = iconst.i32 -1476394994
;; @0025                               v173 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v174 = load.i64 notrap aligned readonly can_move region7 v173+24
;; @0025                               v39 = iadd v174, v22
;; @0025                               store user2 region8 v172, v39  ; v172 = -1476394994
;; @0025                               v175 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v176 = load.i32 notrap aligned readonly can_move region6 v175
;; @0025                               store user2 region9 v176, v39+4
;; @0025                               v177 = iconst.i64 32
;; @0025                               istore32 user2 region10 v177, v39+8  ; v177 = 32
;; @0025                               jump block4(v15, v39)
;;
;;                                 block3 cold:
;; @0025                               v26 = iconst.i32 -1476394994
;; @0025                               v27 = load.i64 notrap aligned readonly can_move region5 v0+40
;; @0025                               v28 = load.i32 notrap aligned readonly can_move region6 v27
;;                                     v121 = iconst.i32 28
;; @0025                               v29 = iconst.i32 8
;; @0025                               v30 = call fn0(v0, v26, v28, v121, v29), stack_map=[i32 @ ss2+0, i32 @ ss1+0, i32 @ ss0+0]  ; v26 = -1476394994, v121 = 28, v29 = 8
;; @0025                               v31 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v32 = load.i64 notrap aligned readonly can_move region7 v31+24
;; @0025                               v33 = uextend.i64 v30
;; @0025                               v34 = iadd v32, v33
;; @0025                               jump block4(v30, v34)
;;
;;                                 block4(v43: i32, v44: i64):
;; @0025                               v5 = iconst.i32 3
;;                                     v111 = iconst.i64 12
;; @0025                               v46 = iadd v44, v111  ; v111 = 12
;; @0025                               store user2 region11 v5, v46  ; v5 = 3
;; @0025                               trapz v43, user16
;; @0025                               v178 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v179 = load.i64 notrap aligned readonly can_move region7 v178+24
;; @0025                               v48 = uextend.i64 v43
;; @0025                               v51 = iadd v179, v48
;; @0025                               v53 = iadd v51, v111  ; v111 = 12
;; @0025                               v54 = load.i32 user2 readonly region11 v53
;; @0025                               trapz v54, user17
;;                                     v106 = load.i32 notrap aligned region16 v107
;; @0025                               v63 = iconst.i64 16
;; @0025                               v64 = iadd v51, v63  ; v63 = 16
;; @0025                               store user2 little region13 v106, v64
;; @0025                               v65 = iconst.i32 1
;;                                     v150 = icmp ugt v54, v65  ; v65 = 1
;; @0025                               trapz v150, user17
;;                                     v104 = load.i32 notrap aligned region15 v108
;; @0025                               v56 = iconst.i32 4
;; @0025                               v76 = iadd v43, v56  ; v56 = 4
;; @0025                               v77 = uextend.i64 v76
;; @0025                               v80 = iadd v179, v77
;; @0025                               v82 = iadd v80, v63  ; v63 = 16
;; @0025                               store user2 little region13 v104, v82
;;                                     v143 = iconst.i32 2
;;                                     v159 = icmp ugt v54, v143  ; v143 = 2
;; @0025                               trapz v159, user17
;;                                     v102 = load.i32 notrap aligned region14 v109
;; @0025                               v180 = iconst.i32 8
;; @0025                               v94 = iadd v43, v180  ; v180 = 8
;; @0025                               v95 = uextend.i64 v94
;; @0025                               v98 = iadd v179, v95
;; @0025                               v100 = iadd v98, v63  ; v63 = 16
;; @0025                               store user2 little region13 v102, v100
;; @0029                               jump block1
;;
;;                                 block1:
;; @0029                               return v43
;; }
