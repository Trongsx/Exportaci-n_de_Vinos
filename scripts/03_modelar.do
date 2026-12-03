*===============================================================================
* Proyecto: Dinámica y Elasticidad de las Exportaciones Vitivinícolas Chilenas
* Integrante: Tomás Troncoso
* Do-File:  03_modelar.do
* Objetivo: Estimar elasticidades de volumen y valor FOB ante variaciones del
*           TCR por categoría de vino (MCO con errores robustos y rezagos)
*===============================================================================

clear all
set more off

capture confirm file "data/processed/vinos_limpios.dta"
if _rc != 0 {
    capture confirm file "../data/processed/vinos_limpios.dta"
    if _rc == 0 {
        cd ".."
    }
    else {
        di as error "ERROR: No se encuentra data/processed/vinos_limpios.dta."
        di as error "Verifique que ejecutó 01_limpiar.do y que el directorio esté en la raíz (Exportación_de_Vinos/)."
        exit 601
    }
}

capture mkdir "output"
capture mkdir "output/tablas"

* Verificar que esttab (paquete estout) esté instalado
capture which esttab
if _rc ssc install estout

capture log close
log using "output/03_modelar.log", replace text

*-------------------------------------------------------------------------------
* 1. Cargar base limpia y declarar estructura de panel
*-------------------------------------------------------------------------------
confirm file "data/processed/vinos_limpios.dta"
use "data/processed/vinos_limpios.dta", clear

xtset prod_id ym // identifica a cada grupo e indica el orden cronológico mensual

* Etiquetas para encabezados de tabla
local lbl1 "Vino D.O."
local lbl2 "Granel"
local lbl3 "2 a 10 L"
local lbl4 "Espumosos"

*-------------------------------------------------------------------------------
* 2. Modelo 1 (Base): Elasticidad del Volumen Exportado respecto al TCR
*    Especificación: ln(Volumen_t) = b_0 + b_1*ln(TCR_t) + e_t
*-------------------------------------------------------------------------------
eststo clear
forvalues p = 1/4 {
    eststo vol_`p': regress ln_vol ln_tcr if prod_id == `p', vce(robust)
}

* Mostrar en pantalla/log
esttab vol_1 vol_2 vol_3 vol_4, ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ar2 scalars(N) ///
    title("Modelo 1: Elasticidad del Volumen Exportado ante el TCR (MCO Robusto)")

	
* Exportar en LaTeX (.tex)
esttab vol_1 vol_2 vol_3 vol_4 using "output/tablas/modelo1_volumen_tcr.tex", replace ///
    booktabs nonotes substitute(_ _) ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    coeflabels(ln_tcr "$\ln(\text{TCR}_t)$" _cons "Constante") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N r2 r2_a, fmt(%9.0fc %9.3f %9.3f) labels("Observaciones" "\$R^2\$" "\$R^2\$ ajustado"))

*-------------------------------------------------------------------------------
* 3. Modelo 2 (Base): Elasticidad del Valor FOB respecto al TCR
*    Especificación: ln(FOB_t) = b0 + b1*ln(TCR_t) + e_t
*-------------------------------------------------------------------------------
eststo clear
forvalues p = 1/4 {
    eststo fob_`p': regress ln_fob ln_tcr if prod_id == `p', vce(robust)
}

* Mostrar en pantalla/log
esttab fob_1 fob_2 fob_3 fob_4, ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ar2 scalars(N) ///
    title("Modelo 2: Elasticidad del Valor FOB ante el TCR (MCO Robusto)")

* Exportar en LaTeX (.tex)
esttab fob_1 fob_2 fob_3 fob_4 using "output/tablas/modelo2_fob_tcr.tex", replace ///
    booktabs nonotes substitute(_ _) ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    coeflabels(ln_tcr "$\ln(\text{TCR}_t)$" _cons "Constante") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
   stats(N r2 r2_a, fmt(%9.0fc %9.3f %9.3f) labels("Observaciones" "\$R^2\$" "\$R^2\$ ajustado"))
   
*-------------------------------------------------------------------------------
* 4. Modelo 3 (Robustez): Volumen con rezago del TCR y estacionalidad mensual
*    Especificación: ln(Volumen_t) = b0 + b1*ln(TCR_t) + b2*ln(TCR_{t-1}) + mes_m + e_t
*-------------------------------------------------------------------------------
eststo clear
forvalues p = 1/4 {
    eststo rob_`p': regress ln_vol ln_tcr L.ln_tcr i.mes if prod_id == `p', vce(robust)
}

* Mostrar en pantalla/log
esttab rob_1 rob_2 rob_3 rob_4, ///
    keep(ln_tcr L.ln_tcr _cons) ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ar2 scalars(N) ///
    title("Modelo 3 (Robustez): Volumen con rezago del TCR y efectos fijos de mes")

* Exportar en LaTeX (.tex)
esttab rob_1 rob_2 rob_3 rob_4 using "output/tablas/modelo3_robustez_rezago.tex", replace ///
    booktabs nonotes substitute(_ _) ///
    keep(ln_tcr L.ln_tcr _cons) ///
    mtitles("`lbl1'" "`lbl2'" "`lbl3'" "`lbl4'") ///
    coeflabels(ln_tcr "$\ln(\text{TCR}_t)$" L.ln_tcr "$\ln(\text{TCR}_{t-1})$" _cons "Constante") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
 stats(N r2 r2_a, fmt(%9.0fc %9.3f %9.3f) labels("Observaciones" "\$R^2\$" "\$R^2\$ ajustado"))

log close