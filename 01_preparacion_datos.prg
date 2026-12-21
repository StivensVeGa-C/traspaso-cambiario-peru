' 01_preparacion_datos.prg
' Traspaso cambiario en el Peru (1996-2026) - Stivens Vega
' Importa la base de BCRPData, arma las series, aplica X-13 y crea
' las variables y dummies del modelo.
' Antes: abrir base_bcrp.xlsx en Excel y guardarlo otra vez como .xlsx
' (EViews no lee el archivo original de BCRPData).

' Carpeta del proyecto (cambiar)
cd "C:\Users\Stivens\OneDrive - Universidad Nacional Mayor de San Marcos\Documentos\MACRO"

' Importar datos. Columnas: tc, inflacion EE.UU., IPC externo, PBI, tasa
' de referencia, interbancaria, IPM (var %), IPC, precios de importacion
wfopen(wf=traspaso, page=mensual) "base_bcrp.xlsx" range="Mensuales!B3:J372" colhead=0 names=("tc","infusa","ipcext","pbi","tref","tib","ipm_v","ipc","pimp") na="n.d."

' Fechas: la primera fila es dic-1995
pagestruct(freq=m, start=1995m12)

' Etiquetas
tc.label(d) Tipo de cambio bancario, promedio del periodo (S/ por US$)
tc.label(s) BCRP, PN01210PM
infusa.label(d) Inflacion EE. UU., var % mensual, sin desestacionalizar
infusa.label(s) BCRP, PN01250PM
ipcext.label(d) IPC externo multilateral (2009=100)
ipcext.label(s) BCRP, PN09828PM
pbi.label(d) PBI, indice 2007=100, sin desestacionalizar
pbi.label(s) BCRP, PN01770AM
tref.label(d) Tasa de referencia de la politica monetaria (%)
tref.label(s) BCRP, PD04722MM
tib.label(d) Tasa interbancaria promedio en MN (%)
tib.label(s) SBS via BCRP, PN07819NM
ipm_v.label(d) Indice de precios al por mayor, var % mensual
ipm_v.label(s) BCRP, PN01286PM
ipc.label(d) IPC Lima Metropolitana (dic.2021=100)
ipc.label(s) INEI via BCRP, PN38705PM
pimp.label(d) Indice de precios nominales de importaciones (2007=100, en US$)
pimp.label(s) BCRP, PN38919BM

' Control: n y medias en tab_control1
group g_crudas tc infusa ipcext pbi tref tib ipm_v ipc pimp
freeze(tab_control1) g_crudas.stats(i)

' IPM: el BCRP solo da la variacion mensual, se reconstruye el indice
' encadenando (dic-1995 = 100). Igual con el IPC de EE.UU.
series ipm = na
smpl 1995m12 1995m12
ipm = 100
smpl 1996m01 @last
ipm = ipm(-1) * (1 + ipm_v/100)
smpl @all
ipm.label(d) IPM reconstruido por encadenamiento (dic-1995=100)

series ipcusa = na
smpl 1995m12 1995m12
ipcusa = 100
smpl 1996m01 @last
ipcusa = ipcusa(-1) * (1 + infusa/100)
smpl @all
ipcusa.label(d) IPC EE. UU. reconstruido (dic-1995=100), sin desestacionalizar

' Control: ipm(2001m12) = 133.4083, ipm(2026m09) = 248.1507
series v12_ipm = 100*(ipm/ipm(-12) - 1)

' X-13 solo en IPC, PBI y series externas. IPM y precios de importacion
' no tienen estacionalidad identificable (M7 > 1), no se ajustan.
smpl 1995m12 2026m09
ipc.x13(save="d11", tf="log") @x11arima @x11
ipcext.x13(save="d11", tf="log") @x11arima @x11
ipcusa.x13(save="d11", tf="log") @x11arima @x11

smpl 1995m12 2026m07
pbi.x13(save="d11", tf="log") @x11arima @x11

smpl @all

' Variaciones mensuales (100*dlog)
series dl_tc   = 100*dlog(tc)          ' depreciacion (no estacional)
series dl_ipc  = 100*dlog(ipc_d11)     ' inflacion IPC s.a.
series dl_ipm  = 100*dlog(ipm)         ' sin ajuste estacional
series dl_pbi  = 100*dlog(pbi_d11)     ' crecimiento PBI s.a.
series dl_pimp = 100*dlog(pimp)        ' sin ajuste estacional
series dl_pext = 100*dlog(ipcext_d11)  ' robustez
series dl_pusa = 100*dlog(ipcusa_d11)  ' robustez

' Sin desestacionalizar (robustez con dummies mensuales)
series dln_ipc = 100*dlog(ipc)
series dln_ipm = 100*dlog(ipm)
series dln_pbi = 100*dlog(pbi)

' Interbancaria en primera diferencia
series d_tib = d(tib)

' Variaciones a 12 meses (solo para graficos)
series v12_tc  = 100*(tc/tc(-12) - 1)
series v12_ipc = 100*(ipc/ipc(-12) - 1)
series v12_pbi = 100*(pbi/pbi(-12) - 1)

' Dummy de metas de inflacion (1 desde 2002)
series mei = (@year >= 2002)
mei.label(d) 1 desde ene-2002 (metas explicitas de inflacion)

' Dummies de impulso de la pandemia (mar-jul 2020)
series du_2020m03 = 0
series du_2020m04 = 0
series du_2020m05 = 0
series du_2020m06 = 0
series du_2020m07 = 0
smpl 2020m03 2020m03
du_2020m03 = 1
smpl 2020m04 2020m04
du_2020m04 = 1
smpl 2020m05 2020m05
du_2020m05 = 1
smpl 2020m06 2020m06
du_2020m06 = 1
smpl 2020m07 2020m07
du_2020m07 = 1
smpl @all
group g_covid du_2020m03 du_2020m04 du_2020m05 du_2020m06 du_2020m07

' Graficos
smpl 1996m01 @last
graph gr_tc_ipc.line v12_tc v12_ipc
gr_tc_ipc.addtext(t) Depreciacion e inflacion IPC (var. % 12 meses)
gr_tc_ipc.draw(line, bottom, color(gray)) 2002m01

graph gr_tc_ipm.line v12_tc v12_ipm
gr_tc_ipm.addtext(t) Depreciacion e inflacion IPM (var. % 12 meses)
gr_tc_ipm.draw(line, bottom, color(gray)) 2002m01

' PBI original vs desestacionalizado
series l_pbi    = log(pbi)
series l_pbi_sa = log(pbi_d11)
graph gr_pbi_sa.line l_pbi l_pbi_sa
gr_pbi_sa.addtext(t) PBI: original vs desestacionalizado (log)

graph gr_modelo.line(m) dl_tc dl_ipc dl_ipm dl_pbi dl_pimp tib
gr_modelo.addtext(t) Variables del modelo (100*dlog, s.a.; tasa en nivel)
smpl @all

' Estadisticas antes y despues de 2002
group g_desc dl_tc dl_ipc dl_ipm dln_ipc dln_ipm dl_pimp dl_pbi tib

smpl 1996m02 2001m12
freeze(tab_desc_pre) g_desc.stats
freeze(tab_cor_pre) g_desc.cor

smpl 2002m01 2026m07
freeze(tab_desc_post) g_desc.stats
freeze(tab_cor_post) g_desc.cor

smpl @all

' Guardar
wfsave "traspaso.wf1"

