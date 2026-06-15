## 06_prediction.R — validacion y prediccion
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")

sink("figs/prediction_output.txt", split = TRUE)

forms <- list(
  M0 = cnt ~ yr + season + workingday + holiday,
  M1 = cnt ~ yr + season + workingday + holiday + atemp + hum + windspeed + weathersit,
  M2 = cnt ~ yr + season + workingday + holiday + atemp + hum + windspeed + weathersit + atemp:season
)

## ---- (a) 10-fold CV: RMSE fuera de muestra (objetivo descriptivo, comparacion justa) ----
set.seed(2026)
k <- 10
folds <- sample(rep(1:k, length.out = nrow(bike)))
cv_rmse <- sapply(names(forms), function(m) {
  errs <- numeric(k)
  for (i in 1:k) {
    tr <- bike[folds != i, ]; te <- bike[folds == i, ]
    fit <- lm(forms[[m]], data = tr)
    pr  <- predict(fit, newdata = te)
    errs[i] <- sqrt(mean((te$cnt - pr)^2))
  }
  mean(errs)
})
cat("===== RMSE por validacion cruzada 10-fold =====\n")
print(round(cv_rmse, 1))

## ---- (b) RMSE en escala original tambien para el modelo log (M3) via CV ----
cv_rmse_log <- {
  errs <- numeric(k)
  for (i in 1:k) {
    tr <- bike[folds != i, ]; te <- bike[folds == i, ]
    fit <- lm(log(cnt) ~ yr + season + workingday + holiday +
                         atemp + hum + windspeed + weathersit + atemp:season, data = tr)
    s2  <- summary(fit)$sigma^2
    pr  <- exp(predict(fit, newdata = te) + s2/2)   # correccion de retransformacion
    errs[i] <- sqrt(mean((te$cnt - pr)^2))
  }
  mean(errs)
}
cat(sprintf("M3 (log, retransformado) RMSE 10-fold: %.1f\n", cv_rmse_log))

## ---- (c) Intervalos de prediccion para dias representativos (modelo M2) ----
cat("\n===== Intervalos de prediccion (95%) para escenarios tipicos (M2) =====\n")
M2 <- lm(forms$M2, data = bike)
escenarios <- tibble(
  escenario  = c("Verano laboral templado", "Invierno lluvioso", "Otono fin de semana agradable"),
  yr         = factor(c("2012","2012","2012"), levels = c("2011","2012")),
  season     = factor(c("verano","invierno","otono"),
                      levels = c("invierno","primavera","verano","otono")),
  workingday = factor(c("si","si","no"), levels = c("no","si")),
  holiday    = factor(c("no","no","no"), levels = c("no","si")),
  atemp      = c(0.62, 0.25, 0.50),
  hum        = c(0.55, 0.85, 0.60),
  windspeed  = c(0.15, 0.30, 0.18),
  weathersit = factor(c("despejado","lluvia_nieve","despejado"),
                      levels = c("despejado","niebla","lluvia_nieve"))
)
pred <- predict(M2, newdata = escenarios, interval = "prediction", level = 0.95)
out <- bind_cols(escenarios |> select(escenario), as_tibble(round(pred)))
print(as.data.frame(out))
write_csv(out, "figs/tab_pred_escenarios.csv")

## ---- (d) Nota sobre split temporal 2011->2012 (confound de expansion) ----
cat("\n===== Split temporal 2011->2012 (ilustra el confound de tendencia) =====\n")
tr <- bike[bike$yr == "2011", ]; te <- bike[bike$yr == "2012", ]
# yr no es estimable (train solo 2011): se ajusta sin yr y se predice 2012
fit_tr <- lm(cnt ~ season + workingday + holiday + atemp + hum + windspeed +
                  weathersit + atemp:season, data = tr)
pr_te  <- predict(fit_tr, newdata = te)
cat(sprintf("RMSE 2012 con modelo entrenado en 2011 (sin yr): %.1f  (sesgo medio=%.0f)\n",
            sqrt(mean((te$cnt - pr_te)^2)), mean(te$cnt - pr_te)))
cat("=> El modelo subpredice 2012 por la expansion del sistema no observable en 2011.\n")

sink()
cat("\nPrediccion lista. Ver figs/prediction_output.txt\n")
