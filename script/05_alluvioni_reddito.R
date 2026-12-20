# 05_alluvioni_reddito.R
# Popolazione esposta ad alluvioni (ISPRA IdroGEO) e reddito medio per comune (MEF 2024):
# tabella unica ai comuni 2026 e indici di concentrazione, nazionali e dentro le regioni.
# Input a mano: dati_grezzi/ispra/comuni_pir.csv (pagina Open data di IdroGEO).
# Percentuali di esposizione sui residenti 2011 (pop_res011), come nei dati ISPRA. -1 = dato mancante.
# Indice > 0: piu' esposti i comuni ricchi; < 0: piu' esposti i comuni poveri.
# L'unita' e' il comune: non dice se dentro il comune siano esposti i poveri o i ricchi.
# Uso: Rscript script/05_alluvioni_reddito.R  (dalla cartella rischio_comuni)

suppressPackageStartupMessages(library(dplyr))

p <- read.csv("dati_grezzi/ispra/comuni_pir.csv", fileEncoding = "UTF-8")
r <- read.csv("dati/raccordo_comuni_2026.csv", fileEncoding = "UTF-8")
red <- read.csv("dati/redditi_comuni_2024.csv", fileEncoding = "UTF-8")
cat("righe ISPRA:", nrow(p), "\n")

# anno dei confini usati da ISPRA: quello con piu' codici in comune
ok <- sapply(split(r$pro_com, r$anno), function(k) c(ispra_trovati = sum(p$pro_com %in% k), assenti_in_ispra = sum(!k %in% p$pro_com)))
print(ok)
anno_ispra <- as.integer(colnames(ok)[order(-ok[1, ], ok[2, ])[1]])
cat("anno scelto per il raccordo:", anno_ispra, "\n")

v <- c("pop_idr_p3", "pop_idr_p2", "pop_idr_p1", "popfr_p3p4")
cat("valori -1 per variabile e regione (solo > 0):\n")
for (i in v) { t <- table(p$cod_reg[p[[i]] < 0]); if (length(t)) { cat(i, ": "); print(t) } }
p <- p |> mutate(across(all_of(v), ~ ifelse(.x < 0, NA, .x)))

u <- left_join(p, r |> filter(anno == anno_ispra) |> select(pro_com, pro_com_2026, comune_2026), by = "pro_com")
cat("ISPRA senza raccordo:\n"); print(u |> filter(is.na(pro_com_2026)) |> select(pro_com, comune))
d <- u |> filter(!is.na(pro_com_2026)) |> group_by(pro_com_2026, comune_2026, cod_reg) |>
  summarise(across(c(pop_res011, pop_res021, all_of(v)), sum), .groups = "drop") |>
  inner_join(red |> select(pro_com_2026, contribuenti, reddito_tot, reddito_medio), by = "pro_com_2026") |>
  mutate(q_p3 = 100 * pop_idr_p3 / pop_res011, q_p2 = 100 * pop_idr_p2 / pop_res011,
         q_p1 = 100 * pop_idr_p1 / pop_res011, q_fr = 100 * popfr_p3p4 / pop_res021)
cat("comuni uniti:", nrow(d), " esposti P2:", sum(d$pop_idr_p2, na.rm = TRUE),
    " P3:", sum(d$pop_idr_p3, na.rm = TRUE), " P1:", sum(d$pop_idr_p1, na.rm = TRUE), "\n")
write.csv(d, "dati/alluvioni_reddito_comuni.csv", row.names = FALSE, fileEncoding = "UTF-8")

# indice di concentrazione con pesi di popolazione e ranghi frazionari (pari merito: rango medio)
ci <- function(h, y, w) {
  k <- !is.na(h) & !is.na(y) & w > 0; h <- h[k]; y <- y[k]; w <- w[k] / sum(w[k])
  g <- tapply(w, y, sum); rk <- (cumsum(g) - g / 2)[as.character(y)]
  m <- sum(w * h); if (length(h) < 3 || m == 0) return(NA_real_)
  2 * sum(w * (h - m) * (rk - sum(w * rk))) / m
}
cat("\nindice nazionale  P3 P2 P1:", round(c(ci(d$q_p3, d$reddito_medio, d$pop_res011), ci(d$q_p2, d$reddito_medio, d$pop_res011), ci(d$q_p1, d$reddito_medio, d$pop_res011)), 3), "\n")
cat("P2 senza Emilia-Romagna:", round(with(filter(d, cod_reg != 8), ci(q_p2, reddito_medio, pop_res011)), 3),
    "; senza i 12 comuni piu' grandi:",
    round(with(d |> arrange(desc(pop_res011)) |> slice(-(1:12)), ci(q_p2, reddito_medio, pop_res011)), 3), "\n")

# quinti di popolazione per reddito medio del comune
dq <- d |> arrange(reddito_medio) |> mutate(quinto = pmin(5, 1 + floor(5 * (cumsum(pop_res011) - pop_res011 / 2) / sum(pop_res011))))
print(as.data.frame(dq |> group_by(quinto) |> summarise(comuni = n(), reddito = round(sum(reddito_tot) / sum(contribuenti)),
  esposti_p2 = sum(pop_idr_p2, na.rm = TRUE), perc_p2 = round(100 * esposti_p2 / sum(pop_res011), 1),
  perc_p2_senza_ER = round(100 * sum(pop_idr_p2[cod_reg != 8], na.rm = TRUE) / sum(pop_res011[cod_reg != 8]), 1))))

# dentro le regioni, con bootstrap sui comuni
set.seed(1)
reg <- d |> group_by(cod_reg) |> group_modify(~ {
  b <- replicate(500, { z <- .x[sample(nrow(.x), replace = TRUE), ]; ci(z$q_p2, z$reddito_medio, z$pop_res011) })
  tibble(comuni = nrow(.x), perc_p2 = round(100 * sum(.x$pop_idr_p2, na.rm = TRUE) / sum(.x$pop_res011), 1),
         indice = round(ci(.x$q_p2, .x$reddito_medio, .x$pop_res011), 3),
         basso = round(quantile(b, .025, na.rm = TRUE), 3), alto = round(quantile(b, .975, na.rm = TRUE), 3))
}) |> ungroup()
print(as.data.frame(reg))
write.csv(reg, "output/concentrazione_p2_regioni.csv", row.names = FALSE)

# scarto dalla media regionale: confronto fra comuni della stessa regione, tutta Italia insieme
m <- lm(q_p2 ~ log(reddito_medio) + factor(cod_reg), d, weights = pop_res011)
m0 <- lm(q_p2 ~ log(reddito_medio), d, weights = pop_res011)
cat("punti di esposizione P2 per +10% di reddito: senza regioni", round(coef(m0)[2] * log(1.1), 2),
    "; dentro le regioni", round(coef(m)[2] * log(1.1), 2), "\n")
