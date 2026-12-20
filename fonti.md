# Rischio dei comuni italiani: ricognizione delle fonti

Ricognizione dell'11 dicembre 2026. Idea: indice tipo CCVI (https://climate-conflict.org/www/index/methodology) senza i conflitti.
Struttura: pericolosità x esposizione su griglia, vulnerabilità al livello in cui esiste davvero (comune o sezione di censimento), poi passaggio al comune con media pesata per popolazione.

Le voci con (?) sono state verificate l'11 dicembre 2026 (vedi "Esito delle verifiche" in fondo). Restano con (?) solo i punti che si chiariscono aprendo il sito o il file.

Legenda per l'aggiornamento:
- **continuo**: giorni o settimane, si può scaricare in automatico
- **annuale**: una release all'anno, con un ritardo noto
- **lento**: ogni più anni, o edizioni irregolari

---

## 1. Pericolosità climatica (la parte "viva" dell'indice)

| Fonte | Cosa | Risoluzione | Copertura | Aggiornamento | Accesso |
|---|---|---|---|---|---|
| ERA5-Land (Copernicus CDS) | temperatura, precipitazioni, umidità del suolo, orarie | ~9 km | 1950-oggi | continuo, ritardo ~5 giorni | API `cdsapi` (chiave gratuita) |
| ERA5 (Copernicus CDS) | come sopra, più variabili | ~31 km | 1940-oggi | continuo, ritardo ~5 giorni | API `cdsapi` |
| E-OBS (ECA&D / Copernicus) | temperatura e pioggia giornaliere interpolate dalle stazioni | 0,1° (~11 km) | 1950-oggi | versione completa due volte l'anno (ultima v34.0e, 29/10/2026) + aggiornamento mensile dell'anno in corso | download diretto (surfobs.climate.copernicus.eu) |
| VHR-REA_IT (CMCC) | rianalisi ERA5 ad alta risoluzione sull'Italia | ~2,2 km | 1989-2020 | ferma; un prodotto quasi in tempo reale basato su IA (cGAN), addestrato su VHR-REA_IT, è stato presentato a EGU 2026 con ritardo medio di ~6 giorni: da tenere d'occhio, non ancora un dato consolidato | CMCC Data Delivery System |
| European Drought Observatory (JRC) | SPI, indicatore combinato di siccità (CDI v4) | ~5 km nell'archivio; la pagina della situazione corrente indica 0,25° (base ERA5) (?) | CDI dal 2012 | continuo, ogni 10 giorni; il JRC avverte di leggere CDI e umidità del suolo con cautela da metà maggio 2025 | download e servizi web |
| EFFIS (JRC) | aree bruciate, pericolo incendi | poligoni / ~1 km | 2000-oggi | continuo, quotidiano in stagione | download, servizi web |
| ISPRA SCIA / rapporto "Gli indicatori del clima in Italia" | indicatori climatici dalle stazioni | stazioni | decenni | annuale | portale SCIA |
| Copernicus EMS Rapid Mapping | perimetri di eventi (alluvioni, frane, incendi) | poligoni | 2012-oggi | a evento | download per attivazione |
| Landsat / MODIS LST | temperatura superficiale (isole di calore) | 30 m - 1 km | 2000-oggi | continuo | Google Earth Engine, USGS, NASA |

Note:
- Con ERA5-Land si possono calcolare direttamente gli indicatori in stile CCVI: estremi dell'ultimo anno, estremi accumulati negli ultimi 7 anni, tendenza decennale. Esempi: giorni con Tmax > 35 °C, notti tropicali, durata delle ondate di calore, pioggia massima giornaliera, SPI-12.
- A 9 km le città e le valli strette si vedono male. Per il calore urbano si può affiancare la LST da satellite.

## 2. Pericolosità "fissa" (terreno e sottosuolo)

| Fonte | Cosa | Risoluzione | Ultima versione | Aggiornamento | Accesso |
|---|---|---|---|---|---|
| INGV MPS04 | accelerazione attesa (10% in 50 anni), riferimento normativo | griglia ~5 km | 2004 | lento | esse1.mi.ingv.it |
| INGV MPS19 | nuovo modello di pericolosità sismica | griglia | 2019-2022, mai adottato: le NTC 2018 usano ancora MPS04 | lento |
| INGV, nuova mappa nazionale (progetto ISHM) | nuova pericolosità sismica | griglia | annunciata per inizio 2027; non cambia da sola NTC né classificazione | lento | INGV, quando esce | Zenodo 10.5281/zenodo.7032251 |
| Classificazione sismica dei comuni (DPC) | zona sismica 1-4 per comune | comune | aggiornata dalle Regioni | irregolare | DPC |
| INGV ISIDe / FDSN | catalogo dei terremoti | punti | tempo reale | continuo | API FDSN (webservices.ingv.it) |
| ISPRA IdroGEO, mosaicatura PAI | aree a pericolosità frane e alluvioni, popolazione/edifici esposti per comune | poligoni + comune | Rapporto dissesto 2024 | lento, ~ogni 3 anni (2015, 2018, 2021, 2024) | idrogeo.isprambiente.it, open data |
| ISPRA IFFI | inventario delle frane | poligoni/punti | in aggiornamento | irregolare, dipende dalle Regioni | IdroGEO |
| ISPRA linea di costa (LC20) | linee di costa 1950, 2000, 2006, 2020; stato della costa per comune (dati 2020); censimento delle spiagge 2024 | tratti di costa / comune | 2020 (+ censimento spiagge 2024) | lento | Portale delle coste ISPRA (sinacloud.isprambiente.it), geoDB gratuito |
| DPC zone rosse vulcaniche | Vesuvio (24 comuni + 3 quartieri di Napoli, dal 2013), Campi Flegrei (Bacoli, Monte di Procida, Pozzuoli, Quarto, parti di Giugliano, Marano e Napoli; DGR Campania 669/2014) | comune / parti di comune | confini fermi; cambiano i livelli di allerta (Campi Flegrei gialla, confermata a novembre 2025) | lento | mappe sul sito DPC |

## 3. Esposizione

| Fonte | Cosa | Risoluzione | Ultima versione | Aggiornamento | Accesso |
|---|---|---|---|---|---|
| Griglia di popolazione Eurostat (censimento 2021) | residenti per cella | 1 km | 2021 (versione del 22/01/2025) | lento: nessuna nuova griglia annunciata; esiste anche una griglia JRC-Eurostat a 100 m per il 2021 | Eurostat GISCO, JRC Data Catalogue |
| GHSL (JRC) | popolazione ed edificato | 100 m - 1 km | epoche ogni 5 anni fino al 2030 | lento, nuova release ogni ~2 anni | download JRC |
| ISTAT popolazione residente per comune | residenti, età, sesso | comune | anno in corso | annuale (bilancio demografico mensile) | demo.istat.it, IstatData |
| ISTAT censimento permanente per sezione | popolazione, istruzione, occupazione, famiglie, abitazioni | sezione di censimento | 2023 (note del 2025-2026) | ~ogni 2 anni, con ~2 anni di ritardo | IstatData, pagina "Basi territoriali e variabili censuarie" |
| ISTAT basi territoriali | confini di sezioni e comuni | poligoni | 2021 | con i censimenti | ISTAT |
| Edifici | età e materiale degli edifici | sezione / comune | per sezione solo il censimento 2011 (variabili E1-E31: materiale, epoca, piani, stato di conservazione, in dati-cpa_2011.zip). Il 2023 per sezione ha solo il numero di abitazioni (occupate, vuote, totali): verificato sul tracciato | lento | ISTAT; per le impronte: OSM, EUBUCCO, Microsoft |
| MiC Vincoli in rete / Carta del rischio | beni culturali (~190 mila nella Carta del rischio) | punti | in aggiornamento | irregolare | cartadelrischio.beniculturali.it, Vincoli in rete; export open data non trovato (?). Alternativa pronta: ISPRA pubblica già i beni culturali esposti a frane e alluvioni per comune (IdroGEO) |

## 4. Vulnerabilità e capacità di risposta

| Fonte | Cosa | Livello | Aggiornamento | Accesso |
|---|---|---|---|---|
| MEF redditi IRPEF per comune | reddito medio, distribuzione per classi | comune | annuale, ~2 anni di ritardo | MEF Dipartimento Finanze, open data |
| ISTAT IVSM | indice di vulnerabilità sociale e materiale | comune | fermo al censimento 2011, nessuna versione 2021 pubblicata | ottomilacensus.istat.it |
| **ISTAT IDISE** (il successore di fatto) | indice di disagio socio-economico: 9 indicatori + indice composito (metodo AMPI) | **sezione di censimento** | 2021 (primi comuni), 2023 per sezione per tutti i comuni (note di dicembre 2025) | ISTAT, comunicato IDISE e pagina "dati per sezioni di censimento" |
| ISTAT censimento per sezione | anziani, istruzione, stranieri, famiglie unipersonali | sezione | ~ogni 2 anni | IstatData |
| ISTAT indicatori demografici | indice di vecchiaia, dipendenza | comune | annuale | IstatData |
| Classificazione aree interne (SNAI) | distanza dai poli di servizi | comune | ciclo 2021-2027 | Agenzia per la coesione |
| Ministero della Salute | strutture ospedaliere e pronto soccorso | punti / indirizzi | data di aggiornamento dell'anagrafica non trovata (?); in alternativa Annuario statistico del SSN e OpenStreetMap | dati.salute.gov.it |
| Ministero della Salute, sorveglianza accessi in PS per ondate di calore | accessi in pronto soccorso durante il caldo | città | ogni estate dal 2019 | salute.gov.it |
| Ministero dell'Interno | comuni in dissesto e predissesto | comune | continuo | Finanza locale |
| DPC | piani comunali di protezione civile | comune | nessun dataset nazionale aperto: il "Catalogo nazionale dei piani" è in costruzione (specifiche di gennaio 2024), i dati passano dalle Regioni. Per ora solo cataloghi regionali o richiesta di accesso agli atti | DPC, Regioni |
| ISPRA ReNDiS | interventi di difesa del suolo finanziati dal 1999 (~26 mila, 19,2 miliardi) | intervento / comune | dati aggiornati a dicembre 2024; aggiornamento circa annuale con il rapporto ISPRA | rendis.isprambiente.it, IdroGEO |
| SIOPE / OpenBDAP | spesa dei comuni | comune | continuo (SIOPE), annuale (bilanci) | siope.it, bdap |
| OpenCoesione / ReGiS PNRR | progetti finanziati | progetto / comune | bimestrale (OpenCoesione) | open data |
| ISTAT Bes dei territori | benessere per provincia e alcuni comunali | provincia | annuale | ISTAT |

## 5. Indici esistenti con cui confrontarsi

- ISTAT + Casa Italia, "Mappa dei rischi dei comuni italiani" (dati al 30/06/2018): https://www.istat.it/statistiche-per-temi/focus/informazioni-territoriali-e-cartografiche/rappresentazioni-cartografiche-interattive/mappa-dei-rischi-dei-comuni-italiani/
- CMCC, "Analisi del rischio. I cambiamenti climatici in Italia" (2020) e focus sulle sei città (2021)
- ISPRA, Rapporto dissesto idrogeologico 2024
- JRC Risk Data Hub, EEA European Climate Risk Assessment (scala europea)
- Legambiente, osservatorio CittàClima (conteggio degli eventi)

---

## 6. Si può aggiornare da solo?

In parte sì. Conviene dividere l'indice in tre velocità.

**Continuo (automatizzabile davvero).** ERA5-Land, EDO, EFFIS, catalogo INGV.
È il pilastro climatico, l'unico che cambia davvero da un mese all'altro, come nel CCVI (aggiornato ogni trimestre).
Schema possibile, uguale a quello già usato per lo scraper delle carceri:
1. GitHub Actions con cron mensile o trimestrale;
2. scarica via API solo i mesi nuovi (chiave CDS salvata come secret);
3. ricalcola gli indicatori climatici su griglia e li aggrega per comune;
4. ricalcola l'indice e pubblica i file (es. GitHub Pages).

Attenzione ai limiti: un job GitHub Actions dura al massimo 6 ore e lo spazio è poco. Si salvano solo gli aggregati (mensili per cella), non i dati orari.

**Annuale (semi-automatico).** Popolazione ISTAT, redditi MEF, indicatori demografici, Bes.
Uno script controlla se è uscita una release nuova (URL o data del file) e la scarica; poi conviene un controllo a mano, perché formati e codici dei comuni cambiano (fusioni di comuni ogni anno).

**Lento (a mano).** IdroGEO/PAI, MPS04/MPS19, griglie di popolazione, edifici, IVSM.
Si aggiornano ogni pochi anni, a volte cambiando metodo: meglio un aggiornamento manuale con verifica.

Regole utili:
- tenere versioni datate dell'indice, così una variazione in classifica si può spiegare (dato nuovo o cambio di metodo?);
- usare una tabella di raccordo dei codici ISTAT dei comuni per gestire fusioni e soppressioni;
- tenere separato il punteggio climatico, che si muove, dagli altri pilastri, che sono quasi fermi: altrimenti gli spostamenti sembrano dovuti alla vulnerabilità quando invece dipendono dal meteo dell'anno.

---

## 7. Esito delle verifiche (11 dicembre 2026)

**Confermato o corretto**
- E-OBS: versione completa due volte l'anno (v34.0e del 29/10/2026), più aggiornamenti mensili. Si può automatizzare.
- VHR-REA_IT: ferma al 2020. Il prodotto quasi in tempo reale esiste solo come abstract EGU 2026.
- MPS19: mai adottato. INGV annuncia una nuova mappa nazionale per inizio 2027: conviene aspettarla prima di fissare il pilastro sismico.
- Linea di costa ISPRA: dati 2020 (con storico dal 1950) e censimento delle spiagge 2024.
- Zone rosse vulcaniche: confini fermi dal 2013-2014.
- Griglia Eurostat: ferma al 2021, nessuna nuova annunciata.
- IVSM: mai aggiornato al 2021. **Al suo posto c'è IDISE**, indice di disagio socio-economico per sezione di censimento, 2023 per tutti i comuni. È la scoperta più utile: vulnerabilità sociale sotto il livello comunale, già pronta.
- ReNDiS: dati a dicembre 2024, ~26 mila interventi dal 1999.
- Piani comunali di protezione civile: nessun dataset nazionale aperto. Per l'articolo 5 serve un'altra misura della capacità dei comuni, oppure una raccolta regione per regione.

**Secondo giro di verifiche (11 dicembre 2026)**
- Censimento 2023 per sezione (tracciato letto dal file): popolazione per sesso ed età in classi di 5 anni, istruzione, occupati, italiani e stranieri per età, luogo di nascita, famiglie per numero di componenti, automobili, abitazioni occupate e vuote. **Non c'è** l'incrocio età x famiglie unipersonali: gli "anziani soli" per sezione non si ricavano direttamente. Si possono approssimare (quota di over 75 x quota di famiglie di 1 componente) oppure scendere al comune, dove ISTAT pubblica le famiglie per tipologia.
- Edifici: dettagli strutturali per sezione solo nel 2011 (vedi tabella).

**Restano aperti (i siti caricano i dati via JavaScript, vanno aperti nel browser)**
- European Drought Observatory: risoluzione del prodotto scaricabile (5 km o 0,25°). La pagina di download non mostra l'elenco dei prodotti.
- Beni culturali: Vincoli in rete è dietro login e non ha export aperto; dati.cultura.gov.it ha un endpoint SPARQL (licenza CC-BY 4.0) da esplorare. Intanto si usano i beni esposti per comune di IdroGEO.
- Ministero della Salute: il catalogo di dati.salute.gov.it carica i dataset via JavaScript (tag "Ospedali", "Posti letto", licenza IODL 2.0). Per il pronto soccorso non risulta niente: alternativa OpenStreetMap.
- Raccordo dei codici dei comuni: l'elenco delle variazioni (soppressioni, fusioni) si esporta da SITUAS (situas.istat.it, sezione Variazioni), anche questo solo dal browser.

Fonti delle verifiche: surfobs.climate.copernicus.eu; meetingorganizer.copernicus.org/EGU26/EGU26-5719; drought.emergency.copernicus.eu (factsheet CDI v4); ilfoglietto.it e ingenio-web.it su MPS19 e nuova mappa INGV; isprambiente.gov.it (coste, ReNDiS, rapporto dissesto 2024); protezionecivile.gov.it; ec.europa.eu/eurostat/web/gisco (population grids); istat.it (IDISE 2021 e 2023, "Le misure della vulnerabilità", sezioni di censimento 2023).

## Omogeneità delle mappe delle alluvioni (verifica del 20 dicembre 2026)

Fonte: [Rapporto ISPRA 353/2021](https://www.isprambiente.gov.it/files2021/pubblicazioni/rapporti/rapporto_alluvioni_ispra_353_16_11_2021_rev2.pdf), mosaicatura 2020, la stessa usata nel rapporto 2024 (415/2025).

- I metodi cambiano tra i distretti e anche dentro il bacino del Po: modelli idraulici soprattutto sul reticolo principale, metodo morfologico o storico-inventariale altrove (par. 7).
- In parte della Campania (Sinistra Sele) il reticolo secondario è "sovente non indagato".
- Trentino-Alto Adige: fornito uno scenario unico, quindi P1, P2 e P3 non sono confrontabili con le altre regioni.
- Emilia-Romagna: 62,5% dei residenti in area P2; in provincia di Ferrara i comuni sono quasi interamente in area allagabile (P2 e P1).
- L'aggiornamento delle mappe era previsto per il 2026: controllare se è uscito prima di pubblicare.
