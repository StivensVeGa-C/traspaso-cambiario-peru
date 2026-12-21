# Traspaso del tipo de cambio a precios en el Perú (1996–2026)

Proyecto de macroeconometría. La pregunta que quiero responder es cuánto de una depreciación del sol pasa a la inflación y si eso cambió con las metas de inflación del BCRP (2002).

Stivens Vega – Economía (UNAC) / Administración, Finanzas (UNMSM)

![Traspaso a 12 meses](resultados/fig_ventana_movil.png)

## Resultados

Traspaso acumulado a 12 meses (entre corchetes, banda al 90 %):

| | 1996–2001 | 2002–2026 |
|---|---|---|
| IPC | 0.15 [−0.08; 0.32] | 0.07 [0.01; 0.12] |
| IPM | 0.43 [0.22; 0.68] | 0.15 [0.04; 0.28] |

- Con metas de inflación, el traspaso al IPC es bajo: de cada 10 % de depreciación, unos 0.7 puntos llegan al IPC en un año.
- En el IPM la caída después de 2002 es clara. En el IPC también baja, pero la estimación previa a 2002 es imprecisa.
- Bai-Perron encuentra un quiebre en noviembre de 2002.
- En 2021–22 el traspaso subió temporalmente, hasta 0.36 en la ventana móvil.

## A partir de esto se concluye que...

- **Regla práctica:** una depreciación de 10 % sube el IPC en unos 0.7 puntos porcentuales en un año, casi todo en los primeros tres meses. En precios al por mayor el efecto es de unos 1.5 puntos.
- **Política monetaria:** con un traspaso bajo, el BCRP puede dejar que el tipo de cambio absorba choques moderados sin poner en riesgo la meta de inflación.
- **Pero no es fijo:** en una depreciación grande y persistente, como la de 2021–22, el traspaso puede multiplicarse. Usar el promedio en esos casos subestima el efecto sobre la inflación.
- **Empresas:** los costos mayoristas responden más y más rápido que los precios al consumidor, así que parte de la depreciación la absorben los márgenes de productores y comerciantes.
- **Credibilidad:** la caída coincide con la adopción de metas de inflación. Mantener las expectativas ancladas es lo que sostiene un traspaso bajo.
  

## Método

- Datos mensuales de BCRPData: tipo de cambio, IPC, IPM, PBI, tasa interbancaria y precios de importación.
- Pruebas ADF, PP y KPSS, criterios de rezagos y Johansen. Las series son I(1) y no hay cointegración, así que el VAR va en diferencias.
- VAR(2) con Cholesky (precios de importación, PBI, tipo de cambio, precio, tasa), estimado antes y después de 2002.
- Chow, Wald con interacciones, Bai-Perron y una ventana móvil de 72 meses.
- Robustez: otro orden de Cholesky, dummies estacionales, otro precio externo, otras muestras y rezagos, variaciones a 12 meses y VEC.

Las decisiones están anotadas en `docs/decisiones.md`.

## Archivos

- `01_preparacion_datos.prg` a `05_robustez.prg`: programas de EViews, en orden.
- `base_bcrp.xlsx`: datos descargados de BCRPData.
- `resultados/`: tablas y gráficos que generan los programas.
- `docs/decisiones.md`: bitácora de decisiones.

Para replicar, cambia la ruta del `cd` en cada programa (y la del `exec` en el 02) y córrelos en orden desde el 02.

## Nota

Usé Claude (IA) como apoyo para revisar el código y redactar la documentación. Las estimaciones las corrí en EViews.

## Referencias

- Miller, S. (2003). Estimación del pass-through del tipo de cambio a precios: 1995–2002. *Revista Estudios Económicos*, 10, BCRP.
- Winkelried, D. (2014). Exchange rate pass-through and inflation targeting in Peru. *Empirical Economics*, 46(4).
- McCarthy, J. (2007). Pass-through of exchange rates and import prices to domestic inflation in some industrialized economies. *Eastern Economic Journal*, 33(4).
- Taylor, J. B. (2000). Low inflation, pass-through, and the pricing power of firms. *European Economic Review*, 44(7).
- Bai, J. y Perron, P. (2003). Computation and analysis of multiple structural change models. *Journal of Applied Econometrics*, 18(1).

Licencia MIT.
