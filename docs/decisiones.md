# Decisiones

Notas de por qué elegí cada cosa.

## Datos

- **Tipo de cambio promedio del mes**, porque el IPC también es promedio del mes.
- **IPM reconstruido** encadenando la variación mensual (el BCRP no da el índice). Lo comprobé con la variación a 12 meses publicada y coincide.
- **Muestra desde 1996.** Antes es la salida de la hiperinflación y es otro régimen.
- **Precio externo:** índice de precios de importación en US$. Como robustez usé el IPC externo y el de EE. UU.
- **Tasa interbancaria** en toda la muestra, porque es la única continua. Antes de 2002 reflejaba liquidez (39 % en 1998) y después sigue a la tasa de referencia, así que hay que tenerlo en cuenta al comparar.
- **X-13 solo en IPC y PBI.** En el IPM y los precios de importación la estacionalidad no es identificable (M7 > 1).
- **Variaciones mensuales (100·Δln)** y no a 12 meses. Las de 12 meses se solapan y generan autocorrelación.
- **Pandemia:** una dummy por mes de marzo a julio de 2020. La de julio la agregué porque el residuo del PBI de ese mes (la reapertura) generaba autocorrelación. Con la dummy, el traspaso no cambia.

## Modelo

- **VAR en diferencias.** Las series son I(1) y Johansen no encuentra cointegración en la muestra completa (p = 0.32). Desde 2002 está en el borde, así que probé un VEC como robustez.
- **2 rezagos.** Desde 2002 los eligen AIC y FPE (SC y HQ eligen 1). Antes de 2002, con 1 rezago la LM queda en el borde, y con 2 queda limpia. Usé el mismo número en los dos periodos para comparar.
  - Limitación: desde 2002 queda algo de autocorrelación en el rezago 2 (p = 0.008). Con 3 rezagos desaparece, y el traspaso pasa de 0.066 a 0.085.
- **Orden de Cholesky:** precios de importación, PBI, tipo de cambio, precio y tasa, siguiendo la cadena de distribución de McCarthy (2007). Lo más discutible es que el precio no afecte al tipo de cambio en el mismo mes, por eso probé el orden al revés.
- **Bandas:** por Monte Carlo y bootstrap, porque se rechaza la normalidad.

## Cambio estructural

- **Bai-Perron** da un quiebre en noviembre de 2002. Lo leo como "consistente con" las metas, no como prueba causal: en esos años también estuvieron la desdolarización y la Ley 28300 (2004).
- **Las interacciones** con la dummy de metas son significativas en conjunto, pero su suma no. Cambió más el momento en que llega el efecto que su tamaño.
- **Ventana de 72 meses**, igual a la muestra antes de 2002 y a la que usa Winkelried. Con 60 y 96 meses sale el mismo patrón.
- **Las ventanas del IPM en 2009–13 dan negativo.** Es la crisis: el sol se depreció mientras caían los precios internacionales, y Cholesky no separa bien los dos choques. No lo tomo como un resultado.

## Robustez (traspaso al IPC desde 2002)

| Prueba | Traspaso |
|---|---|
| Base | 0.07 |
| Precio antes que el tipo de cambio | 0.02 |
| Dummies mensuales en vez de X-13 | 0.07 |
| IPC externo / IPC de EE. UU. | 0.06 / 0.05 |
| Hasta 2019 | 0.05 |
| 1 / 3 / 4 rezagos | 0.07 / 0.085 / 0.07 |
| Desde 2003 | 0.07 |
| Variaciones a 12 meses | 0.11–0.13 |
| VEC | 0.11 |

En todos los casos el traspaso queda bajo.
