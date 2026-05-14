## Makefile — proyecto Bike Sharing EYP2307

R       ?= Rscript
LATEX   ?= pdflatex
DATA    := data/day.csv
CLEAN   := data/bike_clean.rds
MODELS  := data/models.rds

.PHONY: all data clean-data avance informe session help

help:
	@echo "Targets disponibles:"
	@echo "  data       Descarga day.csv desde UCI"
	@echo "  all        Corre toda la pipeline de análisis"
	@echo "  avance     Compila informe/avance.pdf"
	@echo "  informe    Compila informe/informe_final.pdf"
	@echo "  session    Regenera sessionInfo.txt"
	@echo "  clean-data Borra data/*.rds y figuras"

$(DATA):
	@mkdir -p data
	curl -L -o /tmp/bike.zip \
	  https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip
	unzip -o -j /tmp/bike.zip day.csv -d data/
	rm /tmp/bike.zip

data: $(DATA)

$(CLEAN): $(DATA) R/01_clean.R
	$(R) R/01_clean.R

$(MODELS): $(CLEAN) R/03_models.R
	$(R) R/03_models.R

eda: $(CLEAN)
	$(R) R/02_eda.R

diagnostics: $(MODELS)
	$(R) R/04_diagnostics.R

all: $(CLEAN) eda $(MODELS) diagnostics

avance: informe/avance.tex
	cd informe && $(LATEX) -interaction=nonstopmode avance.tex \
	 && $(LATEX) -interaction=nonstopmode avance.tex

informe: informe/informe_final.tex
	cd informe && $(LATEX) -interaction=nonstopmode informe_final.tex \
	 && $(LATEX) -interaction=nonstopmode informe_final.tex

session:
	$(R) -e 'writeLines(capture.output(sessionInfo()), "sessionInfo.txt")'

clean-data:
	rm -f data/*.rds figs/* informe/*.aux informe/*.log informe/*.out
