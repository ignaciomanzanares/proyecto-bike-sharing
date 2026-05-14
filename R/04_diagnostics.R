## 04_diagnostics.R — diagnóstico del modelo
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")
mods <- readRDS("data/models.rds")
M2 <- mods$M2

# ---- Colinealidad: VIF (con factores se reporta GVIF) ----
vif_tab <- car::vif(M2)
print(vif_tab)
write.csv(vif_tab, "figs/tab_vif_M2.csv")

# ---- Heterocedasticidad: gráfica + Breusch–Pagan ----
bp <- lmtest::bptest(M2)
cat("Breusch-Pagan: BP =", round(bp$statistic, 2),
    "df =", bp$parameter, "p =", signif(bp$p.value, 3), "\n")

# ---- Autocorrelación: Durbin-Watson + ACF ----
dw <- lmtest::dwtest(M2, alternative = "two.sided")
cat("Durbin-Watson: D =", round(dw$statistic, 3),
    "p =", signif(dw$p.value, 3), "\n")

pdf("figs/fig_diagnostico_M2.pdf", width = 9, height = 7)
par(mfrow = c(2, 2))
plot(M2)            # residuos vs ajustados, QQ, scale-location, leverage
dev.off()

# ---- Observaciones influyentes ----
inf <- influence.measures(M2)
cooksd <- cooks.distance(M2)
top <- order(cooksd, decreasing = TRUE)[1:10]
top_tbl <- tibble(
  fila      = top,
  dteday    = bike$dteday[top],
  cnt       = bike$cnt[top],
  cooksd    = cooksd[top]
)
print(top_tbl)
write_csv(top_tbl, "figs/tab_top_cook_M2.csv")

cat("Diagnósticos completos. Archivos en figs/.\n")
