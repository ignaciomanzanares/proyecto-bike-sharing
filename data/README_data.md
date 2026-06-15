# Datos

Los archivos `.csv` no se versionan. Para obtener `day.csv`:

1. Visitar <https://archive.ics.uci.edu/dataset/275/bike+sharing+dataset>.
2. Descargar el ZIP `bike+sharing+dataset.zip`.
3. Descomprimir y colocar `day.csv` (731 filas, 16 columnas) en esta carpeta.

Alternativamente, desde la línea de comandos (requiere `curl` y `unzip`):

```bash
curl -L -o /tmp/bike.zip \
  https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip
unzip -j /tmp/bike.zip day.csv -d data/
```

Cita obligatoria del dataset:

> Fanaee-T, H., & Gama, J. (2014). Event labeling combining ensemble detectors
> and background knowledge. *Progress in Artificial Intelligence*, 2, 113–127.
