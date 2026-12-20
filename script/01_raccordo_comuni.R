# 01_raccordo_comuni.R
# Tabella di raccordo tra i codici dei comuni di anni passati e quelli al 1/1/2026,
# costruita dai confini ISTAT invece che dall'elenco delle variazioni (SITUAS).
# Metodo: per ogni comune di un anno passato si prende un punto interno al poligono
# e si guarda in quale comune 2026 cade. Gestisce fusioni, incorporazioni e cambi
# di codice (es. riordino delle province sarde del 2016).
# Uso: Rscript script/01_raccordo_comuni.R  (dalla cartella rischio_comuni)

suppressPackageStartupMessages({ library(sf); library(dplyr) })
sf_use_s2(FALSE)
options(timeout = 3600)

dest <- file.path("dati_grezzi", "istat", "confini")
dir.create(dest, recursive = TRUE, showWarnings = FALSE)
base_url <- "https://www.istat.it/storage/cartografia/confini_amministrativi/generalizzati/"

# anni da raccordare: 2011 e 2021 (censimenti), 2023-2025 (dati comunali recenti)
anni <- c(
  "2011" = "Limiti2011_g.zip",
  "2021" = "Limiti2021_g.zip",
  "2023" = "2023/Limiti01012023_g.zip",
  "2024" = "2024/Limiti01012024_g.zip",
  "2025" = "2025/Limiti01012025_g.zip",
  "2026" = "2026/Limiti01012026_g.zip"
)

leggi_comuni <- function(anno) {
  zip <- file.path(dest, basename(anni[[anno]]))
  if (!file.exists(zip)) download.file(paste0(base_url, anni[[anno]]), zip, mode = "wb", method = "libcurl")
  cartella <- file.path(dest, anno)
  if (!dir.exists(cartella)) unzip(zip, exdir = cartella)
  shp <- list.files(cartella, pattern = "^Com.*\\.shp$", recursive = TRUE, full.names = TRUE)[1]
  x <- st_read(shp, quiet = TRUE)
  nomi <- setNames(names(x), toupper(names(x)))
  st_sf(pro_com = as.integer(x[[nomi[["PRO_COM"]]]]),
        comune = x[[nomi[["COMUNE"]]]],
        geometry = st_geometry(x))
}

com26 <- leggi_comuni("2026")

nuovi <- com26 |> rename(pro_com_2026 = pro_com, comune_2026 = comune) |> st_make_valid()

raccordo <- lapply(setdiff(names(anni), "2026"), function(anno) {
  old <- leggi_comuni(anno) |> st_transform(st_crs(com26)) |> st_make_valid()
  old$area_old <- as.numeric(st_area(old))
  # sovrapposizione delle aree: ogni comune passato va nel comune 2026 che ne contiene la quota maggiore
  inter <- suppressWarnings(st_intersection(old, nuovi))
  inter$quota <- as.numeric(st_area(inter)) / inter$area_old
  st_drop_geometry(inter) |>
    group_by(pro_com) |> slice_max(quota, n = 1, with_ties = FALSE) |> ungroup() |>
    right_join(st_drop_geometry(old) |> select(pro_com, comune), by = c("pro_com", "comune")) |>
    transmute(anno = as.integer(anno), pro_com, comune, pro_com_2026, comune_2026,
              quota = round(quota, 3))
}) |> bind_rows()

dir.create("dati", showWarnings = FALSE)
write.csv(raccordo, file.path("dati", "raccordo_comuni_2026.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# controlli
cat("Comuni al 1/1/2026:", nrow(com26), "\n")
print(raccordo |> group_by(anno) |> summarise(
  comuni = n(),
  senza_corrispondenza = sum(is.na(pro_com_2026)),
  codice_cambiato = sum(pro_com != pro_com_2026, na.rm = TRUE),
  comuni_2026_coperti = n_distinct(pro_com_2026, na.rm = TRUE),
  quota_sotto_95 = sum(quota < 0.95, na.rm = TRUE)
))
# comuni 2026 senza un comune di origine: nati per scorporo (es. Mappano, Misiliscemi)
for (a in unique(raccordo$anno)) {
  m <- com26 |> st_drop_geometry() |> filter(!pro_com %in% raccordo$pro_com_2026[raccordo$anno == a])
  if (nrow(m)) cat(a, "- comuni 2026 nati per scorporo:", paste(m$comune, collapse = ", "), "\n")
}
# comuni divisi tra più comuni 2026 (quota < 95%): da trattare a parte
print(raccordo |> filter(quota < 0.95) |> arrange(anno, quota), n = 50)
