# 02_prova_era5land.R
# Prova di download di ERA5-Land su un mese (maggio 2023, alluvione in Emilia-Romagna)
# e confronto tra il dataset orario e quello con le statistiche giornaliere.
# Uso: Rscript script/02_prova_era5land.R  (dalla cartella rischio_comuni)
# La chiave CDS è nel portachiavi di Windows (ecmwfr::wf_set_key).

library(ecmwfr)

dest <- file.path("dati_grezzi", "era5land", "prova")
dir.create(dest, recursive = TRUE, showWarnings = FALSE)

italia <- c(47.1, 6.6, 35.5, 18.6)  # N, O, S, E

# 1) Orario: temperatura a 2 m e pioggia totale, tutte le ore di maggio
#    + 1 giugno alle 00 (la pioggia è cumulata dalle 00 UTC: il totale del giorno D
#    è il valore delle 00 del giorno D+1)
orario <- list(
  dataset_short_name = "reanalysis-era5-land",
  product_type = "reanalysis",
  variable = c("2m_temperature", "total_precipitation"),
  year = "2023", month = "05",
  day = sprintf("%02d", 1:31),
  time = sprintf("%02d:00", 0:23),
  data_format = "netcdf", download_format = "unarchived",
  area = italia,
  target = "era5land_orario_2023_05.nc"
)
giugno1 <- modifyList(orario, list(
  variable = "total_precipitation", month = "06", day = "01", time = "00:00",
  target = "era5land_orario_2023_06_01_00.nc"
))

# 2) Statistiche giornaliere: massimo giornaliero della temperatura
giornaliero <- list(
  dataset_short_name = "derived-era5-land-daily-statistics",
  variable = "2m_temperature",
  year = "2023", month = "05",
  day = sprintf("%02d", 1:31),
  daily_statistic = "daily_maximum",
  time_zone = "utc+00:00",
  frequency = "1_hourly",
  area = italia,
  target = "era5land_giorn_tmax_2023_05.nc"
)

for (req in list(orario, giugno1, giornaliero)) {
  if (file.exists(file.path(dest, req$target))) { message("già presente: ", req$target); next }
  message(Sys.time(), " richiesta: ", req$target)
  tryCatch(
    wf_request(request = req, path = dest, transfer = TRUE, time_out = 3 * 3600),
    error = function(e) message("ERRORE su ", req$target, ": ", conditionMessage(e))
  )
}
print(file.info(list.files(dest, full.names = TRUE))[, "size", drop = FALSE])
