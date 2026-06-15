## 05_sensitivity.R — analisis de sensibilidad
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")
mods <- readRDS("data/models.rds"); M2 <- mods$M2

sink("figs/sensitivity_output.txt", split = TRUE)

## ---- (a) Box-Cox: que transformacion sugiere la respuesta ----
cat("===== Box-Cox sobre M2 =====\n")
bc <- MASS::boxcox(M2, lambda = seq(-0.5, 1.5, 0.05), plotit = FALSE)
lambda_hat <- bc$x[which.max(bc$y)]
cat(sprintf("lambda optimo aproximado: %.2f (1 => sin transformar; 0 => log)\n", lambda_hat))

## ---- (b) Refit sin las observaciones influyentes (Cook > 4/n) ----
cat("\n===== Refit excluyendo influyentes (Cook>4/n) =====\n")
cook <- cooks.distance(M2); thr <- 4 / nrow(bike)
keep <- cook <= thr
M2_noinf <- update(M2, data = bike[keep, ])
comp_b <- tibble(
  term = names(coef(M2)),
  beta_full   = coef(M2),
  beta_noinf  = coef(M2_noinf),
  cambio_pct  = 100 * (coef(M2_noinf) - coef(M2)) / coef(M2)
)
print(as.data.frame(comp_b), digits = 4)
cat(sprintf("\nR2adj con todas: %.3f | sin influyentes (%d obs menos): %.3f\n",
            summary(M2)$adj.r.squared, sum(!keep), summary(M2_noinf)$adj.r.squared))

## ---- (c) temp en lugar de atemp (colinealidad temp~atemp=0.99) ----
cat("\n===== Reemplazar atemp por temp =====\n")
M2_temp <- lm(cnt ~ yr + season + workingday + holiday +
                   temp + hum + windspeed + weathersit + temp:season, data = bike)
cat(sprintf("R2adj con atemp: %.4f | con temp: %.4f  (diferencia minima => eleccion no altera ajuste)\n",
            summary(M2)$adj.r.squared, summary(M2_temp)$adj.r.squared))

## ---- (d) alternativa cuadratica a la interaccion ----
cat("\n===== Alternativa: termino cuadratico en atemp (en vez de interaccion) =====\n")
M_quad <- lm(cnt ~ yr + season + workingday + holiday +
                  atemp + I(atemp^2) + hum + windspeed + weathersit, data = bike)
cat(sprintf("R2adj  interaccion (M2): %.4f | cuadratico: %.4f | AIC M2: %.1f | AIC cuad: %.1f\n",
            summary(M2)$adj.r.squared, summary(M_quad)$adj.r.squared, AIC(M2), AIC(M_quad)))

sink()
cat("\nSensibilidad lista. Ver figs/sensitivity_output.txt\n")
