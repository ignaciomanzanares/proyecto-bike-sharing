## 01_clean.R — carga, codificación y validación de day.csv
## Salida: data/bike_clean.rds (data.frame listo para modelar)

source("R/00_setup.R")

stopifnot(file.exists("data/day.csv"))

raw <- read_csv("data/day.csv", show_col_types = FALSE)

# Validaciones básicas
stopifnot(nrow(raw) == 731)               # panel diario 2011-2012
stopifnot(all(!is.na(raw$cnt)))           # sin faltantes en la respuesta
stopifnot(sum(duplicated(raw$instant)) == 0)
stopifnot(all(raw$cnt == raw$casual + raw$registered))  # consistencia

bike <- raw |>
  mutate(
    dteday     = as.Date(dteday),
    season     = factor(season,     levels = 1:4,
                        labels = c("invierno", "primavera", "verano", "otono")),
    weathersit = factor(weathersit, levels = 1:3,
                        labels = c("despejado", "niebla", "lluvia_nieve")),
    yr         = factor(yr, levels = 0:1, labels = c("2011", "2012")),
    mnth       = factor(mnth, levels = 1:12, ordered = FALSE),
    weekday    = factor(weekday, levels = 0:6,
                        labels = c("dom","lun","mar","mie","jue","vie","sab")),
    holiday    = factor(holiday, levels = 0:1, labels = c("no", "si")),
    workingday = factor(workingday, levels = 0:1, labels = c("no", "si"))
  ) |>
  # variables continuas en escala original (más interpretables)
  mutate(
    temp_C    = temp  * 41,
    atemp_C   = atemp * 50,
    hum_pct   = hum   * 100,
    wind_kmh  = windspeed * 67
  )

saveRDS(bike, "data/bike_clean.rds")
cat("Datos limpios guardados en data/bike_clean.rds (n =", nrow(bike), ").\n")
