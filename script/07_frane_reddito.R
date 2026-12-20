# 07_frane_reddito.R
# Frane (P3+P4, pericolosita' elevata e molto elevata) e alluvioni (P2) per quinto di reddito dei comuni.
# Frane: percentuali sui residenti 2021 (dati 2024); alluvioni: sui residenti 2011 (dati 2020), come ISPRA.
# I quinti sono gli stessi per i due rischi (popolazione 2011, come nello script 06).
# Uso: Rscript script/07_frane_reddito.R  (dalla cartella rischio_comuni)
suppressPackageStartupMessages(library(dplyr))
d <- read.csv("dati/alluvioni_reddito_comuni.csv", fileEncoding = "UTF-8")
cat("esposti frane P3+P4:", sum(d$popfr_p3p4), " mancanti:", sum(is.na(d$popfr_p3p4)), "\n")
d <- d |> arrange(reddito_medio) |> mutate(quinto = pmin(5, 1 + floor(5 * (cumsum(pop_res011) - pop_res011 / 2) / sum(pop_res011))))
q <- d |> group_by(quinto) |> summarise(comuni = n(), reddito_da = min(reddito_medio), reddito_a = max(reddito_medio),
  reddito_medio = round(sum(reddito_tot) / sum(contribuenti)),
  alluvioni = round(100 * sum(pop_idr_p2) / sum(pop_res011), 1),
  alluvioni_senza_ER = round(100 * sum(pop_idr_p2[cod_reg != 8]) / sum(pop_res011[cod_reg != 8]), 1),
  esposti_frane = sum(popfr_p3p4), frane = round(100 * sum(popfr_p3p4) / sum(pop_res021), 1))
print(as.data.frame(q))
write.csv(q, "output/dati_datawrapper/4_quinti_alluvioni_frane.csv", row.names = FALSE, fileEncoding = "UTF-8")
cat("quota esposti frane, quinti 1-2:", round(100 * sum(q$esposti_frane[1:2]) / sum(q$esposti_frane), 1),
    " quinti 4-5:", round(100 * sum(q$esposti_frane[4:5]) / sum(q$esposti_frane), 1), "\n")
# effetto di +10% di reddito, bootstrap sulle province
d$prov <- d$pro_com_2026 %/% 1000
st <- function(x, g) { w <- x$pop_res021; l <- log(x$reddito_medio); h <- x$q_fr
  k <- if (is.null(g)) rep(1, nrow(x)) else x[[g]]
  s <- function(z) z - (tapply(w * z, k, sum) / tapply(w, k, sum))[as.character(k)]
  log(1.1) * sum(w * s(l) * s(h)) / sum(w * s(l)^2) }
set.seed(1); idx <- split(seq_len(nrow(d)), d$prov)
for (g in list(NULL, "cod_reg", "prov")) { b <- replicate(500, st(d[unlist(idx[sample(length(idx), replace = TRUE)]), ], g))
  cat(if (is.null(g)) "nazionale" else g, round(st(d, g), 3), " [", round(quantile(b, c(.025, .975)), 3), "]\n") }
cat("primi per quota degli esposti a frane, per regione:\n")
print(as.data.frame(d |> group_by(cod_reg) |> summarise(esp = sum(popfr_p3p4), perc = round(100 * sum(popfr_p3p4) / sum(pop_res021), 1)) |>
  mutate(quota = round(100 * esp / sum(esp), 1)) |> arrange(desc(esp)) |> head(8)))
# peso dei grandi comuni sul risultato
for (n in c("Napoli", "Genova")) print(as.data.frame(d |> filter(comune_2026 == n) |> select(comune_2026, quinto, popfr_p3p4, q_fr)))
