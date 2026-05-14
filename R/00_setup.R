## 00_setup.R — paquetes, opciones y sessionInfo
## Proyecto Bike Sharing — EYP2307 2026-1

pkgs <- c(
  "tidyverse",   # manipulación y gráficos
  "lubridate",   # fechas
  "car",         # VIF, prueba Levene, Box-Tidwell
  "lmtest",      # bptest, dwtest, resettest
  "sandwich",    # vcovHC, vcovHAC
  "broom",       # tidy/glance/augment
  "patchwork",   # composición de gráficos
  "reshape2",    # melt para correlograma
  "scales"       # ejes con formato
)

to_install <- setdiff(pkgs, rownames(installed.packages()))
if (length(to_install)) install.packages(to_install, repos = "https://cloud.r-project.org")

suppressPackageStartupMessages(invisible(lapply(pkgs, library, character.only = TRUE)))

theme_set(theme_minimal(base_size = 11))
options(scipen = 10)

dir.create("figs", showWarnings = FALSE)

# Registro de versiones (solo si se llama explícitamente)
if (interactive() || identical(Sys.getenv("WRITE_SESSION"), "1")) {
  writeLines(capture.output(sessionInfo()), "sessionInfo.txt")
}
