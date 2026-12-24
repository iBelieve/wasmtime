;;! target = "x86_64"
;;! flags = "-W function-references,gc -C collector=null"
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
;;     region3 = 177 ""
;;     region4 = 196 ""
;;     region5 = 160 ""
;;     region6 = 130 ""
;;     region7 = 134 ""
;;     region8 = 77 ""
;;     region9 = 87 ""
;;     region10 = 108 ""
;;     region11 = 5 ""
;;     region12 = 135 ""
;;     region13 = 187 ""
;;     region14 = 26 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx, i64) -> i8 tail
;;     fn0 = colocated u805306368:22 sig0
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i32):
;;                                     v101 = stack_addr.i64 ss2
;;                                     store notrap aligned region14 v2, v101
;;                                     v102 = stack_addr.i64 ss1
;;                                     store notrap aligned region13 v3, v102
;;                                     v103 = stack_addr.i64 ss0
;;                                     store notrap aligned region12 v4, v103
;; @0025                               v17 = load.i64 notrap aligned readonly can_move region2 v0+32
;; @0025                               v18 = load.i32 notrap aligned region3 v17
;;                                     v121 = iconst.i32 7
;; @0025                               v21 = uadd_overflow_trap v18, v121, user18  ; v121 = 7
;;                                     v127 = iconst.i32 -8
;; @0025                               v23 = band v21, v127  ; v127 = -8
;;                                     v114 = iconst.i32 24
;; @0025                               v24 = uadd_overflow_trap v23, v114, user18  ; v114 = 24
;; @0025                               v26 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v27 = load.i64 notrap aligned region4 v26+32
;; @0025                               v25 = uextend.i64 v24
;; @0025                               v28 = icmp ule v25, v27
;; @0025                               brif v28, block2, block3
;;
;;                                 block2:
;;                                     v128 = iconst.i32 -1476394984
;; @0025                               v32 = load.i64 notrap aligned readonly can_move region5 v26+24
;; @0025                               v179 = band.i32 v21, v127  ; v127 = -8
;; @0025                               v180 = uextend.i64 v179
;; @0025                               v34 = iadd v32, v180
;; @0025                               store user2 region8 v128, v34  ; v128 = -1476394984
;; @0025                               v37 = load.i64 notrap aligned readonly can_move region6 v0+40
;; @0025                               v38 = load.i32 notrap aligned readonly can_move region7 v37
;; @0025                               store user2 region9 v38, v34+4
;; @0025                               store.i32 notrap aligned region3 v24, v17
;; @0025                               v5 = iconst.i32 3
;; @0025                               v39 = iconst.i64 8
;; @0025                               v40 = iadd v34, v39  ; v39 = 8
;; @0025                               store user2 region10 v5, v40  ; v5 = 3
;; @0025                               trapz v179, user16
;;                                     v100 = load.i32 notrap aligned region14 v101
;;                                     v105 = iconst.i64 12
;; @0025                               v58 = iadd v34, v105  ; v105 = 12
;; @0025                               store user2 little region11 v100, v58
;;                                     v98 = load.i32 notrap aligned region13 v102
;; @0025                               v50 = iconst.i32 4
;; @0025                               v181 = iadd v179, v50  ; v50 = 4
;; @0025                               v71 = uextend.i64 v181
;; @0025                               v74 = iadd v32, v71
;; @0025                               v76 = iadd v74, v105  ; v105 = 12
;; @0025                               store user2 little region11 v98, v76
;;                                     v96 = load.i32 notrap aligned region12 v103
;; @0025                               v14 = iconst.i32 8
;; @0025                               v182 = iadd v179, v14  ; v14 = 8
;; @0025                               v89 = uextend.i64 v182
;; @0025                               v92 = iadd v32, v89
;; @0025                               v94 = iadd v92, v105  ; v105 = 12
;; @0025                               store user2 little region11 v96, v94
;; @0029                               jump block1
;;
;;                                 block3 cold:
;; @0025                               v29 = isub.i64 v25, v27
;; @0025                               v30 = call fn0(v0, v29), stack_map=[i32 @ ss2+0, i32 @ ss1+0, i32 @ ss0+0]
;; @0025                               jump block2
;;
;;                                 block1:
;; @0025                               v183 = band.i32 v21, v127  ; v127 = -8
;; @0029                               return v183
;; }
