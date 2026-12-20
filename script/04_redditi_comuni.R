# 04_redditi_comuni.R
# Redditi IRPEF per comune (MEF, anno d'imposta 2024), riportati ai comuni al 1/1/2026.
# Fonte: https://www1.finanze.gov.it/finanze/analisi_stat/public/index.php?opendata=yes
# Reddito medio = ammontare del reddito complessivo / numero di contribuenti (tutti, non solo chi ha un reddito).
# Attenzione: e' un reddito medio per contribuente, non per abitante ne' per famiglia.
# Uso: Rscript script/04_redditi_comuni.R  (dalla cartella rischio_comuni)

suppressPackageStartupMessages(library(dplyr))

dest <- file.path("dati_grezzi", "mef")
nome <- "Redditi_e_principali_variabili_IRPEF_su_base_comunale_CSV_2024"
zip <- file.path(dest, "irpef_comuni_2024.zip")
dir.create(dest, recursive = TRUE, showWarnings = FALSE)
if (!file.exists(zip)) download.file(paste0(
  "https://www1.finanze.gov.it/finanze/analisi_stat/public/v_4_0_0/contenuti/", nome, ".zip"),
  zip, mode = "wb", method = "libcurl")
unzip(zip, exdir = file.path(dest, "irpef_2024"), overwrite = TRUE)

x <- read.csv2(file.path(dest, "irpef_2024", paste0(nome, ".csv")), check.names = FALSE,
               colClasses = "character", fileEncoding = "UTF-8", row.names = NULL)
num <- function(v) suppressWarnings(as.numeric(v))
# Le celle vuote nelle fasce di reddito NON sono zeri: il MEF non mostra i valori dei gruppi piu' piccoli.
# Restano NA, quindi la quota per fascia manca dove una delle fasce usate e' vuota.
mef <- tibble(
  pro_com = suppressWarnings(as.integer(x[["Codice Istat Comune"]])),
  comune_mef = x[["Denominazione Comune"]],
  contribuenti = num(x[["Numero contribuenti"]]),
  reddito_tot = num(x[["Reddito complessivo - Ammontare in euro"]]),
  contrib_fino_10k = num(x[["Reddito complessivo minore o uguale a zero euro - Frequenza"]]) +
                     num(x[["Reddito complessivo da 0 a 10000 euro - Frequenza"]]),
  contrib_oltre_75k = num(x[["Reddito complessivo da 75000 a 120000 euro - Frequenza"]]) +
                      num(x[["Reddito complessivo oltre 120000 euro - Frequenza"]])
)

r <- read.csv(file.path("dati", "raccordo_comuni_2026.csv"), fileEncoding = "UTF-8")
r25 <- r |> filter(anno == 2025) |> select(pro_com, pro_com_2026, comune_2026)
unito <- left_join(mef, r25, by = "pro_com")
cat("righe MEF:", nrow(mef), "\nsenza raccordo:\n")
print(as.data.frame(filter(unito, is.na(pro_com_2026))))
cat("comuni 2025 assenti nel MEF:\n"); print(anti_join(r25, mef, by = "pro_com"))

out <- unito |> filter(!is.na(pro_com_2026)) |>
  group_by(pro_com_2026, comune_2026) |>
  summarise(across(c(contribuenti, reddito_tot, contrib_fino_10k, contrib_oltre_75k), sum), .groups = "drop") |>
  mutate(reddito_medio = round(reddito_tot / contribuenti),
         quota_fino_10k = round(100 * contrib_fino_10k / contribuenti, 2),
         quota_oltre_75k = round(100 * contrib_oltre_75k / contribuenti, 2))
write.csv(out, file.path("dati", "redditi_comuni_2024.csv"), row.names = FALSE, fileEncoding = "UTF-8")

cat("senza quota fino a 10k:", sum(is.na(out$quota_fino_10k)), "; senza quota oltre 75k:", sum(is.na(out$quota_oltre_75k)),
    "; senza reddito medio:", sum(is.na(out$reddito_medio)), "\n")
cat("comuni 2026 in uscita:", nrow(out), "\n")
cat("reddito medio nazionale:", round(sum(out$reddito_tot) / sum(out$contribuenti)), "\n")
print(summary(out$reddito_medio))
print(as.data.frame(slice_max(out, reddito_medio, n = 3))); print(as.data.frame(slice_min(out, reddito_medio, n = 3)))
print(as.data.frame(filter(out, comune_2026 %in% c("Macerata", "Milano", "Roma"))))
