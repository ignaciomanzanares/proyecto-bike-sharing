## 03_models.R — modelos anidados, inferencia, comparación
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")

## ---- Modelos anidados ----
M0 <- lm(cnt ~ yr + season + workingday + holiday, data = bike)
M1 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit, data = bike)
M2 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit + atemp:season, data = bike)
## M3: log-respuesta con misma estructura que M2
M3 <- lm(log(cnt) ~ yr + season + workingday + holiday +
                    atemp + hum + windspeed + weathersit + atemp:season, data = bike)

mods <- list(M0 = M0, M1 = M1, M2 = M2, M3 = M3)
saveRDS(mods, "data/models.rds")

## ---- Tabla comparativa de ajuste ----
tab <- map_dfr(mods, broom::glance, .id = "modelo") |>
  select(modelo, r.squared, adj.r.squared, sigma, AIC, BIC, df, df.residual)
cat("=== Comparación de modelos ===\n"); print(as.data.frame(tab), digits = 5)
write_csv(tab, "figs/tab_modelos_resumen.csv")

## ---- Pruebas F anidadas ----
cat("\n=== ANOVA anidado M0 -> M1 -> M2 ===\n")
print(anova(M0, M1, M2))

## ---- Coeficientes M2 con IC 95% (OLS clásico) ----
cat("\n=== Coeficientes M2 (OLS) con IC95% ===\n")
coefs_M2 <- broom::tidy(M2, conf.int = TRUE, conf.level = 0.95)
print(as.data.frame(coefs_M2), digits = 4)
write_csv(coefs_M2, "figs/tab_coefs_M2.csv")

## ---- Efecto marginal de atemp por estación (a partir de la interacción) ----
## d cnt / d atemp = beta_atemp + beta_{atemp:season_j}
b <- coef(M2)
slope_inv <- b["atemp"]                                 # invierno (ref)
slope_pri <- b["atemp"] + b["seasonprimavera:atemp"]
slope_ver <- b["atemp"] + b["seasonverano:atemp"]
slope_oto <- b["atemp"] + b["seasonotono:atemp"]
slopes <- tibble(
  estacion = c("invierno","primavera","verano","otono"),
  pendiente_atemp = c(slope_inv, slope_pri, slope_ver, slope_oto)
)
cat("\n=== Efecto marginal de atemp (normalizado) por estacion ===\n")
print(as.data.frame(slopes), digits = 5)
write_csv(slopes, "figs/tab_pendientes_atemp.csv")

cat("\nModelos ajustados.\n")
