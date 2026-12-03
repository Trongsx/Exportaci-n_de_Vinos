# ==============================================================================
# Proyecto: Dinámica y Elasticidad de las Exportaciones Vitivinícolas Chilenas
# Integrante: Tomás Troncoso
# Script:   02_describir.R
# Objetivo: Generar estadísticas descriptivas y figuras exploratorias a partir
#           de data/processed/vinos_limpios.csv
# ==============================================================================

# 1. Paquetes y carpetas de salida
library(tidyverse)
library(scales)
library(patchwork)
library(knitr)


dir.create("output/figuras", recursive = TRUE, showWarnings = FALSE)
dir.create("output/tablas",  recursive = TRUE, showWarnings = FALSE)


# 2. Importar base limpia
df <- read_csv("data/processed/vinos_limpios.csv", show_col_types = FALSE) |> 
  mutate(
    fecha = as.Date(paste(anio, mes, "01", sep = "-")),
    vol_millones = volumen / 1e6,   # Millones de litros
    fob_millones = fob / 1e6        # Millones de US$ FOB
  )


# 3. Tabla de estadísticas descriptivas por categoría
tabla_desc <- df |> 
  group_by(producto) |> 
  summarise(
    N              = n(),
    Vol_Media_ML   = mean(vol_millones),
    Vol_DE_ML      = sd(vol_millones),
    FOB_Media_MUS  = mean(fob_millones),
    FOB_DE_MUS     = sd(fob_millones),
    Precio_Media   = mean(precio_fob),
    Precio_DE      = sd(precio_fob),
    Outliers_Vol   = sum(out_volumen),
    .groups = "drop"
  )


# Resumen macroeconómico (120 meses únicos)
tabla_macro <- df |> 
  distinct(fecha, tcr, dolar_obs) |> 
  summarise(
    N           = n(),
    TCR_Media   = mean(tcr),
    TCR_DE      = sd(tcr),
    TCR_Min     = min(tcr),
    TCR_Max     = max(tcr),
    Dolar_Media = mean(dolar_obs),
    Dolar_DE    = sd(dolar_obs)
  )


print(tabla_desc)
print(tabla_macro)


write_csv(tabla_desc,  "output/tablas/descriptivos_vinos.csv")
write_csv(tabla_macro, "output/tablas/descriptivos_macro.csv")


tabla_desc_tex <- tabla_desc |>
  mutate(
    Vol_Media_ML  = round(Vol_Media_ML, 2),
    Vol_DE_ML     = round(Vol_DE_ML, 2),
    FOB_Media_MUS = round(FOB_Media_MUS, 2),
    FOB_DE_MUS    = round(FOB_DE_MUS, 2),
    Precio_Media  = round(Precio_Media, 2),
    Precio_DE     = round(Precio_DE, 2)
  ) |>
  knitr::kable(
    format    = "latex",
    booktabs  = TRUE,
    col.names = c("Categoría", "N", "Vol. Media", "Vol. DE", "FOB Media", "FOB DE", "Precio Media", "Precio DE", "Outliers"),
    align     = c("l", rep("r", 8))
  )

writeLines(as.character(tabla_desc_tex), "output/tablas/descriptivos_vinos.tex")


# 4. Gráfico limpio
tema_proyecto <- theme_minimal(base_size = 11) +
  theme(
    plot.title       = element_text(face = "bold", size = 12),
    plot.subtitle    = element_text(color = "grey30", size = 10),
    plot.caption     = element_text(color = "grey45", size = 8.5, hjust = 0),
    strip.text       = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    legend.position  = "none"
  )



# 5. Figura 1: Evolución mensual del volumen exportado y del TCR
p_vol <- ggplot(df, aes(x = fecha, y = vol_millones)) +
  geom_line(color = "#6A1B4D", linewidth = 0.7) +
  facet_wrap(~ producto, scales = "free_y", ncol = 2) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(
    title    = "Menor volumen exportado de vino en 2023–2025 coincide con los mayores niveles del TCR del período",
    subtitle = "Volumen mensual exportado por categoría (millones de litros), 2016–2025",
    x        = NULL,
    y        = "Millones de litros"
  ) +
  tema_proyecto



p_tcr <- df |> 
  distinct(fecha, tcr) |> 
  ggplot(aes(x = fecha, y = tcr)) +
  geom_line(color = "#1B4F72", linewidth = 0.8) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(
    subtitle = "Índice de Tipo de Cambio Real (TCR, base promedio 1986 = 100)",
    x        = "Año",
    y        = "Índice TCR",
    caption  = "Fuente: Elaboración propia con datos de ODEPA (2026) y Banco Central de Chile (2026)."
  ) +
  tema_proyecto

fig1 <- p_vol / p_tcr + plot_layout(heights = c(2.2, 1))



ggsave(
  filename = "output/figuras/fig01_evolucion_series.png",
  plot     = fig1,
  width    = 9,
  height   = 7,
  dpi      = 300,
  bg       = "white"
)


# 6. Figura 2: Relación log-log entre TCR y Volumen Exportado
fig2 <- ggplot(df, aes(x = ln_tcr, y = ln_vol)) +
  geom_point(alpha = 0.55, color = "#6A1B4D", size = 1.6) +
  geom_smooth(method = "lm", se = TRUE, color = "#1B4F72", fill = "#AED6F1", linewidth = 0.9) +
  facet_wrap(~ producto, scales = "free_y", ncol = 2) +
  labs(
    title    = "Asociación entre Tipo de Cambio Real y volumen exportado varía según categoría",
    subtitle = "Dispersión mensual y tendencia MCO en logaritmos naturales, 2016–2025",
    x        = "Logaritmo del Tipo de Cambio Real — ln(TCR)",
    y        = "Logaritmo del volumen exportado — ln(Litros)",
    caption  = "Fuente: Elaboración propia con datos de ODEPA (2026) y Banco Central de Chile (2026). Banda sombreada: IC 95%."
  ) +
  tema_proyecto


ggsave(
  filename = "output/figuras/fig02_dispersion_tcr_volumen.png",
  plot     = fig2,
  width    = 9,
  height   = 6,
  dpi      = 300,
  bg       = "white"
)

