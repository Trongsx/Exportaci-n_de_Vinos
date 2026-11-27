# Entrega de Proyecto Final
## Hito 1
### Fundamentos de Programación para Análisis Económico · UdeC-EAN

# ============================================================
#  H1 — Propuesta
# Autor: [Tomás Troncoso]      Fecha: [2026-11-17]
# ============================================================

## Pregunta de Investigación
¿Cuál es la elasticidad del valor FOB y el volumen exportado de las distintas 
categorías de vino chileno ante fluctuaciones en el Tipo de Cambio Real (TCR) 
durante los últimos 10 años?

## Fuentes de Datos
Las bases de datos originales se encuentran en la carpeta `data/raw/`.
**Oficina de Estudios y Políticas Agrarias (ODEPA):** Matriz detallada de comercio exterior. 
 *Fecha de descarga:* 17 de noviembre de 2026. 
 *Enlace:* [https://reportes.odepa.gob.cl/matriz-comex/matriz.do](https://reportes.odepa.gob.cl/matriz-comex/matriz.do)
 
**Banco Central de Chile:** Base de Datos Estadísticos (Tipo de Cambio Real y Dólar Observado).
 *Fecha de descarga:* 17 de noviembre de 2026. 
 *Enlace:* [https://si3.bcentral.cl/Siete/](https://si3.bcentral.cl/Siete/)

### Justificación de Herramientas (Reparto R/Stata)
**Stata:** Se utiliza de forma exclusiva para las fases de limpieza (`01_limpiar.do`) 
y estimación (`02_modelar.do`) debido a su eficiencia y estabilidad en la gestión 
de bases de datos, además de su robustez base para pruebas de diagnóstico en series de tiempo.

**R:** Se emplea en la fase de reporte (`03_reporte.R`) para aprovechar librerías 
gráficas como `ggplot2` y de tabulación como `modelsummary`.



# ============================================================
#  H2 — Limpieza de datos
# Autor: [Tomás Troncoso]      Fecha: [2026-11-26]
# ============================================================

## Limpieza de datos: faltantes y outliers

La auditoría en `scripts/01_limpiar.do` confirma **0 valores faltantes internos (`NA`)** y 
**0 duplicados** en las 468 observaciones resultantes (cruce exitoso entre ODEPA y el Banco Central). 
Se identifica un único **faltante estructural** en la categoría *Vinos entre 2 y 10 litros*, 
que no registra observaciones en 2016 (108 meses frente a 120 en las demás categorías)
debido a que esa glosa arancelaria comenzó a reportarse a partir de enero de 2017, 
se decidió **no imputar** estos 12 meses para evitar sesgos artificiales, 
conservando un panel desbalanceado ($N = 468$). 
Respecto a los **outliers**, detectan 15 casos en volumen (3,2%) y 13 en valor FOB (2,8%), 
concentrados en espumosos, granel y 2 a 10 litros (0 en Vino D.O.). 
e decidió **mantener todas las observaciones** y marcarlas mediante indicadores 
binarios (`out_volumen`, `out_fob`), ya que reflejan fenómenos reales del sector 
y no errores de digitación, además, la transformación logarítmica amortigua 
naturalmente su peso en las estimaciones MCO.

## Descriptivos y visualizaciones (`scripts/02_describir.R`)
- Se generaron estadísticas descriptivas por categoría de vino y para las series 
macroeconómicas (`output/tablas/descriptivos_vinos.csv` y `descriptivos_macro.csv`).
- Se construyeron dos figuras con `ggplot2` y `patchwork`:
  - `output/figuras/fig01_evolucion_series.png`: evolución mensual del volumen exportado por categoría junto al índice TCR (2016–2025).
  - `output/figuras/fig02_dispersion_tcr_volumen.png`: dispersión log-log con tendencia MCO entre $\ln(\text{TCR})$ y $\ln(\text{Volumen})$.

## Estimación econométrica (`scripts/03_modelar.do`)
Con el panel declarado mediante `xtset prod_id ym`, se estimaron tres especificaciones 
MCO con errores estándar robustos (`vce(robust)`) automatizadas por categoría 
(`forvalues` + `esttab`), exportando las tablas a `output/tablas/` y el registro 
completo en `output/03_modelar.log`:

- **Modelo 1 (Volumen):** $\ln(\text{Volumen}_t) = \beta_0 + \beta_1 \ln(\text{TCR}_t) + \varepsilon_t$ (`modelo1_volumen_tcr.txt`).
- **Modelo 2 (Valor FOB):** $\ln(\text{FOB}_t) = \beta_0 + \beta_1 \ln(\text{TCR}_t) + \varepsilon_t$ (`modelo2_fob_tcr.txt`).
- **Modelo 3 (Robustez):** incorpora rezago del TCR (`L.ln_tcr`) y efectos fijos mensuales (`i.mes`) (`modelo3_robustez_rezago.txt`).


```markdown
## Declaración de autoría humana y uso de tecnologías digitales emergentes
- Integrantes y responsabilidades: Tomás Troncoso (tranajo individual)
- Herramienta(s) de IA utilizada(s): Gemini (3.1 Pro) (o «ninguna»)
- Para qué se usaron: En el Hito 1 se uso para explorar alternativas 
de temas y en la redacción del pdf subido (sea específico por tarea).
En el Hito 2 se utilizo principalmente para resolver dudas de codigo referentes a 
Stata principalmente en la parte de modelación.
- Qué hizo el equipo: Búsqueda, filtrado y descarga de datos, definición de la 
pregunta de investigación, diseño de la especificación del modelo y de la
estructura del informe y sus fases.
- Verificación: confirmamos que entendemos y podemos explicar todo lo que
entregamos, incluido cada línea de código.


```