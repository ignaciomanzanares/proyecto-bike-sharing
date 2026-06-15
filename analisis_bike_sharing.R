###############################################################################
##  PROYECTO APLICADO — EYP2307 Análisis de Regresión (PUC, 2026-1)
##  Determinantes de la demanda diaria de bicicletas
##  Capital Bikeshare, Washington D.C. (2011-2012)
##
##  Grupo: Ignacio Manzanares, Vicente Aravena, Richard Aguilera, Jean Rodríguez
##
##  Script único y autosuficiente: reproduce limpieza, EDA, modelos,
##  diagnóstico, sensibilidad, validación y todas las tablas/figuras.
##
##  USO:
##    1) Colocar day.csv en el mismo directorio que este script (o ajustar RUTA).
##    2) Rscript analisis_bike_sharing.R     (o abrir y correr en RStudio)
##  Las figuras/tablas se escriben en la carpeta ./figs
###############################################################################

## ===========================================================================
## 0. CONFIGURACIÓN, PAQUETES Y FUNCIONES AUXILIARES
## ===========================================================================
pkgs <- c("tidyverse",  # manipulación y gráficos
          "car",        # vif, ncvTest, durbinWatsonTest, boxCox
          "lmtest",     # bptest, bgtest, coeftest, resettest, dwtest
          "sandwich",   # NeweyWest (errores HAC)
          "broom",      # tidy / glance
          "nortest",    # ad.test (Anderson-Darling)
          "tseries",    # jarque.bera.test
          "patchwork",  # composición de gráficos
          "reshape2",   # melt para el correlograma
          "MASS")       # boxcox
to_install <- setdiff(pkgs, rownames(installed.packages()))
if (length(to_install)) install.packages(to_install, repos = "https://cloud.r-project.org")
## MASS::select enmascara dplyr::select; cargamos tidyverse al final para evitarlo
invisible(lapply(setdiff(pkgs, "tidyverse"), library, character.only = TRUE))
suppressPackageStartupMessages(library(tidyverse))

theme_set(theme_minimal(base_size = 11))
options(scipen = 10)
dir.create("figs", showWarnings = FALSE)

RUTA_CSV <- "data/day.csv"   # ruta del CSV dentro del repo (ver data/README_data.md)

## sesgo y curtosis muestrales (sin depender del paquete 'moments')
skewness <- function(x) {
  x <- x[!is.na(x)]; n <- length(x); m <- mean(x)
  (sum((x - m)^3) / n) / (sum((x - m)^2) / n)^(3/2)
}
kurtosis <- function(x) {  # curtosis NO exceso: la normal vale 3
  x <- x[!is.na(x)]; n <- length(x); m <- mean(x)
  (sum((x - m)^4) / n) / (sum((x - m)^2) / n)^2
}

## ===========================================================================
## 1. CARGA, CODIFICACIÓN Y VALIDACIÓN
## ===========================================================================
stopifnot(file.exists(RUTA_CSV))
raw <- readr::read_csv(RUTA_CSV, show_col_types = FALSE)

## Validaciones de integridad
stopifnot(nrow(raw) == 731)                              # panel diario 2011-2012
stopifnot(all(!is.na(raw$cnt)))                          # sin faltantes en la respuesta
stopifnot(sum(duplicated(raw$instant)) == 0)             # índice único
stopifnot(all(raw$cnt == raw$casual + raw$registered))   # consistencia interna

## NOTA: el Readme del UCI etiqueta season=1 como "primavera", pero al cruzar mes
## y temperatura media (12.2 C en los meses 1-3) se comprueba que es INVIERNO.
## Reetiquetamos según la evidencia, en línea con el enunciado del curso.
bike <- raw |>
  mutate(
    dteday     = as.Date(dteday),
    season     = factor(season,     levels = 1:4,
                        labels = c("invierno", "primavera", "verano", "otono")),
    weathersit = factor(weathersit, levels = 1:3,
                        labels = c("despejado", "niebla", "lluvia_nieve")),
    yr         = factor(yr, levels = 0:1, labels = c("2011", "2012")),
    mnth       = factor(mnth, levels = 1:12),
    weekday    = factor(weekday, levels = 0:6,
                        labels = c("dom","lun","mar","mie","jue","vie","sab")),
    holiday    = factor(holiday, levels = 0:1, labels = c("no", "si")),
    workingday = factor(workingday, levels = 0:1, labels = c("no", "si"))
  ) |>
  ## versiones en escala física (más interpretables)
  mutate(
    temp_C   = temp  * 41,
    atemp_C  = atemp * 50,
    hum_pct  = hum   * 100,
    wind_kmh = windspeed * 67
  )
cat("1. Datos cargados y validados (n =", nrow(bike), ").\n")

## ===========================================================================
## 2. ANÁLISIS EXPLORATORIO
## ===========================================================================
cat("\n========== 2. ANÁLISIS EXPLORATORIO ==========\n")

## --- 2.1 Tabla descriptiva COMPLETA de cnt (total y por año) ---
desc_one <- function(x) tibble(
  n = length(x), media = mean(x), mediana = median(x),
  de = sd(x), min = min(x), max = max(x),
  sesgo = skewness(x), curtosis = kurtosis(x)
)
desc_cnt <- bind_rows(
  desc_one(bike$cnt)                    |> mutate(grupo = "Total 2011-2012"),
  desc_one(bike$cnt[bike$yr == "2011"]) |> mutate(grupo = "Anio 2011"),
  desc_one(bike$cnt[bike$yr == "2012"]) |> mutate(grupo = "Anio 2012")
) |> relocate(grupo)
print(as.data.frame(desc_cnt), digits = 4)
write_csv(desc_cnt, "figs/tab_descriptivos_cnt.csv")

## La transformación log se evalúa formalmente: empeora la simetría
cat("\nlog(cnt): sesgo =", round(skewness(log(bike$cnt)), 3),
    " curtosis =", round(kurtosis(log(bike$cnt)), 3),
    "  (vs cnt sesgo", round(skewness(bike$cnt), 3), ")\n")

## --- 2.2 Matriz de correlación de continuas ---
cont <- bike |> dplyr::select(cnt, temp, atemp, hum, windspeed)
corM <- cor(cont) |> round(3)
cat("\nCorrelaciones (continuas):\n"); print(corM)
write.csv(corM, "figs/tab_cor_continuas.csv")

## --- 2.3 Figura 1: panel exploratorio (4 paneles) ---
p1 <- ggplot(bike, aes(dteday, cnt)) +
  geom_line(color = "steelblue") +
  geom_smooth(method = "loess", se = FALSE, color = "firebrick", linewidth = .8) +
  labs(title = "(a) Serie diaria de arriendos", x = NULL, y = "cnt")
p2 <- ggplot(bike, aes(atemp_C, cnt, color = season)) +
  geom_point(alpha = 0.55) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "(b) cnt vs sensacion termica por estacion",
       x = "atemp (C)", y = "cnt", color = "Estacion")
p3 <- ggplot(bike, aes(weathersit, cnt, fill = weathersit)) +
  geom_boxplot(alpha = 0.8) +
  labs(title = "(c) Distribucion de cnt por clima", x = "weathersit", y = "cnt") +
  theme(legend.position = "none")
melt_cor <- reshape2::melt(corM)
p4 <- ggplot(melt_cor, aes(Var1, Var2, fill = value)) +
  geom_tile() + geom_text(aes(label = sprintf("%.2f", value)), size = 3) +
  scale_fill_gradient2(low = "steelblue", mid = "white", high = "firebrick",
                       midpoint = 0, limits = c(-1, 1)) +
  labs(title = "(d) Correlaciones continuas", x = NULL, y = NULL, fill = "r") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
panel <- (p1 | p2) / (p3 | p4)
ggsave("figs/fig_eda_panel.pdf", panel, width = 10, height = 7)
ggsave("figs/fig_eda_panel.png", panel, width = 10, height = 7, dpi = 150)

## --- 2.4 Figura 2: histograma de cnt vs log(cnt) ---
h1 <- ggplot(bike, aes(cnt)) +
  geom_histogram(aes(y = after_stat(density)), bins = 30,
                 fill = "steelblue", alpha = .6, color = "white") +
  geom_density(color = "firebrick", linewidth = .8) +
  labs(title = "(a) cnt", x = "cnt", y = "densidad")
h2 <- ggplot(bike, aes(log(cnt))) +
  geom_histogram(aes(y = after_stat(density)), bins = 30,
                 fill = "seagreen", alpha = .6, color = "white") +
  geom_density(color = "firebrick", linewidth = .8) +
  labs(title = "(b) log(cnt)", x = "log(cnt)", y = "densidad")
ggsave("figs/fig_hist_cnt.pdf", h1 | h2, width = 9, height = 3.6)
ggsave("figs/fig_hist_cnt.png", h1 | h2, width = 9, height = 3.6, dpi = 150)
cat("EDA listo: figs/fig_eda_panel.*, figs/fig_hist_cnt.*\n")

## ===========================================================================
## 3. MODELOS ANIDADOS E INFERENCIA
## ===========================================================================
cat("\n========== 3. MODELOS ANIDADOS ==========\n")

M0 <- lm(cnt ~ yr + season + workingday + holiday, data = bike)
M1 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit, data = bike)
M2 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit + atemp:season, data = bike)
M3 <- lm(log(cnt) ~ yr + season + workingday + holiday +
                    atemp + hum + windspeed + weathersit + atemp:season, data = bike)
mods <- list(M0 = M0, M1 = M1, M2 = M2, M3 = M3)

## --- 3.1 Comparación de ajuste ---
tab <- map_dfr(mods, broom::glance, .id = "modelo") |>
  dplyr::select(modelo, r.squared, adj.r.squared, sigma, AIC, BIC, df, df.residual)
cat("Comparacion de modelos:\n"); print(as.data.frame(tab), digits = 5)
write_csv(tab, "figs/tab_modelos_resumen.csv")

## --- 3.2 Pruebas F anidadas ---
cat("\nANOVA anidado M0 -> M1 -> M2:\n"); print(anova(M0, M1, M2))

## --- 3.3 Coeficientes de M2 con IC 95% ---
coefs_M2 <- broom::tidy(M2, conf.int = TRUE, conf.level = 0.95)
cat("\nCoeficientes M2 (OLS) con IC95%:\n"); print(as.data.frame(coefs_M2), digits = 4)
write_csv(coefs_M2, "figs/tab_coefs_M2.csv")

## --- 3.4 Efecto marginal de atemp por estación (de la interacción) ---
## d(cnt)/d(atemp) = beta_atemp + beta_{season_j : atemp}
b <- coef(M2)
slopes <- tibble(
  estacion = c("invierno", "primavera", "verano", "otono"),
  pendiente_atemp = c(b["atemp"],
                      b["atemp"] + b["seasonprimavera:atemp"],
                      b["atemp"] + b["seasonverano:atemp"],
                      b["atemp"] + b["seasonotono:atemp"])
)
cat("\nEfecto marginal de atemp por estacion:\n"); print(as.data.frame(slopes), digits = 5)
write_csv(slopes, "figs/tab_pendientes_atemp.csv")

## ===========================================================================
## 4. DIAGNÓSTICO COMPLETO CON PRUEBAS FORMALES
## ===========================================================================
cat("\n========== 4. DIAGNÓSTICO ==========\n")
sink("figs/diagnostics_output.txt", split = TRUE)

## --- 4.1 Colinealidad ---
cat("----- VIF / GVIF (M2) -----\n"); print(round(car::vif(M2), 3))
X  <- model.matrix(M2)[, -1]
cat("\nNumero de condicion (kappa):", round(kappa(scale(X), exact = TRUE), 1), "\n")

## --- 4.2 Normalidad de residuos (3 pruebas formales) ---
cat("\n----- Normalidad de residuos -----\n")
sw <- shapiro.test(residuals(M2))
jb <- tseries::jarque.bera.test(residuals(M2))
ad <- nortest::ad.test(residuals(M2))
cat(sprintf("Shapiro-Wilk : W=%.4f, p=%.3g\n", sw$statistic, sw$p.value))
cat(sprintf("Jarque-Bera  : X2=%.2f, p=%.3g\n", jb$statistic, jb$p.value))
cat(sprintf("Anderson-Dar.: A=%.3f, p=%.3g\n", ad$statistic, ad$p.value))
cat(sprintf("Residuos: sesgo=%.3f curtosis=%.3f\n",
            skewness(residuals(M2)), kurtosis(residuals(M2))))
sw3 <- shapiro.test(residuals(M3))
cat(sprintf("M3 (log) Shapiro: W=%.4f (la transformacion log EMPEORA la normalidad)\n",
            sw3$statistic))

## --- 4.3 Heterocedasticidad ---
cat("\n----- Heterocedasticidad -----\n")
bp  <- lmtest::bptest(M2)
bpk <- lmtest::bptest(M2, ~ fitted(M2) + I(fitted(M2)^2))
ncv <- car::ncvTest(M2)
cat(sprintf("Breusch-Pagan    : LM=%.2f, df=%d, p=%.3g\n", bp$statistic, bp$parameter, bp$p.value))
cat(sprintf("White (BP cuadr.): LM=%.2f, df=%d, p=%.3g\n", bpk$statistic, bpk$parameter, bpk$p.value))
cat(sprintf("ncvTest          : X2=%.2f, p=%.3g\n", ncv$ChiSquare, ncv$p))

## --- 4.4 Autocorrelación ---
cat("\n----- Autocorrelacion serial -----\n")
dw  <- car::durbinWatsonTest(M2, max.lag = 1)
bg1 <- lmtest::bgtest(M2, order = 1)
bg7 <- lmtest::bgtest(M2, order = 7)
cat(sprintf("Durbin-Watson     : D=%.3f, r=%.3f, p=%.3g\n", dw$dw, dw$r, dw$p))
cat(sprintf("Breusch-Godfrey(1): LM=%.2f, p=%.3g\n", bg1$statistic, bg1$p.value))
cat(sprintf("Breusch-Godfrey(7): LM=%.2f, p=%.3g\n", bg7$statistic, bg7$p.value))

## --- 4.5 Especificación / linealidad ---
cat("\n----- Especificacion (RESET) -----\n")
rs <- lmtest::resettest(M2, power = 2:3, type = "fitted")
cat(sprintf("RESET: F=%.2f, df=(%d,%d), p=%.3g\n",
            rs$statistic, rs$parameter[1], rs$parameter[2], rs$p.value))

## --- 4.6 Observaciones influyentes ---
cat("\n----- Observaciones influyentes -----\n")
n <- nrow(bike); p <- length(coef(M2))
cook <- cooks.distance(M2); hat <- hatvalues(M2); dffit <- dffits(M2)
cat(sprintf("Umbrales: Cook>4/n=%.4f | leverage>2p/n=%.4f | |DFFITS|>2*sqrt(p/n)=%.3f\n",
            4/n, 2*p/n, 2*sqrt(p/n)))
top <- order(cook, decreasing = TRUE)[1:10]
inf_tbl <- tibble(fila = top, dteday = bike$dteday[top], cnt = bike$cnt[top],
                  weathersit = as.character(bike$weathersit[top]),
                  cook = round(cook[top], 4), leverage = round(hat[top], 4),
                  dffits = round(dffit[top], 3))
print(as.data.frame(inf_tbl))
write_csv(inf_tbl, "figs/tab_influyentes.csv")
cat(sprintf("\n#obs Cook>4/n: %d | #obs |DFFITS| alto: %d\n",
            sum(cook > 4/n), sum(abs(dffit) > 2*sqrt(p/n))))

## --- 4.7 Inferencia robusta: OLS vs HAC (Newey-West) ---
cat("\n----- OLS vs HAC (Newey-West) -----\n")
hac   <- sandwich::NeweyWest(M2, lag = NULL, prewhite = FALSE, adjust = TRUE)
hac_t <- lmtest::coeftest(M2, vcov. = hac)
comp_hac <- tibble(term = names(coef(M2)), estimate = coef(M2),
                   se_ols = summary(M2)$coefficients[, 2], se_hac = hac_t[, 2],
                   p_ols = summary(M2)$coefficients[, 4], p_hac = hac_t[, 4])
print(as.data.frame(comp_hac), digits = 4)
write_csv(comp_hac, "figs/tab_ols_vs_hac.csv")
sink()

## --- 4.8 Figuras de diagnóstico ---
pdf("figs/fig_diagnostico_M2.pdf", width = 9, height = 7)
par(mfrow = c(2, 2)); plot(M2); dev.off()
pdf("figs/fig_acf_residuos.pdf", width = 7, height = 4)
acf(residuals(M2), main = "ACF de residuos de M2", lag.max = 30); dev.off()
cat("Diagnostico completo: figs/diagnostics_output.txt y figuras.\n")

## ===========================================================================
## 5. ANÁLISIS DE SENSIBILIDAD
## ===========================================================================
cat("\n========== 5. SENSIBILIDAD ==========\n")
sink("figs/sensitivity_output.txt", split = TRUE)

## (a) Box-Cox: qué transformación sugiere la respuesta
bc <- MASS::boxcox(M2, lambda = seq(-0.5, 1.5, 0.05), plotit = FALSE)
cat(sprintf("(a) Box-Cox lambda optimo: %.2f  (1=>sin transformar; 0=>log)\n",
            bc$x[which.max(bc$y)]))

## (b) Refit sin observaciones influyentes (Cook > 4/n)
keep <- cooks.distance(M2) <= 4 / nrow(bike)
M2_noinf <- update(M2, data = bike[keep, ])
comp_b <- tibble(term = names(coef(M2)), beta_full = coef(M2),
                 beta_noinf = coef(M2_noinf),
                 cambio_pct = 100 * (coef(M2_noinf) - coef(M2)) / coef(M2))
cat("\n(b) Coeficientes con/sin influyentes:\n"); print(as.data.frame(comp_b), digits = 4)
cat(sprintf("R2adj todas: %.3f | sin %d influyentes: %.3f\n",
            summary(M2)$adj.r.squared, sum(!keep), summary(M2_noinf)$adj.r.squared))

## (c) temp en lugar de atemp (colinealidad 0.99)
M2_temp <- lm(cnt ~ yr + season + workingday + holiday +
                   temp + hum + windspeed + weathersit + temp:season, data = bike)
cat(sprintf("\n(c) R2adj atemp: %.4f | temp: %.4f (eleccion indiferente)\n",
            summary(M2)$adj.r.squared, summary(M2_temp)$adj.r.squared))

## (d) Interacción vs término cuadrático
M_quad <- lm(cnt ~ yr + season + workingday + holiday +
                  atemp + I(atemp^2) + hum + windspeed + weathersit, data = bike)
cat(sprintf("(d) R2adj interaccion: %.4f | cuadratico: %.4f | AIC: %.1f vs %.1f\n",
            summary(M2)$adj.r.squared, summary(M_quad)$adj.r.squared,
            AIC(M2), AIC(M_quad)))
sink()
cat("Sensibilidad: figs/sensitivity_output.txt\n")

## ===========================================================================
## 6. VALIDACIÓN Y PREDICCIÓN
## ===========================================================================
cat("\n========== 6. VALIDACIÓN Y PREDICCIÓN ==========\n")
sink("figs/prediction_output.txt", split = TRUE)

forms <- list(
  M0 = cnt ~ yr + season + workingday + holiday,
  M1 = cnt ~ yr + season + workingday + holiday + atemp + hum + windspeed + weathersit,
  M2 = cnt ~ yr + season + workingday + holiday + atemp + hum + windspeed + weathersit + atemp:season
)

## (a) Validación cruzada 10-fold: RMSE fuera de muestra
set.seed(2026)
k <- 10
folds <- sample(rep(1:k, length.out = nrow(bike)))
cv_rmse <- sapply(names(forms), function(m) {
  errs <- numeric(k)
  for (i in 1:k) {
    tr <- bike[folds != i, ]; te <- bike[folds == i, ]
    pr <- predict(lm(forms[[m]], data = tr), newdata = te)
    errs[i] <- sqrt(mean((te$cnt - pr)^2))
  }
  mean(errs)
})
cat("(a) RMSE validacion cruzada 10-fold:\n"); print(round(cv_rmse, 1))

## (b) RMSE del modelo log (retransformado a escala original)
errs <- numeric(k)
for (i in 1:k) {
  tr <- bike[folds != i, ]; te <- bike[folds == i, ]
  fit <- lm(log(cnt) ~ yr + season + workingday + holiday +
                       atemp + hum + windspeed + weathersit + atemp:season, data = tr)
  pr  <- exp(predict(fit, newdata = te) + summary(fit)$sigma^2 / 2)  # correccion
  errs[i] <- sqrt(mean((te$cnt - pr)^2))
}
cat(sprintf("M3 (log retransformado) RMSE 10-fold: %.1f\n", mean(errs)))

## (c) Intervalos de predicción para escenarios representativos
escenarios <- tibble(
  escenario  = c("Verano laboral templado", "Invierno lluvioso", "Otono finde agradable"),
  yr         = factor("2012", levels = c("2011","2012")),
  season     = factor(c("verano","invierno","otono"),
                      levels = c("invierno","primavera","verano","otono")),
  workingday = factor(c("si","si","no"), levels = c("no","si")),
  holiday    = factor("no", levels = c("no","si")),
  atemp      = c(0.62, 0.25, 0.50),
  hum        = c(0.55, 0.85, 0.60),
  windspeed  = c(0.15, 0.30, 0.18),
  weathersit = factor(c("despejado","lluvia_nieve","despejado"),
                      levels = c("despejado","niebla","lluvia_nieve"))
)
pred <- predict(M2, newdata = escenarios, interval = "prediction", level = 0.95)
out  <- bind_cols(escenarios |> dplyr::select(escenario), as_tibble(round(pred)))
cat("\n(c) Intervalos de prediccion 95% (M2):\n"); print(as.data.frame(out))
write_csv(out, "figs/tab_pred_escenarios.csv")

## (d) Split temporal 2011->2012 (ilustra el confound de expansion del sistema)
tr <- bike[bike$yr == "2011", ]; te <- bike[bike$yr == "2012", ]
fit_tr <- lm(cnt ~ season + workingday + holiday + atemp + hum + windspeed +
                  weathersit + atemp:season, data = tr)  # yr no estimable con 2011
pr_te <- predict(fit_tr, newdata = te)
cat(sprintf("\n(d) Split 2011->2012: RMSE=%.1f, sesgo medio=%.0f (subprediccion por la expansion)\n",
            sqrt(mean((te$cnt - pr_te)^2)), mean(te$cnt - pr_te)))
sink()
cat("Prediccion: figs/prediction_output.txt\n")

## ===========================================================================
## FIN
## ===========================================================================
cat("\n=== Analisis completo. Todas las tablas y figuras en ./figs ===\n")
