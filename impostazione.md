# Chi sta nelle code? Eventi estremi e disuguaglianze nei comuni italiani

Nota di impostazione, 11 dicembre 2026.

## L'idea in una frase

La teoria dei valori estremi descrive la coda della pericolosità, le disuguaglianze descrivono la coda della vulnerabilità: il rischio sta dove le due code si incontrano.

Il portale (indice tipo CCVI per comune) è il prodotto finale. Il progetto è prima di tutto una domanda di ricerca, da cui si ricavano più articoli.

## Disuguaglianze: non solo reddito

| Dimensione | Domanda | Dati |
|---|---|---|
| Reddito | Il rischio è concentrato nei comuni e nei quartieri più poveri? | MEF IRPEF per comune, IDISE ISTAT 2023 per sezione (indice di disagio), censimento per sezione (occupazione, istruzione) |
| Età | Dove gli anziani, soprattutto soli, sono più esposti al calore? | ISTAT per comune e sezione |
| Genere | Le donne anziane sole (più numerose e più colpite dal calore) dove vivono? | ISTAT età x sesso x famiglie unipersonali (per comune; per sezione l'incrocio non c'è, solo approssimabile) |
| Cittadinanza | Gli stranieri vivono più spesso in aree a rischio? | censimento per sezione |
| Territorio | Aree interne e Sud: più lontani da ospedali e soccorsi? | classificazione SNAI, strutture sanitarie |
| Abitazione | Case vecchie, sovraffollate, piani bassi in aree alluvionabili | censimento abitazioni, ISTAT edifici |
| Capacità istituzionale | I comuni con meno capacità ricevono meno fondi per la prevenzione? | ReNDiS, PNRR, OpenCoesione, dissesto finanziario, piani di protezione civile |

## Domande di ricerca e metodi

1. **Quanto sono cambiati gli estremi?**
   GEV non stazionaria sui massimi annuali della temperatura massima per cella ERA5-Land, 1950-oggi, con il tempo come covariata. La pioggia da ERA5-Land è esclusa perché non vede i nubifragi; per alluvioni e frane si usano le mappe ISPRA, già costruite sui tempi di ritorno. Risultato: tempo di ritorno di oggi dell'evento che nel 1950-1980 era "da 1 su 50 anni". In alternativa, o per controllo, GPD sugli eccessi sopra soglia.

2. **Chi è esposto?**
   Popolazione nelle celle o nelle aree a pericolosità alta, divisa per gruppi (reddito, età, genere, cittadinanza). Misura: indice di concentrazione dell'esposizione, con curve di concentrazione per reddito come nell'economia sanitaria.

3. **Dove si sovrappongono le due code?**
   Mappa bivariata pericolosità x vulnerabilità, comuni sopra il 90° percentile in tutte e due. Più avanti: dipendenza nelle code tra rischi diversi (calore e siccità, piogge estreme e frane).

4. **La prevenzione va dove serve?**
   Fondi per la difesa del suolo e l'adattamento per abitante rispetto al rischio; ruolo della capacità amministrativa.

5. **Quanto è solido l'indice?**
   Analisi di sensibilità su pesi, normalizzazione e aggregazione (medie generalizzate come nel CCVI). Intervalli di confidenza dei livelli di ritorno portati dentro il punteggio. Si mostrano sempre i pilastri separati prima del punteggio unico.

## Avvertenze da tenere presenti

- Fallacia ecologica: un comune povero ed esposto non vuol dire che siano i poveri a essere esposti. Dove si può, si scende alle sezioni di censimento.
- Piccoli comuni: indicatori rumorosi, meglio usare intervalli o stimatori con shrinkage.
- I tempi di ritorno da serie di circa 75 anni sono incerti oltre i 100 anni: non estrapolare troppo.
- ERA5-Land a 9 km vede male le città: per il calore urbano affiancare la temperatura superficiale da satellite.
- ERA5-Land "spalma" le piogge estreme: nella prova di maggio 2023 Faenza ha 85 mm il 16 e 31 mm il 17, contro valori molto più alti ai pluviometri collinari. Per la pioggia usarlo per tendenze e confronti tra territori, non per i valori assoluti, e controllarlo con E-OBS o le stazioni.
