## 04_diagnostics.R — diagnóstico completo con pruebas formales
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")
mods <- readRDS("data/models.rds")
M2 <- mods$M2; M3 <- mods$M3

sink("figs/diagnostics_output.txt", split = TRUE)

## ===================== 1. COLINEALIDAD =====================
cat("===== VIF / GVIF (modelo M2) =====\n")
print(round(car::vif(M2), 3))
## numero de condicion sobre la matriz de diseno (continuas centradas)
X <- model.matrix(M2)[, -1]
cn <- kappa(scale(X), exact = TRUE)
cat("\nNumero de condicion (kappa) de la matriz de diseno:", round(cn, 1), "\n")

## ===================== 2. NORMALIDAD DE RESIDUOS =====================
cat("\n===== Normalidad de residuos =====\n")
r2 <- rstandard(M2)
sw  <- shapiro.test(residuals(M2))
jb  <- tseries::jarque.bera.test(residuals(M2))
ad  <- nortest::ad.test(residuals(M2))
cat(sprintf("M2  Shapiro-Wilk : W=%.4f, p=%.3g\n", sw$statistic, sw$p.value))
cat(sprintf("M2  Jarque-Bera  : X2=%.2f, p=%.3g\n", jb$statistic, jb$p.value))
cat(sprintf("M2  Anderson-Dar.: A=%.3f, p=%.3g\n", ad$statistic, ad$p.value))
cat(sprintf("M2  sesgo residuos=%.3f  curtosis=%.3f\n",
            skewness(residuals(M2)), kurtosis(residuals(M2))))
# comparacion en log (M3)
sw3 <- shapiro.test(residuals(M3))
cat(sprintf("M3 (log) Shapiro-Wilk: W=%.4f, p=%.3g  | sesgo=%.3f curtosis=%.3f\n",
            sw3$statistic, sw3$p.value, skewness(residuals(M3)), kurtosis(residuals(M3))))

## ===================== 3. HETEROCEDASTICIDAD =====================
cat("\n===== Heterocedasticidad =====\n")
bp  <- lmtest::bptest(M2)                          # Breusch-Pagan
bpk <- lmtest::bptest(M2, ~ fitted(M2) + I(fitted(M2)^2))  # version tipo White
ncv <- car::ncvTest(M2)                            # score test (varianza ~ ajustados)
cat(sprintf("Breusch-Pagan      : LM=%.2f, df=%d, p=%.3g\n", bp$statistic, bp$parameter, bp$p.value))
cat(sprintf("White (BP cuadr.)  : LM=%.2f, df=%d, p=%.3g\n", bpk$statistic, bpk$parameter, bpk$p.value))
cat(sprintf("ncvTest (Cook-Weis): X2=%.2f, p=%.3g\n", ncv$ChiSquare, ncv$p))
bp3 <- lmtest::bptest(M3)
cat(sprintf("M3 (log) Breusch-Pagan: LM=%.2f, p=%.3g\n", bp3$statistic, bp3$p.value))

## ===================== 4. AUTOCORRELACION =====================
cat("\n===== Autocorrelacion serial =====\n")
dw  <- car::durbinWatsonTest(M2, max.lag = 1)
bg1 <- lmtest::bgtest(M2, order = 1)               # Breusch-Godfrey orden 1
bg7 <- lmtest::bgtest(M2, order = 7)               # orden 7 (semana)
cat(sprintf("Durbin-Watson     : D=%.3f, r=%.3f, p=%.3g\n", dw$dw, dw$r, dw$p))
cat(sprintf("Breusch-Godfrey(1): LM=%.2f, p=%.3g\n", bg1$statistic, bg1$p.value))
cat(sprintf("Breusch-Godfrey(7): LM=%.2f, p=%.3g\n", bg7$statistic, bg7$p.value))

## ===================== 5. LINEALIDAD / ESPECIFICACION =====================
cat("\n===== Linealidad / especificacion =====\n")
rs <- lmtest::resettest(M2, power = 2:3, type = "fitted")
cat(sprintf("RESET (Ramsey)    : F=%.2f, df1=%d, df2=%d, p=%.3g\n",
            rs$statistic, rs$parameter[1], rs$parameter[2], rs$p.value))

## ===================== 6. OBSERVACIONES INFLUYENTES =====================
cat("\n===== Observaciones influyentes (M2) =====\n")
n <- nrow(bike); p <- length(coef(M2))
cook <- cooks.distance(M2)
hat  <- hatvalues(M2)
dffit<- dffits(M2)
thr_cook <- 4 / n
thr_hat  <- 2 * p / n
thr_dffit<- 2 * sqrt(p / n)
cat(sprintf("Umbrales: Cook>4/n=%.4f | leverage>2p/n=%.4f | |DFFITS|>2sqrt(p/n)=%.3f\n",
            thr_cook, thr_hat, thr_dffit))
top <- order(cook, decreasing = TRUE)[1:10]
inf_tbl <- tibble(
  fila = top, dteday = bike$dteday[top], cnt = bike$cnt[top],
  weathersit = as.character(bike$weathersit[top]),
  cook = round(cook[top], 4), leverage = round(hat[top], 4),
  dffits = round(dffit[top], 3)
)
print(as.data.frame(inf_tbl))
write_csv(inf_tbl, "figs/tab_influyentes.csv")
cat(sprintf("\n#obs con Cook>4/n: %d   |   #obs con |DFFITS| alto: %d\n",
            sum(cook > thr_cook), sum(abs(dffit) > thr_dffit)))

## ===================== 7. ERRORES ROBUSTOS (HAC Newey-West) =====================
cat("\n===== Inferencia robusta: OLS vs HAC (Newey-West) sobre M2 =====\n")
ols_se <- summary(M2)$coefficients[, 2]
hac    <- sandwich::NeweyWest(M2, lag = NULL, prewhite = FALSE, adjust = TRUE)
hac_t  <- lmtest::coeftest(M2, vcov. = hac)
comp <- tibble(
  term = names(coef(M2)),
  estimate = coef(M2),
  se_ols = ols_se,
  se_hac = hac_t[, 2],
  p_ols = summary(M2)$coefficients[, 4],
  p_hac = hac_t[, 4]
)
print(as.data.frame(comp), digits = 4)
write_csv(comp, "figs/tab_ols_vs_hac.csv")

sink()

## ===================== FIGURAS DE DIAGNOSTICO =====================
pdf("figs/fig_diagnostico_M2.pdf", width = 9, height = 7)
par(mfrow = c(2, 2)); plot(M2); dev.off()

## ACF de residuos
pdf("figs/fig_acf_residuos.pdf", width = 7, height = 4)
acf(residuals(M2), main = "ACF de residuos de M2", lag.max = 30)
dev.off()

cat("\nDiagnosticos completos. Ver figs/diagnostics_output.txt\n")
