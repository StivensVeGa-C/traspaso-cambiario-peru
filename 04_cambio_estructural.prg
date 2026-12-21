' 04_cambio_estructural.prg
' Traspaso cambiario en el Peru (1996-2026) - Stivens Vega
' Cambio estructural en la ecuacion del precio: Chow (2002m01),
' interacciones con la dummy de metas (Wald) y Bai-Perron.
' Despues, ventana movil de 72 meses del traspaso a 12 meses.
' Chow y Bai-Perron van hasta 2019m12 para no meter la pandemia.

cd "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO"
wfopen "traspaso.wf1"

' Limpiar corridas anteriores
delete(noerr) eq_* chow_* wald_* bp_* mei_tc* pt12_* g_roll gr_roll tb_roll vr_c vr_m mr_c mr_m

' Regresores de la ecuacion del precio
%x = "c dl_pimp dl_pimp(-1) dl_pimp(-2) dl_pbi dl_pbi(-1) dl_pbi(-2) dl_tc dl_tc(-1) dl_tc(-2) d_tib(-1) d_tib(-2)"
%cov = "du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07"

for %pr dl_ipc dl_ipm
  ' c = IPC, m = IPM
  if %pr = "dl_ipc" then
    %k = "c"
  else
    %k = "m"
  endif

  ' A. Chow en 2002m01
  smpl 1996m04 2019m12
  equation eq_{%k}.ls {%pr} {%x} {%pr}(-1) {%pr}(-2)
  freeze(chow_{%k}) eq_{%k}.chow 2002m01
  chow_{%k}.save(t=csv) resultados\chow_{%k}

  ' B. Interacciones TC x dummy de metas, errores HAC
  ' Wald 1: las tres = 0. Wald 2: la suma = 0
  smpl @all
  series mei_tc0 = mei*dl_tc
  series mei_tc1 = mei*dl_tc(-1)
  series mei_tc2 = mei*dl_tc(-2)
  smpl 1996m04 2026m07
  equation eq_{%k}_int.ls(cov=hac) {%pr} {%x} mei_tc0 mei_tc1 mei_tc2 mei {%pr}(-1) {%pr}(-2) {%cov}
  freeze(eq_{%k}_int_tab) eq_{%k}_int.output
  eq_{%k}_int_tab.save(t=csv) resultados\eq_{%k}_int
  ' c(13) a c(15) son las interacciones
  freeze(wald_{%k}_conj) eq_{%k}_int.wald c(13)=0, c(14)=0, c(15)=0
  wald_{%k}_conj.save(t=csv) resultados\wald_{%k}_conj
  freeze(wald_{%k}_suma) eq_{%k}_int.wald c(13)+c(14)+c(15)=0
  wald_{%k}_suma.save(t=csv) resultados\wald_{%k}_suma

  ' C. Bai-Perron: solo cambian los coeficientes del TC, recorte 15 %
  smpl 1996m04 2019m12
  freeze(bp_{%k}) eq_{%k}.multibreak(method=seqplus1, trim=15, maxbreaks=3) dl_tc dl_tc(-1) dl_tc(-2)
  bp_{%k}.save(t=csv) resultados\bp_{%k}
next
smpl @all

' D. Ventana movil de 72 meses. PT(12) se guarda en la fecha final.
' Las dummies de 2020 entran solo si caen dentro de la ventana.
series pt12_ipc = na
series pt12_ipm = na
!w = 72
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
  ' matbys no sobrescribe, se borra en cada vuelta
  delete(noerr) mr_c mr_m
  smpl {%ini} {%fin}
  var vr_c.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipc d_tib @ {%ex}
  vr_c.impulse(25, a, imp=chol, matbys=mr_c) dl_tc dl_ipc @ dl_tc
  var vr_m.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipm d_tib @ {%ex}
  vr_m.impulse(25, a, imp=chol, matbys=mr_m) dl_tc dl_ipm @ dl_tc
  smpl {%fin} {%fin}
  pt12_ipc = mr_c(13,14)/mr_c(13,13)
  pt12_ipm = mr_m(13,14)/mr_m(13,13)
next
smpl 2001m12 2026m07
pt12_ipc.label(d) Traspaso a 12 meses al IPC, VAR(2) en ventana de 72 meses (fecha = fin)
pt12_ipm.label(d) Traspaso a 12 meses al IPM, VAR(2) en ventana de 72 meses (fecha = fin)
group g_roll pt12_ipc pt12_ipm
freeze(gr_roll) g_roll.line
gr_roll.addtext(t) Traspaso a 12 meses en ventanas moviles de 6 anos
gr_roll.save(t=png) resultados\gr_roll
freeze(tb_roll) g_roll.sheet
tb_roll.save(t=csv) resultados\roll
smpl @all

wfsave "traspaso.wf1"
