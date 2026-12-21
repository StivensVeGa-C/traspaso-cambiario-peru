' 05_robustez.prg
' Traspaso cambiario en el Peru (1996-2026) - Stivens Vega
' Robustez: cada prueba cambia una sola cosa del modelo base.
'   R1 precio antes que el TC     R2 dummies mensuales en vez de X-13
'   R3 otro precio externo        R4 muestra hasta 2019
'   R5 rezagos 1, 3 y 4           R6 muestra desde 2003
'   R7 variaciones a 12 meses     R8 VEC desde 2002
'   R9 ventanas de 60 y 96 meses
' En R7 y R8 las respuestas no se acumulan. Resultados en resultados\rob.

cd "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO"
wfopen "traspaso.wf1"

' Dummies mensuales, variaciones a 12 meses y logs
smpl @all
delete(noerr) mes* d12_* du_2021m*
for !m = 1 to 11
  series mes{!m} = (@month = !m)
next
series d12_tc   = 100*(log(tc)   - log(tc(-12)))
series d12_ipc  = 100*(log(ipc)  - log(ipc(-12)))
series d12_pbi  = 100*(log(pbi)  - log(pbi(-12)))
series d12_pimp = 100*(log(pimp) - log(pimp(-12)))
series d12_tib  = tib - tib(-12)
' Dummies 2021 (efecto base de la pandemia en las variaciones a 12 meses)
for %m 03 04 05 06 07
  series du_2021m{%m} = 0
  smpl 2021m{%m} 2021m{%m}
  du_2021m{%m} = 1
  smpl @all
next
series l_tc     = log(tc)
series l_ipc_sa = log(ipc_d11)
series l_pimp   = log(pimp)

%cov  = "du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07"
%cov2 = "du_2021m03 du_2021m04 du_2021m05 du_2021m06 du_2021m07"
%mes  = "mes1 mes2 mes3 mes4 mes5 mes6 mes7 mes8 mes9 mes10 mes11"

' Subrutina: estima el VAR o VEC, prueba LM y traspaso
' (columna en matbys = (choque - 1)*k + variable)
subroutine rob(string %nm, string %ini, string %fin, string %p, string %vars, string %exog, string %tcp, string %prp, string %opt, string %tipo)
  delete(noerr) {%nm} lm_{%nm} m_{%nm} pt_{%nm}
  smpl {%ini} {%fin}
  if %tipo = "vec" then
    var {%nm}.ec(c, 1) 1 {%p} {%vars} @ {%exog}
  else
    var {%nm}.ls 1 {%p} {%vars} @ {%exog}
  endif
  freeze(lm_{%nm}) {%nm}.arlm(12)
  lm_{%nm}.save(t=csv) resultados\rob\lm_{%nm}
  {%nm}.impulse({%opt}, matbys=m_{%nm}) {%vars} @ {%vars}
  !k  = @wcount(%vars)
  !t  = @val(%tcp)
  !q  = @val(%prp)
  !ct = (!t - 1)*!k + !t
  !cp = (!t - 1)*!k + !q
  table(26,4) pt_{%nm}
  pt_{%nm}(1,1) = "h"
  pt_{%nm}(1,2) = "tc"
  pt_{%nm}(1,3) = "precio"
  pt_{%nm}(1,4) = "PT"
  for !h = 1 to 25
    pt_{%nm}(!h+1,1) = !h - 1
    pt_{%nm}(!h+1,2) = m_{%nm}(!h, !ct)
    pt_{%nm}(!h+1,3) = m_{%nm}(!h, !cp)
    pt_{%nm}(!h+1,4) = m_{%nm}(!h, !cp)/m_{%nm}(!h, !ct)
  next
  pt_{%nm}.save(t=csv) resultados\rob\pt_{%nm}
  smpl @all
endsub

%acc = "25, a, imp=chol"
%niv = "25, imp=chol"
%base = "dl_pimp dl_pbi dl_tc dl_ipc d_tib"

' R1. Precio antes que el TC
call rob("r1c_pre",  "1996m02", "2001m12", "2", "dl_pimp dl_pbi dl_ipc dl_tc d_tib", "c", "4", "3", %acc, "var")
call rob("r1c_post", "2002m01", "2026m07", "2", "dl_pimp dl_pbi dl_ipc dl_tc d_tib", "c " + %cov, "4", "3", %acc, "var")
call rob("r1m_pre",  "1996m02", "2001m12", "2", "dl_pimp dl_pbi dl_ipm dl_tc d_tib", "c", "4", "3", %acc, "var")
call rob("r1m_post", "2002m01", "2026m07", "2", "dl_pimp dl_pbi dl_ipm dl_tc d_tib", "c " + %cov, "4", "3", %acc, "var")

' R2. Sin desestacionalizar + dummies mensuales
call rob("r2c_pre",  "1996m02", "2001m12", "2", "dl_pimp dln_pbi dl_tc dln_ipc d_tib", "c " + %mes, "3", "4", %acc, "var")
call rob("r2c_post", "2002m01", "2026m07", "2", "dl_pimp dln_pbi dl_tc dln_ipc d_tib", "c " + %mes + " " + %cov, "3", "4", %acc, "var")

' R3. Precio externo alternativo
call rob("r3e_pre",  "1996m02", "2001m12", "2", "dl_pext dl_pbi dl_tc dl_ipc d_tib", "c", "3", "4", %acc, "var")
call rob("r3e_post", "2002m01", "2026m07", "2", "dl_pext dl_pbi dl_tc dl_ipc d_tib", "c " + %cov, "3", "4", %acc, "var")
call rob("r3u_pre",  "1996m02", "2001m12", "2", "dl_pusa dl_pbi dl_tc dl_ipc d_tib", "c", "3", "4", %acc, "var")
call rob("r3u_post", "2002m01", "2026m07", "2", "dl_pusa dl_pbi dl_tc dl_ipc d_tib", "c " + %cov, "3", "4", %acc, "var")

' R4. Hasta 2019
call rob("r4c_post", "2002m01", "2019m12", "2", %base, "c", "3", "4", %acc, "var")

' R5. Rezagos
call rob("r5c_post1", "2002m01", "2026m07", "1", %base, "c " + %cov, "3", "4", %acc, "var")
call rob("r5c_post3", "2002m01", "2026m07", "3", %base, "c " + %cov, "3", "4", %acc, "var")
call rob("r5c_post4", "2002m01", "2026m07", "4", %base, "c " + %cov, "3", "4", %acc, "var")
call rob("r5c_pre3",  "1996m02", "2001m12", "3", %base, "c", "3", "4", %acc, "var")

' R6. Desde 2003
call rob("r6c_post", "2003m01", "2026m07", "2", %base, "c " + %cov, "3", "4", %acc, "var")

' R7. Variaciones a 12 meses: criterios de rezagos y luego p = 2 y p = 13
%d12 = "d12_pimp d12_pbi d12_tc d12_ipc d12_tib"
smpl 2003m01 2026m07
delete(noerr) v_d12 lag_d12
var v_d12.ls 1 2 {%d12} @ c {%cov} {%cov2}
freeze(lag_d12) v_d12.laglen(14)
lag_d12.save(t=csv) resultados\rob\lag_d12
smpl @all
call rob("r7c_post2",  "2003m01", "2026m07", "2",  %d12, "c " + %cov + " " + %cov2, "3", "4", %niv, "var")
call rob("r7c_post13", "2003m01", "2026m07", "13", %d12, "c " + %cov + " " + %cov2, "3", "4", %niv, "var")

' R8. VEC con el mismo sistema y rezagos que Johansen (repetido con dummies)
smpl 2002m01 2026m07
delete(noerr) gj_r8 joh_r8
group gj_r8 l_pimp l_tc l_ipc_sa
freeze(joh_r8) gj_r8.coint(c) 1 4 @ {%cov}
joh_r8.save(t=csv) resultados\rob\joh_r8
smpl @all
call rob("r8c_post", "2002m01", "2026m07", "4", "l_pimp l_tc l_ipc_sa", %cov, "2", "3", %niv, "vec")

' R9. Ventana movil de 60 y 96 meses
subroutine roll(string %w)
  delete(noerr) pt12_ipc_w{%w} mr_r
  series pt12_ipc_w{%w} = na
  !w = @val(%w)
  !ini0 = @dtoo("1996m02")
  !fin0 = @dtoo("2026m07")
  for !i = !ini0 to !fin0 - !w + 1
    %ini = @otod(!i)
    %fin = @otod(!i + !w - 1)
    %ef  = @otod(!i + 2)
    %ex = "c"
    smpl {%ef} {%fin}
    for %m 03 04 05 06 07
      if @sum(du_2020m{%m}) > 0 then
        %ex = %ex + " du_2020m" + %m
      endif
    next
    smpl {%ini} {%fin}
    delete(noerr) mr_r
    var vr_r.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipc d_tib @ {%ex}
    vr_r.impulse(25, a, imp=chol, matbys=mr_r) dl_tc dl_ipc @ dl_tc
    smpl {%fin} {%fin}
    pt12_ipc_w{%w} = mr_r(13,14)/mr_r(13,13)
  next
  smpl @all
endsub

call roll("60")
call roll("96")
smpl 2000m12 2026m07
delete(noerr) g_roll3 tb_roll3 gr_roll3
group g_roll3 pt12_ipc_w60 pt12_ipc pt12_ipc_w96
freeze(gr_roll3) g_roll3.line
gr_roll3.addtext(t) Traspaso a 12 meses al IPC: ventanas de 60, 72 y 96 meses
gr_roll3.save(t=png) resultados\rob\gr_roll3
freeze(tb_roll3) g_roll3.sheet
tb_roll3.save(t=csv) resultados\rob\roll3
smpl @all

wfsave "traspaso.wf1"
