## 02_eda.R — análisis exploratorio (versión informe final)
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")

## ---- Tabla descriptiva COMPLETA de cnt: total y por año ----
desc_one <- function(x) tibble(
  n = length(x), media = mean(x), mediana = median(x),
  de = sd(x), min = min(x), max = max(x),
  sesgo = skewness(x), curtosis = kurtosis(x)
)
desc_cnt <- bind_rows(
  desc_one(bike$cnt)                      |> mutate(grupo = "Total 2011-2012"),
  desc_one(bike$cnt[bike$yr == "2011"])   |> mutate(grupo = "Año 2011"),
  desc_one(bike$cnt[bike$yr == "2012"])   |> mutate(grupo = "Año 2012")
) |> relocate(grupo)
print(as.data.frame(desc_cnt), digits = 4)
write_csv(desc_cnt, "figs/tab_descriptivos_cnt.csv")

## sesgo/curtosis también para log(cnt) (para justificar la transformación)
cat("\nlog(cnt): sesgo =", round(skewness(log(bike$cnt)),3),
    " curtosis =", round(kurtosis(log(bike$cnt)),3), "\n")

## ---- Matriz de correlación de continuas ----
cont <- bike |> select(cnt, temp, atemp, hum, windspeed)
corM <- cor(cont) |> round(3)
print(corM)
write.csv(corM, "figs/tab_cor_continuas.csv")

## ---- Figura 1: panel exploratorio (4 paneles) ----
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
  labs(title = "(c) Distribucion de cnt por clima",
       x = "weathersit", y = "cnt") +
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

## ---- Figura 2: histograma + densidad de cnt y log(cnt) (diagnostico de simetria) ----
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
hist_panel <- h1 | h2
ggsave("figs/fig_hist_cnt.pdf", hist_panel, width = 9, height = 3.6)
ggsave("figs/fig_hist_cnt.png", hist_panel, width = 9, height = 3.6, dpi = 150)

cat("\nEDA listo. Figuras y tablas en figs/.\n")
