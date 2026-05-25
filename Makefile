## Makefile — proyecto Bike Sharing EYP2307

R       ?= Rscript
LATEX   ?= xelatex
DATA    := data/day.csv
CLEAN   := data/bike_clean.rds
MODELS  := data/models.rds

.PHONY: all data clean-data avance informe session help

help:
	@echo "Targets disponibles:"
	@echo "  data       Descarga day.csv desde UCI"
	@echo "  all        Corre toda la pipeline de análisis"
	@echo "  avance     Compila informe/main.pdf (avance)"
	@echo "  informe    Compila informe/informe_final.pdf"
	@echo "  session    Regenera sessionInfo.txt"
	@echo "  clean-data Borra data/*.rds y figuras"

$(DATA):
	@mkdir -p data
	curl -L -o /tmp/bike.zip \
	  https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip
	unzip -o -j /tmp/bike.zip day.csv hour.csv -d data/
	rm /tmp/bike.zip

data: $(DATA)

$(CLEAN): $(DATA) R/01_clean.R
	$(R) R/01_clean.R

$(MODELS): $(CLEAN) R/03_models.R
	$(R) R/03_models.R

eda: $(CLEAN)
	$(R) R/02_eda.R
	@cp figs/fig_eda_panel.pdf informe/img/ 2>/dev/null || true

diagnostics: $(MODELS)
	$(R) R/04_diagnostics.R

all: $(CLEAN) eda $(MODELS) diagnostics

avance: informe/main.tex
	cd informe && $(LATEX) -interaction=nonstopmode main.tex \
	 && $(LATEX) -interaction=nonstopmode main.tex

informe: informe/main.tex
	cd informe && $(LATEX) -interaction=nonstopmode main.tex \
	 && $(LATEX) -interaction=nonstopmode main.tex

session:
	$(R) -e 'writeLines(capture.output(sessionInfo()), "sessionInfo.txt")'

clean-data:
	rm -f data/*.rds figs/*.pdf figs/*.png figs/*.csv \
	      informe/*.aux informe/*.log informe/*.out informe/*.toc \
	      informe/*.lof informe/*.lot
