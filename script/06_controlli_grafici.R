# 06_controlli_grafici.R
# Controlli di solidita' su alluvioni e reddito + CSV per Datawrapper.
# Le mappe del pericolo cambiano metodo da un distretto all'altro (Rapporto ISPRA 353/2021):
# i confronti dentro regione e dentro provincia riducono il problema, non lo eliminano.
# Uso: Rscript script/06_controlli_grafici.R  (dalla cartella rischio_comuni)
suppressPackageStartupMessages({ library(dplyr); library(tidyr) })
d <- read.csv("dati/alluvioni_reddito_comuni.csv", fileEncoding = "UTF-8")
d$prov <- d$pro_com_2026 %/% 1000
nomi <- c("Piemonte","Valle d'Aosta","Lombardia","Trentino-Alto Adige","Veneto","Friuli-Venezia Giulia","Liguria","Emilia-Romagna","Toscana","Umbria","Marche","Lazio","Abruzzo","Molise","Campania","Puglia","Basilicata","Calabria","Sicilia","Sardegna")
d$regione <- nomi[d$cod_reg]

# effetto di +10% di reddito, in punti di popolazione esposta; intervallo con bootstrap sulle province
stima <- function(x, y, eff) {
  x <- x[!is.na(x[[y]]), ]; w <- x$pop_res011; l <- log(x$reddito_medio); h <- x[[y]]
  if (eff != "nessuno") { g <- x[[eff]]; s <- function(z) z - (tapply(w * z, g, sum) / tapply(w, g, sum))[as.character(g)]; l <- s(l); h <- s(h) }
  else { l <- l - weighted.mean(l, w); h <- h - weighted.mean(h, w) }
  log(1.1) * sum(w * l * h) / sum(w * l^2)
}
set.seed(1)
campioni <- list(tutti = d, "senza Emilia-Romagna" = filter(d, cod_reg != 8),
  "senza i 12 comuni maggiori" = d |> arrange(desc(pop_res011)) |> slice(-(1:12)))
ris <- list()
for (n in names(campioni)) for (y in c("q_p3", "q_p2", "q_p1")) for (e in c("nessuno", "cod_reg", "prov")) {
  x <- campioni[[n]]; idx <- split(seq_len(nrow(x)), x$prov)
  b <- replicate(300, stima(x[unlist(idx[sample(length(idx), replace = TRUE)]), ], y, e))
  ris[[length(ris) + 1]] <- tibble(campione = n, scenario = y, confronto = e, effetto = round(stima(x, y, e), 2),
    basso = round(quantile(b, .025), 2), alto = round(quantile(b, .975), 2))
}
ris <- bind_rows(ris); print(as.data.frame(ris)); write.csv(ris, "output/controlli_alluvioni_reddito.csv", row.names = FALSE)

# 1) quinti nazionali, con e senza Emilia-Romagna
q <- d |> arrange(reddito_medio) |> mutate(quinto = pmin(5, 1 + floor(5 * (cumsum(pop_res011) - pop_res011 / 2) / sum(pop_res011)))) |>
  group_by(quinto) |> summarise(`Reddito medio` = round(sum(reddito_tot) / sum(contribuenti)),
    Italia = round(100 * sum(pop_idr_p2) / sum(pop_res011), 1),
    `Senza Emilia-Romagna` = round(100 * sum(pop_idr_p2[cod_reg != 8]) / sum(pop_res011[cod_reg != 8]), 1))
write.csv(q, "output/dati_datawrapper/1_quinti.csv", row.names = FALSE, fileEncoding = "UTF-8")
# 2) dentro ogni regione: meta' della popolazione nei comuni piu' poveri e meta' nei piu' ricchi
m <- d |> group_by(regione) |> arrange(reddito_medio, .by_group = TRUE) |>
  mutate(meta = ifelse((cumsum(pop_res011) - pop_res011 / 2) / sum(pop_res011) <= .5, "Comuni piu' poveri", "Comuni piu' ricchi")) |>
  group_by(regione, meta) |> summarise(v = round(100 * sum(pop_idr_p2) / sum(pop_res011), 1), .groups = "drop") |>
  pivot_wider(names_from = meta, values_from = v)
print(as.data.frame(m)); write.csv(m, "output/dati_datawrapper/2_regioni_poveri_ricchi.csv", row.names = FALSE, fileEncoding = "UTF-8")
# 3) mappa per comune
d |> transmute(pro_com = pro_com_2026, comune = comune_2026, regione, reddito_medio, esposti_p2 = pop_idr_p2, perc_p2 = round(q_p2, 1)) |>
  write.csv("output/dati_datawrapper/3_mappa_comuni.csv", row.names = FALSE, fileEncoding = "UTF-8")
