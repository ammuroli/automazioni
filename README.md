# Automazioni

Due automazioni nate da un bisogno reale. Nomi, identificativi e dati personali sono stati rimossi; gli annunci della demo sono inventati.

## 1. Agente che cerca e classifica offerte di lavoro · in uso

- **Problema:** controllare più portali ogni due giorni e ricordare cosa è già stato scartato, e perché.
- **Strumenti:** Claude (istruzioni riutilizzabili e attività pianificate), browser, JSON, HTML e JavaScript.
- **Come funziona:** tre volte a settimana l'agente legge gli annunci recenti, applica criteri scritti, annota motivo e limite di ognuno e aggiorna i dati senza creare doppioni. Una dashboard mostra il risultato. Non si candida mai: decide la persona.
- **Finora:** 26 ricerche, 113 annunci classificati.

![Dashboard demo: offerte classificate con motivo e limite di ognuna](ricerca-lavoro/dashboard.png)

File: [`istruzioni.md`](ricerca-lavoro/istruzioni.md) · [`dashboard.html`](ricerca-lavoro/dashboard.html), da scaricare con `dati-esempio.js` e aprire nel browser.

## 2. Backup delle risposte di un modulo web · concluso

- **Problema:** le risposte raccolte dal sito di un evento stavano solo sul servizio di hosting, senza una copia.
- **Strumenti:** PowerShell 7, API di Netlify Forms, JSON, SHA-256.
- **Come funziona:** lo script scarica tutte le pagine di risposte, confronta i conteggi prima e dopo, crea un archivio ZIP, lo rilegge per verificarlo e ne calcola l'impronta. Se qualcosa non torna si ferma, senza dichiarare riuscito il backup.
- **Uso:** esecuzione settimanale automatica, spenta al termine dell'evento.

File: [`backup-modulo.ps1`](backup-modulo/backup-modulo.ps1)

```powershell
./backup-modulo.ps1 -SiteId "<id-sito>" -FormId "<id-modulo>"
```

---

Codice scritto con l'assistenza dell'AI: problema, regole, limiti e prove sono miei.
