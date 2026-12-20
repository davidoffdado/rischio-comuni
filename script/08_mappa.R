# 08_mappa.R
# Prepara docs/mappa.json per la mappa interattiva (docs/index.html).
# Confini ISTAT 2026 semplificati, coordinate UTM 32N intere in unita' di 100 m.
# Uso: Rscript script/08_mappa.R  (dalla cartella rischio_comuni)
suppressPackageStartupMessages({ library(sf); library(dplyr); library(rmapshaper); library(jsonlite) })
base <- "dati_grezzi/istat/confini/2026/"
com <- st_read(paste0(base, "Com01012026_g/Com01012026_g_WGS84.shp"), quiet = TRUE)
prov <- st_read(paste0(base, "ProvCM01012026_g/ProvCM01012026_g_WGS84.shp"), quiet = TRUE) |> st_drop_geometry()
names(prov) <- toupper(names(prov)); n <- names(com); names(com)[n != "geometry"] <- toupper(n[n != "geometry"])
com <- com |> transmute(id = as.integer(PRO_COM), reg = as.integer(COD_REG), sigla = prov$SIGLA[match(COD_PROV, prov$COD_PROV)])
com <- ms_simplify(com, keep = 0.14, keep_shapes = TRUE)
reg <- ms_dissolve(com, field = "reg")
d <- read.csv("dati/alluvioni_reddito_comuni.csv", fileEncoding = "UTF-8")
# stessi quinti di popolazione per reddito medio degli script 06 e 07
d <- d |> arrange(reddito_medio) |> mutate(quinto = pmin(5, 1 + floor(5 * (cumsum(pop_res011) - pop_res011 / 2) / sum(pop_res011))))
fasce <- d |> group_by(quinto) |> summarise(da = min(reddito_medio), a = max(reddito_medio),
  pa = round(100 * sum(pop_idr_p2) / sum(pop_res011), 1), pf = round(100 * sum(popfr_p3p4) / sum(pop_res021), 1))
print(as.data.frame(fasce))
stopifnot(all(com$id %in% d$pro_com_2026), !anyNA(com$sigla))

x0 <- floor(st_bbox(com)[["xmin"]] / 100); y1 <- ceiling(st_bbox(com)[["ymax"]] / 100)
anelli <- function(g) {
  p <- if (inherits(g, "MULTIPOLYGON")) unlist(unclass(g), recursive = FALSE) else unclass(g)
  lapply(p, function(m) {
    q <- cbind(round(m[, 1] / 100) - x0, y1 - round(m[, 2] / 100))
    q <- q[c(TRUE, rowSums(abs(diff(q))) > 0), , drop = FALSE]
    if (nrow(q) < 4) q <- cbind(round(m[, 1] / 100, 1) - x0, y1 - round(m[, 2] / 100, 1)) # isolotti
    as.vector(t(rbind(q[1, ], diff(q)))) |> round(1)                                    # primo punto, poi differenze
  })
}
i <- match(com$id, d$pro_com_2026)
out <- list(
  w = ceiling(st_bbox(com)[["xmax"]] / 100) - x0, h = y1 - floor(st_bbox(com)[["ymin"]] / 100),
  comuni = lapply(seq_len(nrow(com)), function(k) { r <- d[i[k], ]
    list(n = r$comune_2026, p = com$sigla[k], y = r$reddito_medio, q = r$quinto,
         a = c(round(r$q_p2, 2), r$pop_idr_p2), f = c(round(r$q_fr, 2), r$popfr_p3p4), g = anelli(st_geometry(com)[[k]])) }),
  fasce = fasce, regioni = lapply(st_geometry(reg), anelli))
write(toJSON(out, auto_unbox = TRUE, digits = 4), "docs/mappa.json")
cat("comuni:", length(out$comuni), " KB:", round(file.size("docs/mappa.json") / 1024), "\n")
# versione dei dati nell'indirizzo: cosi' il browser non usa un mappa.json vecchio con la pagina nuova
v <- substr(tools::md5sum("docs/mappa.json"), 1, 8)
h <- readLines("docs/index.html", encoding = "UTF-8")
h <- sub("mappa\\.json\\?v=[0-9a-f]+", paste0("mappa.json?v=", v), h)
writeLines(h, "docs/index.html", useBytes = TRUE)
