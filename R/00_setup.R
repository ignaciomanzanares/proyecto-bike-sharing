## 00_setup.R — paquetes, opciones y funciones auxiliares
## Proyecto Bike Sharing — EYP2307 2026-1

pkgs <- c(
  "tidyverse",   # manipulación y gráficos
  "car",         # vif, ncvTest, durbinWatsonTest, crPlots, boxCox
  "lmtest",      # bptest, bgtest, coeftest, resettest, dwtest
  "sandwich",    # NeweyWest, vcovHAC, vcovHC
  "broom",       # tidy/glance/augment
  "nortest",     # ad.test (Anderson-Darling)
  "tseries",     # jarque.bera.test
  "patchwork",   # composición de gráficos
  "reshape2",    # melt para correlograma
  "scales"       # ejes con formato
)
suppressPackageStartupMessages(invisible(lapply(pkgs, library, character.only = TRUE)))

theme_set(theme_minimal(base_size = 11))
options(scipen = 10)
dir.create("figs", showWarnings = FALSE)

## skewness y curtosis (definición muestral; sin depender de 'moments')
skewness <- function(x) {
  x <- x[!is.na(x)]; n <- length(x); m <- mean(x)
  (sum((x - m)^3) / n) / (sum((x - m)^2) / n)^(3/2)
}
kurtosis <- function(x) {  # curtosis (no exceso): normal = 3
  x <- x[!is.na(x)]; n <- length(x); m <- mean(x)
  (sum((x - m)^4) / n) / (sum((x - m)^2) / n)^2
}

if (interactive() || identical(Sys.getenv("WRITE_SESSION"), "1")) {
  writeLines(capture.output(sessionInfo()), "sessionInfo.txt")
}
