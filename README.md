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
├── analisis_bike_sharing.R   # pipeline completa en un único script (alternativa a R/00–06)
├── R/
│   ├── 00_setup.R        # paquetes y funciones auxiliares (skewness, kurtosis)
│   ├── 01_clean.R        # carga, codificación, validaciones
│   ├── 02_eda.R          # tablas, histogramas, panel exploratorio
│   ├── 03_models.R       # modelos M0–M3, ANOVA anidado, R^2, IC, efectos marginales
│   ├── 04_diagnostics.R  # normalidad, heterocedasticidad, autocorrelación, influencia, HAC
│   ├── 05_sensitivity.R  # Box-Cox, exclusión de influyentes, temp vs atemp, cuadrático
│   └── 06_prediction.R   # validación cruzada 10-fold, intervalos de predicción
├── data/
│   ├── README_data.md    # instrucciones de descarga (CSV no versionados)
│   └── Readme_UCI.txt    # codebook oficial UCI (cita CC BY 4.0)
├── informe/              # plantilla UC adaptada (XeLaTeX)
│   ├── main.tex          # documento principal (informe final)
│   ├── main.pdf          # informe final compilado (entregable 15-junio)
│   ├── style.cls         # plantilla de @diegocostares (minted desactivado, ulem normalem)
│   ├── content/
│   │   ├── portada.tex
│   │   ├── 01_intro_datos.tex
│   │   ├── 02_eda.tex
│   │   ├── 03_modelos.tex
│   │   ├── 04_diagnostico.tex
│   │   ├── 05_sensibilidad_pred.tex
│   │   ├── 06_conclusion.tex
│   │   └── bibliografia.tex
│   └── img/              # figuras (PDF) y logos UC
├── figs/                 # figuras y salidas .txt/.csv generadas por R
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

### Alternativa: pipeline en un solo comando

`analisis_bike_sharing.R` reproduce toda la pipeline (limpieza, EDA, modelos,
diagnóstico, sensibilidad y validación) en un único script autosuficiente, equivalente
a `R/00`–`R/06`. Tras descargar el dataset (`make data` o `data/day.csv` manual):

```bash
Rscript analisis_bike_sharing.R   # escribe figuras y tablas en figs/
```

Los scripts modulares `R/00`–`R/06` y el `Makefile` siguen siendo el flujo de referencia;
el script único es solo una alternativa de un comando.

### Descarga manual del dataset

Si `make data` no funciona en tu red, descarga manualmente desde
<https://archive.ics.uci.edu/dataset/275/bike+sharing+dataset>, descomprime el ZIP y
coloca `day.csv` en `data/day.csv`.

## Licencia y citas

El dataset se distribuye bajo CC BY 4.0. Cualquier uso debe citar:

> Fanaee-T, H., & Gama, J. (2014). Event labeling combining ensemble detectors and
> background knowledge. *Progress in Artificial Intelligence*, 2, 113–127.

## Herramientas externas declaradas

Conforme a las normas del curso, se declara de manera completa el uso de un modelo de
lenguaje (Claude, Anthropic) como herramienta de apoyo en este proyecto. La asistencia
abarcó:

- **Código en R:** generación y depuración de los scripts de limpieza, análisis
  exploratorio, ajuste de los modelos, pruebas de diagnóstico, análisis de sensibilidad
  y validación.
- **Documento LaTeX:** estructuración del informe sobre la plantilla institucional,
  redacción y formato de tablas y figuras.
- **Organización de la narrativa estadística** del avance y del informe final.

Todas las decisiones de modelamiento, la interpretación de los resultados, la
verificación de los supuestos sobre los datos reales y la redacción final fueron
revisadas, comprendidas y validadas por el grupo, que asume la responsabilidad por el
contenido. Este repositorio documenta el código efectivamente ejecutado y permite
reproducir íntegramente las tablas y figuras reportadas.
