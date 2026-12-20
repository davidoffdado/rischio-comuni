# 00_scarica_basi.R
# Scarica le basi ISTAT del progetto in dati_grezzi/istat (salta i file già presenti).
# Uso: Rscript script/00_scarica_basi.R  (dalla cartella rischio_comuni)

dest <- file.path("dati_grezzi", "istat")
dir.create(dest, recursive = TRUE, showWarnings = FALSE)
options(timeout = 3600)

file_basi <- c(
  # codici dei comuni in vigore
  "Elenco-comuni-italiani.xlsx" =
    "https://www.istat.it/storage/codici-unita-amministrative/Elenco-comuni-italiani.xlsx",
  # conteggio delle variazioni per anno (solo tavole riassuntive, non l'elenco)
  "Variazioni-comuni-1991-2025.xlsx" =
    "https://www.istat.it/wp-content/uploads/2024/09/Variazioni-amministrative-e-territoriali-dei-comuni-Anni-1991-2025.xlsx",
  # confini generalizzati al 1/1/2026 (comuni, province, regioni)
  "Limiti01012026_g.zip" =
    "https://www.istat.it/storage/cartografia/confini_amministrativi/generalizzati/2026/Limiti01012026_g.zip",
  # censimento permanente 2023 per sezione di censimento, un xlsx per regione
  "Dati_regionali_2023.zip" =
    "https://esploradati.istat.it/databrowser/DWL/PERMPOP/SUBCOM/Dati_regionali_2023.zip",
  # censimento 2011 per sezione: l'unico con epoca, materiale e piani degli edifici
  "dati-cpa_2011.zip" =
    "https://www.istat.it/storage/cartografia/variabili-censuarie/dati-cpa_2011.zip"
)

for (nome in names(file_basi)) {
  out <- file.path(dest, nome)
  if (file.exists(out)) { message("già presente: ", nome); next }
  message("scarico: ", nome)
  download.file(file_basi[[nome]], out, mode = "wb", method = "libcurl")
}

# Confini delle sezioni di censimento 2021: uno zip per regione (R01_21.zip ... R20_21.zip).
# Pesanti: si scaricano quando servono (fase 3) con scarica_sezioni(c(1, 3, 12)).
scarica_sezioni <- function(regioni = 1:20) {
  for (r in regioni) {
    nome <- sprintf("R%02d_21.zip", r)
    out <- file.path(dest, "sezioni_2021", nome)
    dir.create(dirname(out), showWarnings = FALSE)
    if (file.exists(out)) next
    download.file(paste0("https://www.istat.it/storage/cartografia/basi_territoriali/2021/", nome),
                  out, mode = "wb", method = "libcurl")
  }
}
