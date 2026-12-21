' 02_diagnostico.prg
' Traspaso cambiario en el Peru (1996-2026) - Stivens Vega
' Raiz unitaria (ADF, PP, KPSS), seleccion de rezagos y Johansen.
' Corre primero el 01. Los resultados se guardan en resultados.

' Carpeta del proyecto (cambiar aqui y en el exec)
cd "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO"

' exec necesita la ruta completa
exec "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO\01_preparacion_datos.prg"

' Variables en logaritmo
series l_tc     = log(tc)
series l_ipc_sa = log(ipc_d11)
series l_ipm    = log(ipm)
series l_pimp   = log(pimp)

' Raiz unitaria: niveles con tendencia, diferencias con constante
smpl 1996m01 2026m07
%series = "l_tc l_ipc_sa l_ipm l_pimp l_pbi_sa tib"
for %s {%series}
  for %t adf pp kpss
    if %t = "adf" then
      freeze(ur_{%t}_n_{%s}) {%s}.uroot({%t}, exog=trend, info=aic)
      freeze(ur_{%t}_d_{%s}) {%s}.uroot({%t}, exog=const, dif=1, info=aic)
    else
      freeze(ur_{%t}_n_{%s}) {%s}.uroot({%t}, exog=trend)
      freeze(ur_{%t}_d_{%s}) {%s}.uroot({%t}, exog=const, dif=1)
    endif
    ur_{%t}_n_{%s}.save(t=csv) resultados\ur_{%t}_n_{%s}
    ur_{%t}_d_{%s}.save(t=csv) resultados\ur_{%t}_d_{%s}
  next
next
smpl @all

' Seleccion de rezagos (0 a 8; antes de 2002 hasta 4, la muestra es corta)
group g_var dl_pimp dl_pbi dl_tc dl_ipc d_tib

smpl 1996m02 2026m07
var v_sel_full.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipc d_tib @ c du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07
freeze(lag_full) v_sel_full.laglen(8)
lag_full.save(t=csv) resultados\lag_full

smpl 2002m01 2026m07
var v_sel_post.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipc d_tib @ c du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07
freeze(lag_post) v_sel_post.laglen(8)
lag_post.save(t=csv) resultados\lag_post

smpl 1996m02 2001m12
var v_sel_pre.ls 1 2 dl_pimp dl_pbi dl_tc dl_ipc d_tib @ c
freeze(lag_pre) v_sel_pre.laglen(4)
lag_pre.save(t=csv) resultados\lag_pre
smpl @all

' Johansen: intercepto sin tendencia (opcion c), rezagos 1 a 4
group gj_ipc l_pimp l_tc l_ipc_sa
group gj_ipm l_pimp l_tc l_ipm

smpl 1996m01 2026m07
freeze(joh_ipc) gj_ipc.coint(c) 1 4
joh_ipc.save(t=csv) resultados\joh_ipc
freeze(joh_ipm) gj_ipm.coint(c) 1 4
joh_ipm.save(t=csv) resultados\joh_ipm

smpl 2002m01 2026m07
freeze(joh_ipc_post) gj_ipc.coint(c) 1 4
joh_ipc_post.save(t=csv) resultados\joh_ipc_post
smpl @all

' Guardar
wfsave "traspaso.wf1"
