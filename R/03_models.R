## 03_models.R — modelos anidados M0–M3
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")

# M0: sólo calendario
M0 <- lm(cnt ~ yr + season + workingday + holiday, data = bike)

# M1: + clima
M1 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit, data = bike)

# M2: + interacción atemp:season
M2 <- lm(cnt ~ yr + season + workingday + holiday +
              atemp + hum + windspeed + weathersit + atemp:season,
         data = bike)

# M3: log(cnt) con misma especificación que M2
M3 <- lm(log(cnt) ~ yr + season + workingday + holiday +
                    atemp + hum + windspeed + weathersit + atemp:season,
         data = bike)

mods <- list(M0 = M0, M1 = M1, M2 = M2, M3 = M3)

# ---- Resumen comparativo ----
tab <- map_dfr(mods, broom::glance, .id = "modelo") |>
  select(modelo, r.squared, adj.r.squared, sigma, AIC, BIC, df, df.residual)
print(tab)
write_csv(tab, "figs/tab_modelos_resumen.csv")

# ---- ANOVA anidado ----
print(anova(M0, M1, M2))

# ---- Coeficientes principales de M2 con IC al 95 % ----
coefs_M2 <- broom::tidy(M2, conf.int = TRUE, conf.level = 0.95)
print(coefs_M2)
write_csv(coefs_M2, "figs/tab_coefs_M2.csv")

saveRDS(mods, "data/models.rds")
cat("Modelos ajustados y guardados.\n")
