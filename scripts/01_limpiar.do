*===============================================================================
* Proyecto: Dinámica y Elasticidad de las Exportaciones Vitivinícolas Chilenas
* Integrante: Tomás Troncoso
* Do.File:   01_limpiar.do
* Objetivo: Importar datos raw de ODEPA y del Banco central, para asi limpiar y
*           unir las bases de datos, tambien se revisara y declarara en caso de
*           haber datos faltantes/outliers y exportar base lista en data/processed/
*===============================================================================

clear all
set more off

capture confirm file "data/raw/reporte_mdce_20261117.xls"
if _rc != 0 {
    capture confirm file "../data/raw/reporte_mdce_20261117.xls"
    if _rc == 0 {
        cd ".."
    }
    else {
        di as error "ERROR: No se encuentra la carpeta data/raw/. Fije el directorio en la raíz del proyecto (Exportación_de_Vinos/)."
        exit 601
    }
}

capture mkdir "data"
capture mkdir "data/processed"
capture mkdir "output"

capture log close
log using "output/01_limpiar.log", replace text



*-------------------------------------------------------------------------------
* 1. Importar y Concatenar las bases de ODEPA (2016-2020 y 2021-2025).
*-------------------------------------------------------------------------------
* Se lee desde A2 sin firstrow para evitar conflictos de codificación con tildes

confirm file "data/raw/reporte_mdce_20261117.xls"
confirm file "data/raw/reporte_mdce_20261118.xls"
confirm file "data/raw/TCB_531_IND_TCRYCOMP.xlsx"


import excel "data/raw/reporte_mdce_20261118.xls", sheet("MDCE") cellrange(A2) clear
tempfile odepa_21_25
save `odepa_21_25'

* Cargar 2016-2020 en memoria y pegar 2021-2025 debajo
import excel "data/raw/reporte_mdce_20261117.xls", sheet("MDCE") cellrange(A2) clear
append using `odepa_21_25' // pegar las filas del local debajo de las nuevas.


* Renombrar variables
rename A origen
rename B destino
rename C producto
rename D anio
rename E mes_txt
rename F volumen
rename G fob

* Formato numérico
destring anio volumen fob, replace

* Convertir mes en texto a número (1-12)
gen mes = .
replace mes = 1  if mes_txt == "Enero"
replace mes = 2  if mes_txt == "Febrero"
replace mes = 3  if mes_txt == "Marzo"
replace mes = 4  if mes_txt == "Abril"
replace mes = 5  if mes_txt == "Mayo"
replace mes = 6  if mes_txt == "Junio"
replace mes = 7  if mes_txt == "Julio"
replace mes = 8  if mes_txt == "Agosto"
replace mes = 9  if mes_txt == "Septiembre"
replace mes = 10 if mes_txt == "Octubre"
replace mes = 11 if mes_txt == "Noviembre"
replace mes = 12 if mes_txt == "Diciembre"

* Crear variable de fecha mensual Stata
gen ym = ym(anio, mes)
format ym %tm

* Limpiar nombres de categorías (quitar prefijo "(Grp) ")
replace producto = strtrim(subinstr(producto, "(Grp)", "", .))
encode producto, gen(prod_id)

* Verificar duplicados y valores no positivos
duplicates report prod_id ym
assert volumen > 0 & !missing(volumen)
assert fob > 0 & !missing(fob)

tempfile odepa_limpia
save `odepa_limpia' // local_Odepa_final

*-------------------------------------------------------------------------------
* 2. Importar base del Banco Central (TCR y dolar observado).
*-------------------------------------------------------------------------------
* Los datos comienzan en la fila 4 de la hoja "Cuadro"
import excel "data/raw/TCB_531_IND_TCRYCOMP.xlsx", sheet("Cuadro") cellrange(A4:C123) clear

rename B dolar_obs
rename C tcr
destring dolar_obs tcr, replace

* Crear fecha mensual exacta desde 2016m1 hasta 2025m12
gen ym = ym(2016, 1) + _n - 1
format ym %tm

keep ym dolar_obs tcr
assert !missing(dolar_obs) & !missing(tcr)

tempfile bcch_limpia
save `bcch_limpia' // local Bcch

*-------------------------------------------------------------------------------
* 3. Unir bases (locales) y generar variables.
*-------------------------------------------------------------------------------
use `odepa_limpia', clear
merge m:1 ym using `bcch_limpia', assert(match) nogenerate // verificar si todas las filas se emparejaron

* Variables derivadas y transformaciones logarítmicas (para elasticidades)
gen precio_fob = fob / volumen
gen ln_vol     = ln(volumen)
gen ln_fob     = ln(fob)
gen ln_precio  = ln(precio_fob)
gen ln_tcr     = ln(tcr)
gen ln_dolar   = ln(dolar_obs)

* Etiquetas de variables
label var ym         "Mes-Año (formato mensual)"
label var producto   "Categoría de vino exportado"
label var prod_id    "ID numérico de categoría de vino"
label var volumen    "Volumen exportado (litros)"
label var fob        "Valor exportado (US$ FOB)"
label var precio_fob "Precio implícito de exportación (US$/litro)"
label var dolar_obs  "Dólar observado nominal (CLP/USD)"
label var tcr        "Índice de Tipo de Cambio Real (1986=100)"
label var ln_vol     "Logaritmo natural del volumen exportado"
label var ln_fob     "Logaritmo natural del valor FOB"
label var ln_precio  "Logaritmo natural del precio implícito"
label var ln_tcr     "Logaritmo natural del TCR"
label var ln_dolar   "Logaritmo natural del dólar observado"

*-------------------------------------------------------------------------------
* 4. Auditoria de datos faltantes/outliers (Criterio 1.5 * IQR por categoria)
*-------------------------------------------------------------------------------
* 4.1 Verificar balance del panel (faltantes estructurales)
tab anio producto // la categoría Vinos entre 2 y 10 litros no tiene ninguna observación en el año 2016.

* En general: 0 faltantes internos (NA) y 0 duplicados en las 468 observaciones.
* Faltante estructural: "Vinos entre 2 y 10 litros" no registra datos en 2016
* (108 meses vs. 120 en las demás categorías), debido a que esta glosa
* arancelaria comenzó a reportarse en ODEPA a partir de enero del 2017.
* Se conserva conscientemente como un panel desbalanceado (N = 468).

* 4.2 Identificar outliers por categoría en volumen y FOB (sin eliminarlos)
foreach v in volumen fob {
    gen out_`v' = 0
    levelsof prod_id, local(prods)
    foreach p of local prods {
        quietly summarize `v' if prod_id == `p', detail
        local iqr = r(p75) - r(p25)
        local low = r(p25) - 1.5 * `iqr'
        local high = r(p75) + 1.5 * `iqr'
        replace out_`v' = 1 if prod_id == `p' & (`v' < `low' | `v' > `high')
    }
    label var out_`v' "Indicador outlier 1.5*IQR en `v' (por categoría)"
}


tab producto out_volumen
tab producto out_fob

* En general: Se detectan 15 outliers en volumen (3,2%) y 13 en FOB (2,8%),
* concentrados en espumosos, granel y 2 a 10 L (0 en Vino con denominacion de origen).
* Decisión: NO se eliminan observaciones, sino que se marcan con indicadores
* binarios (out_volumen, out_fob) para trazabilidad y pruebas de robustez.
* Esto porque responden a fenómenos reales del comercio vitivinícola
* (estacionalidad navideña en espumosos y shocks de demanda en 2020), no a
* errores de digitación; además, el uso de logaritmos (ln_vol, ln_fob)
* amortigua naturalmente su peso en las estimaciones MCO.

* Declarar estructura de panel y ordenar
xtset prod_id ym
sort prod_id ym

*-------------------------------------------------------------------------------
* 5. Exportar la base limpia a data/processed/
*-------------------------------------------------------------------------------
keep prod_id producto anio mes ym volumen fob precio_fob ///
     dolar_obs tcr ln_vol ln_fob ln_precio ln_tcr ln_dolar ///
     out_volumen out_fob

save "data/processed/vinos_limpios.dta", replace
export delimited using "data/processed/vinos_limpios.csv", replace

log close