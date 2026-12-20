# 03_scarica_era5land.R
# Scarica ERA5-Land orario sull'Italia, temperatura e punto di rugiada a 2 m, a blocchi di mesi
# (un anno intero supera il limite di Copernicus); un anno per giro, i suoi 4 blocchi chiesti
# in parallelo (il tempo se ne va quasi tutto in coda a Copernicus, non nel download);
# poi riduce ogni anno a Tmax, Tmin e temperatura apparente massima giornaliere e cancella i file orari.
# 14/12/2026: aggiunti punto di rugiada, Tmin e temperatura apparente (per notti tropicali e
# ondate di calore in senso sanitario); download ripartito da capo, i vecchi tmax_*.tif cancellati.
# Sempre il 14/12: passati da NetCDF a GRIB. Il NetCDF a due variabili di Copernicus ha blocchi
# 61x59 celle su molte ore, e GDAL li decomprime a ogni livello: 9,5 minuti per leggere una sola
# variabile di un trimestre. Il GRIB (formato nativo di ERA5-Land) si legge in 2 secondi al mese.
# La pioggia è stata tolta l'11/12/2026: a 9 km ERA5-Land non vede i nubifragi
# (alluvione delle Marche del 15/9/2022: 27-35 mm contro centinaia osservati).
#
# Uso (dalla cartella rischio_comuni):
#   Rscript script/03_scarica_era5land.R 2021              un anno
#   Rscript script/03_scarica_era5land.R 1950 2025         un intervallo
#   Rscript script/03_scarica_era5land.R 1950 2025 1 3     1 anno per giro, blocchi di 3 mesi
#                                                          (default: 1 e 3, cioè 4 richieste per giro)
# 12/12/2026: con 3 anni per giro (12 richieste insieme) Copernicus ha rifiutato le richieste
# ("Maximum number queued requests for this dataset has been reached"). Con 4 alla volta
# (2021 e 2022) funzionava. Se tornano i rifiuti, abbassare max_paralleli qui sotto (anche a 1).
# 13/12/2026: un blocco del 1964 rifiutato per lo stesso motivo un minuto dopo l'invio, ma ecmwfr
# non se ne accorge e aspettava fino al timeout (6 ore). Ora: timeout 2 ore, 1 minuto di pausa
# tra un anno e l'altro, e fino a 3 passate per riprendere gli anni rimasti incompleti.
# Sempre il 13/12, sera: i rifiuti continuavano (1965, 1968), quindi wf_request_batch è stato
# sostituito da scarica_blocchi(), che controlla lo stato di ogni richiesta e reinvia subito
# (dopo 5 minuti) quelle rifiutate.
# Riparte da dove si era fermato: gli anni già ridotti e i blocchi già scaricati vengono saltati.
# Prova sul 2021 (11/12/2026): 4 richieste da 3 mesi accettate, 57 minuti per l'anno, 7 MB di uscita.
#
# Uscita in dati/era5land/, un livello per giorno (°C, giorno UTC):
#   tmax_AAAA.tif    temperatura massima giornaliera
#   tmin_AAAA.tif    temperatura minima giornaliera
#   tappmax_AAAA.tif temperatura apparente massima giornaliera, formula di Kalkstein e Valimont (1986)
#                    usata dal sistema italiano di allerta caldo: Tapp = -2,653 + 0,994 T + 0,0153 Td^2
#                    (T e Td in °C), calcolata ora per ora e poi presa la massima del giorno.
# Un anno è completo solo se esistono tutti e tre i file.

suppressPackageStartupMessages({ library(ecmwfr); library(terra) })

arg <- as.integer(commandArgs(trailingOnly = TRUE))
anni <- if (length(arg) >= 2) arg[1]:arg[2] else arg[1]
anni_giro <- if (length(arg) >= 3) arg[3] else 1
max_paralleli <- 1  # richieste in coda insieme su Copernicus. 14/12/2026: con 4 tutte rifiutate
                    # ("Maximum number queued requests for this dataset... request data sequentially"),
                    # una singola accettata subito; in parallelo comunque arrivavano una ogni ~7 minuti
time_out_ore <- 3   # tempo massimo per un anno, reinvii compresi (di solito ~1 ora)
max_tentativi <- 6  # reinvii di un blocco rifiutato prima di rinunciare (lo riprende la passata dopo)
pausa_rifiuto_sec <- 300  # attesa prima di reinviare un blocco rifiutato
passate <- 3        # a fine giro si riprovano gli anni rimasti incompleti, fino a 3 volte
pausa_sec <- 60     # pausa tra un anno e l'altro
mesi_blocco <- if (length(arg) >= 4) arg[4] else 3

grezzi <- file.path("dati_grezzi", "era5land")
uscita <- file.path("dati", "era5land")
dir.create(grezzi, recursive = TRUE, showWarnings = FALSE)
dir.create(uscita, recursive = TRUE, showWarnings = FALSE)
terraOptions(memfrac = 0.3, progress = 0)  # al massimo il 30% della RAM

blocchi <- split(1:12, ceiling((1:12) / mesi_blocco))
nome_blocco <- function(anno, mesi) sprintf("era5land_t2m_d2m_%d_%02d-%02d.grib", anno, min(mesi), max(mesi))
uscite <- c("tmax", "tmin", "tappmax")
anno_fatto <- function(anni) vapply(anni, function(a) all(file.exists(file.path(uscita, sprintf("%s_%d.tif", uscite, a)))), TRUE)
file_anno <- function(anno) file.path(grezzi, sapply(blocchi, function(m) nome_blocco(anno, m)))

richiesta <- function(anno, mesi) list(
  dataset_short_name = "reanalysis-era5-land",
  product_type = "reanalysis",
  variable = c("2m_temperature", "2m_dewpoint_temperature"),
  year = as.character(anno),
  month = sprintf("%02d", mesi),
  day = sprintf("%02d", 1:31),
  time = sprintf("%02d:00", 0:23),
  data_format = "grib", download_format = "unarchived",
  area = c(47.1, 6.6, 35.5, 18.6),
  target = nome_blocco(anno, mesi)
)

# Il GRIB contiene le due variabili alternate, un livello per ora; si separano dal nome del livello.
# ATTENZIONE: terra etichetta l'unità come "C" ma i valori sono in kelvin (prova del 14/12/2026:
# Roma, luglio 1950, Tmax media 305,6). Si convertono sempre, con un controllo sull'ordine di grandezza.
# Un trimestre alla volta, in memoria (circa 1 GB di picco): un anno intero non sta nel 30% della RAM
# (8 GB) e terra allora rilegge e decodifica tutti i GRIB per ogni pezzo, oltre 10 minuti per anno.
# I trimestri finiscono a mezzanotte UTC, quindi nessun giorno è diviso tra due file.
riduci_blocco <- function(f) {
  x <- rast(f)
  rugiada <- grepl("dewpoint", names(x))
  tt <- time(x)
  stopifnot(sum(rugiada) == sum(!rugiada), all(tt[!rugiada] == tt[rugiada]), !anyDuplicated(tt[!rugiada]))
  v <- values(x)
  stopifnot(mean(v[, 1], na.rm = TRUE) > 220, mean(v[, 1], na.rm = TRUE) < 330)  # kelvin
  t2 <- v[, !rugiada] - 273.15
  d2 <- v[, rugiada] - 273.15
  rm(v); gc()
  giorno <- format(tt[!rugiada], "%Y-%m-%d", tz = "UTC")
  colonne <- split(seq_along(giorno), giorno)
  per_giorno <- function(m, f) vapply(colonne, function(k) do.call(f, c(lapply(k, function(j) m[, j]), na.rm = FALSE)),
                                      numeric(nrow(m)))
  ta <- -2.653 + 0.994 * t2 + 0.0153 * d2^2
  out <- list(tmax = per_giorno(t2, pmax), tmin = per_giorno(t2, pmin), tappmax = per_giorno(ta, pmax),
              ore = lengths(colonne), modello = rast(x, nlyrs = 1))
  rm(t2, d2, ta, x); gc()
  out
}

riduci <- function(anno) {
  nc <- file_anno(anno)
  parti <- lapply(nc, riduci_blocco)
  ore <- unlist(lapply(parti, `[[`, "ore"))
  # ERA5-Land comincia alle 01:00 del 1/1/1950: quel giorno ha 23 ore (verificato il 14/12/2026)
  stopifnot(!anyDuplicated(names(ore)), length(ore) %in% c(365, 366),
            all(ore == 24 | (names(ore) == "1950-01-01" & ore == 23)))
  for (nome in uscite) {
    m <- do.call(cbind, lapply(parti, `[[`, nome))
    r <- rast(parti[[1]]$modello, nlyrs = ncol(m))
    values(r) <- m
    names(r) <- names(ore)
    time(r) <- as.Date(names(ore))
    writeRaster(r, file.path(uscita, sprintf("%s_%d.tif", nome, anno)), overwrite = TRUE,
                gdal = "COMPRESS=DEFLATE", datatype = "FLT4S")
  }
  rm(parti); gc()
  unlink(nc)
  message(Sys.time(), " ridotto e cancellato: ", anno)
}

# Gestore delle richieste al posto di wf_request_batch: ecmwfr 2.0.3 non riconosce lo stato
# "rejected" e aspetta fino al timeout. Qui ogni richiesta si controlla da sola: se Copernicus
# la rifiuta (o fallisce), si cancella dalla coda e si reinvia dopo pausa_rifiuto_sec.
scarica_blocchi <- function(ric) {
  ora <- function() as.numeric(Sys.time())
  coda <- ric
  attivi <- list()
  nomi <- vapply(ric, `[[`, "", "target")
  tentativi <- setNames(integer(length(ric)), nomi)
  non_prima <- setNames(rep(0, length(ric)), nomi)
  inizio <- ora()
  while (length(coda) || length(attivi)) {
    if (ora() - inizio > time_out_ore * 3600) {
      message(Sys.time(), " timeout del giro, restano: ",
              paste(c(names(attivi), vapply(coda, `[[`, "", "target")), collapse = " "))
      for (a in attivi) try(a$delete(), silent = TRUE)
      return(invisible(FALSE))
    }
    # invia le richieste in attesa, fino a max_paralleli insieme
    while (length(attivi) < max_paralleli && length(coda)) {
      pronti <- which(vapply(coda, function(r) ora() >= non_prima[[r$target]], TRUE))
      if (!length(pronti)) break
      r <- coda[[pronti[1]]]
      coda <- coda[-pronti[1]]
      obj <- tryCatch(wf_request(r, transfer = FALSE, path = grezzi, verbose = FALSE),
                      error = function(e) { message(Sys.time(), " invio fallito ", r$target, ": ", conditionMessage(e)); NULL })
      if (is.null(obj)) {
        non_prima[[r$target]] <- ora() + pausa_rifiuto_sec
        coda[[length(coda) + 1]] <- r
        break
      }
      attivi[[r$target]] <- obj
      message(Sys.time(), " inviato ", r$target, " (job ", basename(obj$get_url()), ")")
    }
    Sys.sleep(30)
    # controlla lo stato di quelle inviate
    for (nm in names(attivi)) {
      obj <- attivi[[nm]]
      st <- tryCatch({ obj$update_status(); obj$get_status() }, error = function(e) obj$get_status())
      if (is.null(st) || !length(st)) next  # errore di rete: si riprova al prossimo controllo
      if (st == "successful") {
        tryCatch({ obj$download(); obj$delete() },
                 error = function(e) message(Sys.time(), " errore nel download ", nm, ": ", conditionMessage(e)))
        attivi[[nm]] <- NULL
        if (file.exists(file.path(grezzi, nm))) {
          message(Sys.time(), " scaricato ", nm)
          next
        }
        st <- "download fallito"
      }
      if (st %in% c("rejected", "failed", "dismissed", "deleted", "download fallito")) {
        try(obj$delete(), silent = TRUE)
        attivi[[nm]] <- NULL
        tentativi[[nm]] <- tentativi[[nm]] + 1
        if (tentativi[[nm]] >= max_tentativi) {
          message(Sys.time(), " ", nm, ": ", st, ", tentativo ", tentativi[[nm]], ", rinuncio per questo giro")
        } else {
          message(Sys.time(), " ", nm, ": ", st, ", tentativo ", tentativi[[nm]], ", reinvio tra ",
                  pausa_rifiuto_sec / 60, " minuti")
          non_prima[[nm]] <- ora() + pausa_rifiuto_sec
          coda[[length(coda) + 1]] <- ric[[match(nm, nomi)]]
        }
      }
    }
  }
  invisible(TRUE)
}

for (passata in 1:passate) {
da_fare <- anni[!anno_fatto(anni)]
message(Sys.time(), " passata ", passata, ", anni da scaricare: ", length(da_fare))
if (!length(da_fare)) break
giri <- split(da_fare, ceiling(seq_along(da_fare) / anni_giro))

for (g in giri) {
  ric <- list()
  for (a in g) for (b in which(!file.exists(file_anno(a)))) ric[[length(ric) + 1]] <- richiesta(a, blocchi[[b]])
  if (length(ric)) {
    message(Sys.time(), " richiedo ", paste(g, collapse = " "), " (", length(ric), " richieste)")
    tryCatch(
      scarica_blocchi(ric),
      error = function(e) message("ERRORE nelle richieste di ", paste(g, collapse = " "), ": ", conditionMessage(e))
    )
  }
  for (a in g) {
    if (all(file.exists(file_anno(a)))) {
      tryCatch(riduci(a), error = function(e) message("ERRORE nella riduzione ", a, ": ", conditionMessage(e)))
    } else message("mancano blocchi del ", a, ": si riprova nella prossima passata")
  }
  Sys.sleep(pausa_sec)  # lascia a Copernicus il tempo di togliere dalla coda le richieste chiuse
}
}
mancanti <- anni[!anno_fatto(anni)]
message(Sys.time(), " fine; anni ancora mancanti: ",
        if (length(mancanti)) paste(mancanti, collapse = " ") else "nessuno")
