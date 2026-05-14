## 02_eda.R — análisis exploratorio
source("R/00_setup.R")
bike <- readRDS("data/bike_clean.rds")

# ---- Estadísticos descriptivos de la respuesta ----
desc_cnt <- bike |> summarise(
  n = n(), media = mean(cnt), mediana = median(cnt),
  sd = sd(cnt), min = min(cnt), max = max(cnt)
)
print(desc_cnt)
write_csv(desc_cnt, "figs/tab_descriptivos_cnt.csv")

# ---- Matriz de correlación de continuas ----
cont <- bike |> select(cnt, temp, atemp, hum, windspeed)
corM <- cor(cont) |> round(3)
print(corM)
write.csv(corM, "figs/tab_cor_continuas.csv")

# ---- Figura compuesta: 4 paneles ----
p1 <- ggplot(bike, aes(dteday, cnt)) +
  geom_line(color = "steelblue") +
  geom_smooth(method = "loess", se = FALSE, color = "firebrick") +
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

# panel (d) — correlograma simple
library(reshape2)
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

cat("EDA listo. Archivos en figs/.\n")
