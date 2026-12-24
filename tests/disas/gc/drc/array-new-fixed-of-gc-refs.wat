;;! target = "x86_64"
;;! flags = "-W function-references,gc -C collector=drc"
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
;;     region2 = 130 ""
;;     region3 = 134 ""
;;     region4 = 160 ""
;;     region5 = 108 ""
;;     region6 = 196 ""
;;     region7 = 5 ""
;;     region8 = 115 ""
;;     region9 = 135 ""
;;     region10 = 187 ""
;;     region11 = 26 ""
;;     gv0 = vmctx
;;     gv1 = load.i64 notrap aligned readonly can_move region0 gv0+8
;;     gv2 = load.i64 notrap aligned region1 gv1+16
;;     sig0 = (i64 vmctx, i32, i32, i32, i32) -> i32 tail
;;     fn0 = colocated u805306368:23 sig0
;;     stack_limit = gv2
;;
;;                                 block0(v0: i64, v1: i64, v2: i32, v3: i32, v4: i32):
;;                                     v172 = stack_addr.i64 ss2
;;                                     store notrap aligned region11 v2, v172
;;                                     v173 = stack_addr.i64 ss1
;;                                     store notrap aligned region10 v3, v173
;;                                     v174 = stack_addr.i64 ss0
;;                                     store notrap aligned region9 v4, v174
;; @0025                               v14 = iconst.i32 -1476395008
;; @0025                               v15 = load.i64 notrap aligned readonly can_move region2 v0+40
;; @0025                               v16 = load.i32 notrap aligned readonly can_move region3 v15
;;                                     v186 = iconst.i32 40
;; @0025                               v17 = iconst.i32 8
;; @0025                               v18 = call fn0(v0, v14, v16, v186, v17), stack_map=[i32 @ ss2+0, i32 @ ss1+0, i32 @ ss0+0]  ; v14 = -1476395008, v186 = 40, v17 = 8
;; @0025                               v5 = iconst.i32 3
;; @0025                               v19 = load.i64 notrap aligned readonly can_move region0 v0+8
;; @0025                               v20 = load.i64 notrap aligned readonly can_move region4 v19+24
;; @0025                               v21 = uextend.i64 v18
;; @0025                               v22 = iadd v20, v21
;; @0025                               v23 = iconst.i64 24
;; @0025                               v24 = iadd v22, v23  ; v23 = 24
;; @0025                               store user2 region5 v5, v24  ; v5 = 3
;; @0025                               trapz v18, user16
;;                                     v171 = load.i32 notrap aligned region11 v172
;; @0025                               v43 = iconst.i32 1
;; @0025                               v44 = band v171, v43  ; v43 = 1
;; @0025                               v25 = iconst.i32 0
;; @0025                               v46 = icmp eq v171, v25  ; v25 = 0
;; @0025                               v47 = uextend.i32 v46
;; @0025                               v48 = bor v44, v47
;; @0025                               brif v48, block3, block2
;;
;;                                 block2:
;; @0025                               v49 = uextend.i64 v171
;; @0025                               v52 = iadd.i64 v20, v49
;; @0025                               v53 = iconst.i64 8
;; @0025                               v54 = iadd v52, v53  ; v53 = 8
;; @0025                               v55 = load.i64 user2 region8 v54
;; @0025                               v56 = iconst.i64 1
;; @0025                               v57 = iadd v55, v56  ; v56 = 1
;; @0025                               store user2 region8 v57, v54
;; @0025                               jump block3
;;
;;                                 block3:
;; @0025                               v41 = iconst.i64 28
;; @0025                               v42 = iadd.i64 v22, v41  ; v41 = 28
;; @0025                               store.i32 user2 little region7 v171, v42
;;                                     v161 = load.i32 notrap aligned region10 v173
;; @0025                               v232 = iconst.i32 1
;; @0025                               v233 = band v161, v232  ; v232 = 1
;; @0025                               v234 = iconst.i32 0
;; @0025                               v235 = icmp eq v161, v234  ; v234 = 0
;; @0025                               v86 = uextend.i32 v235
;; @0025                               v87 = bor v233, v86
;; @0025                               brif v87, block5, block4
;;
;;                                 block4:
;; @0025                               v88 = uextend.i64 v161
;; @0025                               v91 = iadd.i64 v20, v88
;; @0025                               v236 = iconst.i64 8
;; @0025                               v93 = iadd v91, v236  ; v236 = 8
;; @0025                               v94 = load.i64 user2 region8 v93
;; @0025                               v237 = iconst.i64 1
;; @0025                               v96 = iadd v94, v237  ; v237 = 1
;; @0025                               store user2 region8 v96, v93
;; @0025                               jump block5
;;
;;                                 block5:
;; @0025                               v34 = iconst.i32 4
;; @0025                               v75 = iadd.i32 v18, v34  ; v34 = 4
;; @0025                               v76 = uextend.i64 v75
;; @0025                               v79 = iadd.i64 v20, v76
;; @0025                               v238 = iconst.i64 28
;; @0025                               v239 = iadd v79, v238  ; v238 = 28
;; @0025                               store.i32 user2 little region7 v161, v239
;;                                     v151 = load.i32 notrap aligned region9 v174
;; @0025                               v240 = iconst.i32 1
;; @0025                               v241 = band v151, v240  ; v240 = 1
;; @0025                               v242 = iconst.i32 0
;; @0025                               v243 = icmp eq v151, v242  ; v242 = 0
;; @0025                               v125 = uextend.i32 v243
;; @0025                               v126 = bor v241, v125
;; @0025                               brif v126, block7, block6
;;
;;                                 block6:
;; @0025                               v127 = uextend.i64 v151
;; @0025                               v130 = iadd.i64 v20, v127
;; @0025                               v244 = iconst.i64 8
;; @0025                               v132 = iadd v130, v244  ; v244 = 8
;; @0025                               v133 = load.i64 user2 region8 v132
;; @0025                               v245 = iconst.i64 1
;; @0025                               v135 = iadd v133, v245  ; v245 = 1
;; @0025                               store user2 region8 v135, v132
;; @0025                               jump block7
;;
;;                                 block7:
;; @0025                               v246 = iconst.i32 8
;; @0025                               v247 = iadd.i32 v18, v246  ; v246 = 8
;; @0025                               v115 = uextend.i64 v247
;; @0025                               v118 = iadd.i64 v20, v115
;; @0025                               v248 = iconst.i64 28
;; @0025                               v249 = iadd v118, v248  ; v248 = 28
;; @0025                               store.i32 user2 little region7 v151, v249
;; @0029                               jump block1
;;
;;                                 block1:
;; @0029                               return v18
;; }
