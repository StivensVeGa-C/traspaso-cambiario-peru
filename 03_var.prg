' 03_var.prg
' Traspaso cambiario en el Peru (1996-2026) - Stivens Vega
' VAR(2) en diferencias. Orden de Cholesky: dl_pimp, dl_pbi, dl_tc,
' precio (dl_ipc o dl_ipm), d_tib.
' Pruebas: raices AR, LM, Jarque-Bera, White y Granger.
' Traspaso PT(h) = precio acumulado / TC acumulado ante un choque al TC.

cd "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO"
wfopen "traspaso.wf1"

' Subrutina: estima el VAR, corre las pruebas y calcula el traspaso
subroutine estimar(string %nm, string %ini, string %fin, string %p, string %precio, string %exog)
  ' borrar lo de corridas anteriores
  delete(noerr) {%nm} e_{%nm} r_{%nm} lm_{%nm} jb_{%nm} wh_{%nm} gc_{%nm} g_{%nm} m_{%nm} pt_{%nm}
  smpl {%ini} {%fin}
  var {%nm}.ls 1 {%p} dl_pimp dl_pbi dl_tc {%precio} d_tib @ {%exog}

  ' estimacion
  freeze(e_{%nm}) {%nm}.output
  e_{%nm}.save(t=csv) resultados\e_{%nm}

  ' raices AR
  freeze(r_{%nm}) {%nm}.arroots
  r_{%nm}.save(t=csv) resultados\r_{%nm}

  ' LM hasta 12 rezagos
  freeze(lm_{%nm}) {%nm}.arlm(12)
  lm_{%nm}.save(t=csv) resultados\lm_{%nm}

  ' normalidad
  freeze(jb_{%nm}) {%nm}.jbera
  jb_{%nm}.save(t=csv) resultados\jb_{%nm}

  ' White
  freeze(wh_{%nm}) {%nm}.white
  wh_{%nm}.save(t=csv) resultados\wh_{%nm}

  ' Granger
  freeze(gc_{%nm}) {%nm}.testexog
  gc_{%nm}.save(t=csv) resultados\gc_{%nm}

  ' impulso-respuesta acumulada, h = 0 a 24
  {%nm}.impulse(25, a, imp=chol, matbys=m_{%nm}) dl_tc {%precio} @ dl_tc
  ' grafico con bandas Monte Carlo
  freeze(g_{%nm}) {%nm}.impulse(25, a, imp=chol, se=mc, rep=1000) dl_tc {%precio} @ dl_tc
  g_{%nm}.save(t=png) resultados\g_{%nm}

  ' tabla del traspaso. En matbys el TC esta en la columna 13 y el
  ' precio en la 14 (respuestas al choque 3, el TC)
  table(26,4) pt_{%nm}
  pt_{%nm}(1,1) = "h"
  pt_{%nm}(1,2) = "tc_acum"
  pt_{%nm}(1,3) = "precio_acum"
  pt_{%nm}(1,4) = "PT"
  for !h = 1 to 25
    pt_{%nm}(!h+1,1) = !h-1
    pt_{%nm}(!h+1,2) = m_{%nm}(!h,13)
    pt_{%nm}(!h+1,3) = m_{%nm}(!h,14)
    pt_{%nm}(!h+1,4) = m_{%nm}(!h,14)/m_{%nm}(!h,13)
  next
  pt_{%nm}.save(t=csv) resultados\pt_{%nm}
  smpl @all
endsub

' Dummy de julio 2020 (residuo grande en el PBI por la reapertura)
series du_2020m07 = 0
smpl 2020m07 2020m07
du_2020m07 = 1
smpl @all
%cov = "c du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07"

' IPC: muestra completa, antes y desde 2002
call estimar("vc_full", "1996m02", "2026m07", "2", "dl_ipc", %cov)
call estimar("vc_pre",  "1996m02", "2001m12", "2", "dl_ipc", "c")
call estimar("vc_post", "2002m01", "2026m07", "2", "dl_ipc", %cov)

' IPC antes de 2002 con 1 rezago (para comparar con la LM)
call estimar("vc_pre1", "1996m02", "2001m12", "1", "dl_ipc", "c")

' IPM
call estimar("vm_full", "1996m02", "2026m07", "2", "dl_ipm", %cov)
call estimar("vm_pre",  "1996m02", "2001m12", "2", "dl_ipm", "c")
call estimar("vm_post", "2002m01", "2026m07", "2", "dl_ipm", %cov)

wfsave "traspaso.wf1"

' Base final en CSV
pagesave(type=text) resultados\base_final.csv @keep tc ipc ipm pbi pimp tib tref ipcext ipcusa ipc_d11 pbi_d11 dl_tc dl_ipc dl_ipm dl_pbi dl_pimp d_tib dln_ipc dln_ipm dln_pbi du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07
