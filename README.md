# Dinámica y Elasticidad de las Exportaciones Vitivinícolas Chilenas (2016–2025)

Proyecto final del curso **Fundamentos de Programación para Análisis Económico** (Escuela de Administración y Negocios, Universidad de Concepción – Campus Chillán, 2026).

* **Autor:** Tomás Troncoso
* **Repositorio:** https://github.com/Trongsx/Exportaci-n_de_Vinos.git

---

## 1. Pregunta de investigación y relevancia

> **¿Cuál es la elasticidad o sensibilidad del valor (FOB) y del volumen de las exportaciones del vino chileno ante fluctuaciones en el Tipo de Cambio Real (TCR) durante los últimos 10 años (2016–2025)?**

Conocer esta sensibilidad permite a la industria vitivinícola proyectar márgenes y ajustar estrategias comerciales frente a ciclos cambiarios, además de aportar evidencia empírica para evaluar la competitividad exportadora por gama de producto. Contrario a la hipótesis inicial de una elasticidad positiva, los datos muestran una **asociación negativa** entre el TCR y los envíos en volumen y valor FOB durante 2016–2025.

---

## 2. Estructura del repositorio

```text
Exportaci-n_de_Vinos/
├── data/
│   ├── raw/                          # Bases originales sin editar (< 100 MB)
│   │   ├── reporte_mdce_20261117.xls # Exportaciones de vino ODEPA (2016–2020)
│   │   ├── reporte_mdce_20261118.xls # Exportaciones de vino ODEPA (2021–2025)
│   │   └── TCB_531_IND_TCRYCOMP.xlsx # TCR y dólar observado Banco Central (2016–2025)
│   └── processed/                    # Bases limpias generadas por 01_limpiar.do
│       ├── vinos_limpios.dta
│       └── vinos_limpios.csv
├── scripts/
│   ├── 01_limpiar.do                 # Limpieza, unión, auditoría de missing/outliers (Stata)
│   ├── 02_describir.R                # Estadísticas descriptivas y figuras exploratorias (R)
│   └── 03_modelar.do                 # Estimación MCO robusta y exportación de tablas (Stata)
├── output/
│   ├── 01_limpiar.log                # Bitácora de ejecución de limpieza
│   ├── 03_modelar.log                # Bitácora de ejecución de modelos
│   ├── figuras/                      # Figuras en PNG (300 dpi) generadas por R
│   │   ├── fig01_evolucion_series.png
│   │   └── fig02_dispersion_tcr_volumen.png
│   └── tablas/                       # Tablas en CSV, TXT y LaTeX (.tex)
│       ├── descriptivos_vinos.csv
│       ├── descriptivos_vinos.tex
│       ├── descriptivos_macro.csv
│       ├── modelo1_volumen_tcr.tex
│       ├── modelo2_fob_tcr.tex
│       └── modelo3_robustez_rezago.tex
├── informe.tex                       # Código fuente del informe en LaTeX (Overleaf)
├── informe.pdf                       # Informe final compilado en PDF
├── presentacion.qmd                  # Código fuente de la presentación en Quarto
├── presentacion.html                 # Presentación autocontenida (embed-resources: true)
├── .gitignore                        # Exclusión de archivos temporales de R, Stata y OS
└── README.md                         # Documentación del proyecto
```

---

## 3. Fuentes de datos

Se integran dos fuentes públicas chilenas con frecuencia mensual para el período **enero de 2016 a diciembre de 2025** (120 meses):

1. **Oficina de Estudios y Políticas Agrarias (ODEPA)** — *Matriz Detallada de Comercio Exterior*
   * **Enlace:** https://reportes.odepa.gob.cl/matriz-comex/matriz.do
   * **Fecha de descarga:** 17 y 18 de noviembre de 2026 (`reporte_mdce_20261117.xls` y `reporte_mdce_20261118.xls`).
   * **Variables y cobertura:** Volumen exportado (litros) y valor exportado (US$ FOB) mensual para 4 categorías (*Vino con denominación de origen*, *Vinos a granel*, *Vinos entre 2 y 10 litros* y *Vinos espumosos*). Total: $N = 468$ observaciones (panel desbalanceado debido a que *Vinos entre 2 y 10 litros* comenzó a reportarse en ODEPA en enero de 2017, con 108 meses).
2. **Banco Central de Chile (BCCh)** — *Base de Datos Estadísticos (BDE)*
   * **Enlace:** https://si3.bcentral.cl/Siete/
   * **Fecha de descarga:** 17 de noviembre de 2026 (`TCB_531_IND_TCRYCOMP.xlsx`).
   * **Variables y cobertura:** Índice de Tipo de Cambio Real mensual (base promedio $1986 = 100$) y Dólar Observado nominal (CLP/USD), 120 observaciones mensuales (2016m1–2025m12).

*(Nota: Todos los archivos originales pesan menos de 100 MB y se encuentran intactos en `data/raw/`).*

---

## 4. Cómo reproducir el análisis desde cero

### Requisitos
* **Stata** (versión 18; el script `03_modelar.do` instala automáticamente el paquete `estout` si no está presente).
* **R y RStudio** (con Quarto instalado) y los paquetes: `tidyverse`, `scales`, `patchwork`, `knitr`, `modelsummary` y `tinytable`.

### Orden de ejecución
Todos los scripts utilizan **rutas relativas** ancladas a la raíz del repositorio (`Exportaci-n_de_Vinos/`):

1. **Limpieza y unión de datos (Stata):**
   * Abrir Stata en la carpeta raíz del proyecto y ejecutar `scripts/01_limpiar.do`.
   * *Salida:* Genera `data/processed/vinos_limpios.dta`, `data/processed/vinos_limpios.csv` y la bitácora `output/01_limpiar.log`. Documenta el faltante estructural de 2016 y marca los valores atípicos ($1{,}5 \times \text{IQR}$) sin eliminarlos.
2. **Estadísticas descriptivas y figuras (R):**
   * Abrir el proyecto en RStudio desde el archivo `.Rproj` en la raíz (con sesión limpia: *Session → Restart R*) y ejecutar `scripts/02_describir.R`.
   * *Salida:* Crea `output/figuras/fig01_evolucion_series.png`, `output/figuras/fig02_dispersion_tcr_volumen.png` y las tablas descriptivas en `output/tablas/`.
3. **Estimación econométrica y tablas (Stata):**
   * Ejecutar `scripts/03_modelar.do` en Stata.
   * *Salida:* Estima los modelos log-log de volumen (Modelo 1), valor FOB (Modelo 2) y robustez con rezago $\ln(\text{TCR}_{t-1})$ y efectos fijos mensuales (Modelo 3), exportando `modelo1_volumen_tcr.tex`, `modelo2_fob_tcr.tex`, `modelo3_robustez_rezago.tex` y `output/03_modelar.log`.
4. **Presentación e informe:**
   * En RStudio, abrir `presentacion.qmd` y presionar **Render** para generar `presentacion.html`.
   * En Overleaf, compilar `informe.tex` (con `output/figuras/` y `output/tablas/` cargados) usando `pdfLaTeX` para obtener `informe.pdf`.

---

## 5. Justificación del reparto entre Stata y R

El flujo sigue el principio de aprovechar las fortalezas de cada entorno conectándolos mediante archivos estandarizados en disco (`data/processed/` y `output/tablas/`):

* **Stata (`01_limpiar.do` y `03_modelar.do`):** Se empleó para la integración relacional de bases, la declaración explícita de la estructura de panel mensual (`xtset prod_id ym`), el uso nativo de operadores de rezago (`L.ln_tcr`) y variables factoriales (`i.mes`), la estimación con errores estándar robustos a heterocedasticidad (`vce(robust)`) y la automatización de regresiones y exportación directa a LaTeX mediante bucles (`foreach`, `forvalues`) y `esttab`.
* **R (`02_describir.R` y `presentacion.qmd`):** Se utilizó para el procesamiento tabular con `tidyverse`, la generación de gráficos multipanel de calidad publicable (`ggplot2` + `patchwork`) y la compilación de la presentación reproducible en Quarto (`revealjs` con `embed-resources: true`).

---

## 6. Declaración de autoría humana y uso de tecnologías digitales emergentes

* **Integrantes y responsabilidades:** Tomás Troncoso (autor único: formulación de la pregunta de investigación, descarga y validación de bases de datos, programación de limpieza y estimación en Stata, programación de descriptivos y figuras en R, redacción del informe en LaTeX y diseño de la presentación en Quarto).
* **Herramienta(s) de IA utilizada(s):** Google Gemini.
* **Para qué se usaron:** Asistencia en el desarrollo de código en Stata y R, verificación de portabilidad y rutas relativas del repositorio, configuración de opciones de exportación de tablas a formato LaTeX (`esttab` y `kable`), revisión de estructura del informe y asistencia en el armado de la plantilla Quarto.
* **Qué hizo el equipo:** Definición del problema económico y su relevancia, obtención y auditoría de las fuentes públicas (ODEPA y Banco Central de Chile), decisiones metodológicas sobre tratamiento de datos faltantes estructurales y valores atípicos, ejecución y validación de todos los scripts y análisis de los resultados económicos.
* **Verificación:** Confirmo que entiendo y puedo explicar todo lo que entrego, incluida cada línea de código.

