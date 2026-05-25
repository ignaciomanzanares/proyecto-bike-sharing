# EYP2307 – Análisis de Regresión – Proyecto aplicado

**Curso:** EYP2307 Análisis de Regresión, Primer Semestre 2026, Pontificia Universidad Católica de Chile.
**Profesor:** Eloy Alvarado Narváez.
**Grupo:** Bike Sharing (4 integrantes).
**Dataset:** Capital Bikeshare 2011–2012 (Fanaee-T & Gama, 2014; UCI ML Repository, ID 275).

## Pregunta de investigación

¿En qué magnitud y dirección las condiciones meteorológicas y los efectos de calendario
explican la variación del número diario de arriendos de bicicletas del sistema Capital
Bikeshare en Washington D.C. durante 2011–2012?

## Estructura del repositorio

```
.
├── README.md             # este archivo
├── Makefile              # `make data`, `make all`, `make avance`
├── .gitignore
├── R/
│   ├── 00_setup.R        # paquetes y sessionInfo
│   ├── 01_clean.R        # carga, codificación, validaciones
│   ├── 02_eda.R          # tablas y figuras del análisis exploratorio
│   ├── 03_models.R       # modelos M0–M3, ANOVA anidado, R^2, IC
│   └── 04_diagnostics.R  # VIF, BP, Durbin–Watson, Cook, DFBETAS
├── data/
│   ├── README_data.md    # instrucciones de descarga (CSV no versionados)
│   └── Readme_UCI.txt    # codebook oficial UCI (cita CC BY 4.0)
├── informe/              # plantilla UC adaptada (XeLaTeX)
│   ├── main.tex          # documento principal
│   ├── main.pdf          # avance compilado (entregable 27-mayo)
│   ├── style.cls         # plantilla de @diegocostares
│   ├── content/
│   │   ├── portada.tex
│   │   ├── avance_contenido.tex
│   │   └── bibliografia.tex
│   └── img/
│       ├── fig_eda_panel.pdf
│       ├── logo-uc-3.pdf
│       └── logo-uc-4.pdf
├── figs/                 # figuras y tablas generadas por R
└── sessionInfo.txt
```

Plantilla LaTeX basada en
[open-source-uc/latex-templates](https://github.com/open-source-uc/latex-templates)
de Diego Costa. Requiere compilación con **XeLaTeX** (no `pdflatex`).

## Reproducción (orden completo)

Requiere R ≥ 4.3 y los paquetes listados en `R/00_setup.R`. Para compilar el PDF
del avance/informe se necesita una distribución de LaTeX (TeX Live).

```bash
# 1. Descargar el dataset (no versionado, ver licencia)
make data

# 2. Correr todo el análisis (genera figuras y tablas en figs/)
make all

# 3. Compilar el documento del avance
make avance
```

### Descarga manual del dataset

Si `make data` no funciona en tu red, descarga manualmente desde
<https://archive.ics.uci.edu/dataset/275/bike+sharing+dataset>, descomprime el ZIP y
coloca `day.csv` en `data/day.csv`.

## Licencia y citas

El dataset se distribuye bajo CC BY 4.0. Cualquier uso debe citar:

> Fanaee-T, H., & Gama, J. (2014). Event labeling combining ensemble detectors and
> background knowledge. *Progress in Artificial Intelligence*, 2, 113–127.

## Herramientas externas declaradas

Por requerimiento del enunciado, se declara que el grupo utilizó asistencia de un
modelo de lenguaje (Claude, Anthropic) en la fase inicial de estructuración del avance
y revisión de prosa. Todas las decisiones de modelamiento, código ejecutado, análisis
de resultados y redacción final son responsabilidad del grupo.
