# Scaletta: dalla ricognizione alla pubblicazione

11 dicembre 2026. I tempi sono indicativi e pensati a tempo parziale (accanto al pezzo settimanale per il Sole e al dottorato).
Principio: ogni fase deve chiudersi con un articolo pubblicabile, non solo con il portale alla fine.

---

## Fase 0 - Basi (dicembre 2026)

- [x] Verificare le voci (?) in fonti.md (fatto l'11/12/2026; restano 4 controlli da fare sui siti, elencati in fondo a fonti.md)
- [x] Struttura cartelle: dati_grezzi/, dati/, script/, output/ (11/12)
- [x] Script 00_scarica_basi.R: codici dei comuni, confini 2026, censimento per sezione 2023 e 2011 (11/12)
- [ ] Confini delle sezioni di censimento 2021: funzione scarica_sezioni() nello script, da lanciare in fase 3
- [x] Tabella di raccordo dei codici dei comuni (script 01_raccordo_comuni.R, dati/raccordo_comuni_2026.csv): costruita dai confini ISTAT 2011, 2021, 2023-2026 per sovrapposizione delle aree, senza SITUAS. Unici comuni 2026 senza origine nel 2011: Mappano e Misiliscemi, nati per scorporo (11/12)
- [x] Registrazione su Copernicus CDS (11/12)
- [x] Licenza ERA5-Land e chiave CDS in R; prova su maggio 2023 riuscita con i dati orari (24 MB, 3 minuti), script 02_prova_era5land.R (11/12)
- [x] Scartato il dataset "daily statistics": la richiesta è rimasta in coda più di 3 ore senza partire ed è stata cancellata. Tmax e pioggia giornaliere si calcolano dai dati orari (11/12)
- [ ] Repository GitHub (privato all'inizio)
- [x] Linguaggio: R; installati `extRemes` 2.2.1 ed `ecmwfr` 2.0.3 (11/12)

## Fase 1 - Esposizione e reddito (gennaio 2027)

- [ ] Popolazione esposta a frane e alluvioni per comune (ISPRA IdroGEO)
- [ ] Unione con i redditi IRPEF del MEF e con gli indicatori demografici ISTAT
- [ ] Curve e indice di concentrazione dell'esposizione per reddito

**Articolo 1 (InfoData, chiudibile in una settimana): "Chi vive nelle zone a rischio alluvione è più povero?"**
Pochi dati, uniti per comune, con un messaggio chiaro. Se il risultato è "no", va bene lo stesso: anche questa è una notizia.

## Fase 2 - Il pilastro climatico e la teoria dei valori estremi (febbraio-marzo 2027)

- [x] Download ERA5-Land per l'Italia, tmax, tmin e temperatura percepita massima, 1950-2025 (script 03_scarica_era5land.R, finito il 16/12)
- [x] Decisione dell'11/12/2026: niente pioggia da ERA5-Land. Nella prova del 2022 l'alluvione delle Marche del 15/9 risulta 27-35 mm contro centinaia osservati. Alluvioni e frane dalle mappe ISPRA (già in tempi di ritorno); piogge estreme eventualmente più avanti con stazioni ISPRA/ARPA o VHR-REA_IT (2,2 km, 1989-2020)
- [ ] GEV stazionaria e non stazionaria per cella; livelli di ritorno e intervalli di confidenza
- [ ] Controllo su alcune stazioni (ISPRA SCIA o E-OBS)
- [ ] Indicatori in stile CCVI: estremi dell'ultimo anno, degli ultimi 7 anni, tendenza decennale

**Articolo 2 (il Sole): "L'estate da 1 su 50 anni ora torna ogni X anni"**
Per capoluoghi o per territorio, con mappa del cambiamento dei tempi di ritorno. Il pezzo spiega in modo semplice la teoria dei valori estremi.

## Fase 3 - Disuguaglianze oltre il reddito (marzo-aprile 2027)

- [ ] IDISE ISTAT 2023 per sezione di censimento (indice di disagio già pronto, tutti i comuni)
- [ ] Censimento per sezione: anziani soli per sesso, cittadinanza, istruzione, abitazioni
- [ ] Esposizione al calore per gruppo (età x sesso, cittadinanza)
- [ ] Distanza dai servizi: aree interne, ospedali e pronto soccorso
- [ ] Analisi dentro le grandi città, per sezione di censimento (calore + temperatura superficiale da satellite)

**Articolo 3 (altra testata, tema disuguaglianze o diritti): "Le donne anziane sole e il caldo"**
Età e genere come disuguaglianza davanti agli estremi. Niente Sole se l'angolo diventa sanitario.

**Articolo 4 (altra testata o il Sole): "Il caldo non è uguale in tutti i quartieri"**
Disuguaglianze dentro le grandi città, per sezione di censimento. Città di interesse nazionale, non focus locale.

## Fase 4 - Prevenzione e capacità dei comuni (aprile-maggio 2027)

- [ ] Fondi per la difesa del suolo (ReNDiS), PNRR e OpenCoesione per comune
- [ ] Rapporto tra fondi per abitante e rischio; ruolo di dissesto finanziario e capacità amministrativa
- [ ] Capacità amministrativa: non esiste un dataset nazionale aperto sui piani di protezione civile. Usare dissesto finanziario, personale tecnico e spesa (SIOPE), oppure raccogliere i cataloghi regionali

**Articolo 5 (inchiesta, testata nazionale tipo Domani): "I fondi contro il dissesto arrivano dove serve?"**
Il pezzo più forte dal punto di vista giornalistico: chi ha più rischio e meno capacità resta indietro?

## Fase 5 - L'indice e il portale (maggio-giugno 2027)

- [ ] Pilastro sismico: usare la nuova mappa INGV se è uscita (annunciata per inizio 2027), altrimenti MPS04
- [ ] Normalizzazione, aggregazione con medie generalizzate, pesi
- [ ] Analisi di sensibilità (lo stesso approccio del pezzo sulla classifica Undp)
- [ ] Mappa bivariata pericolosità x vulnerabilità, comuni nella doppia coda
- [ ] Portale: mappa a griglia + scheda per comune, metodologia pubblica, dati scaricabili
- [ ] Automazione: GitHub Actions trimestrale per il pilastro climatico, controllo annuale delle altre fonti
- [ ] Rendere pubblico il repository

**Articolo 6 (lancio del portale): "Dove gli estremi incontrano la fragilità"**
I comuni nella doppia coda, con il portale come strumento per i lettori. Ripreso poi ogni estate o dopo un evento estremo, con i dati aggiornati.

## Fase 6 - Dottorato (dall'estate 2027)

- [ ] Paper metodologico: GEV non stazionaria + indice di concentrazione dell'esposizione, con l'incertezza portata dentro l'indice
- [ ] Possibile capitolo della tesi o presentazione a un convegno

---

## Riepilogo degli articoli

| # | Titolo di lavoro | Testata | Difficoltà | Dipende da |
|---|---|---|---|---|
| 1 | Chi vive nelle zone alluvionabili è più povero? | InfoData | bassa | fase 1 |
| 2 | L'estate da 1 su 50 anni ora torna ogni X anni | il Sole | media | fase 2 |
| 3 | Le donne anziane sole e il caldo | altra testata | media | fasi 2-3 |
| 4 | Il caldo non è uguale in tutti i quartieri | altra testata / il Sole | media-alta | fasi 2-3 |
| 5 | I fondi contro il dissesto arrivano dove serve? | inchiesta nazionale | alta | fasi 1, 4 |
| 6 | Dove gli estremi incontrano la fragilità (portale) | lancio + riprese stagionali | alta | tutte |

Pezzi "di riserva" quando arriva la notizia: dopo un'alluvione o un'ondata di calore, la scheda dei comuni colpiti si ricava dal portale in poche ore.
