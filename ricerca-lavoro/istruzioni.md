# Istruzioni dell'agente

Versione ridotta e resa anonima di quelle in uso.

## Regole ferme
- Non candidarti, non scrivere a nessuno, non salvare nulla negli account.
- Non superare CAPTCHA o verifiche di sicurezza: passa al portale successivo e annotalo.
- Fai pause tra una ricerca e l'altra.

## Criteri
- **Ruoli:** web, dati, automazioni, supporto applicativo, sicurezza informatica junior.
- **Dove:** da remoto, oppure entro 45 minuti d'auto.
- **Escludi:** vendita, call center, laurea obbligatoria, più di 2 anni di esperienza.

## Esecuzione
1. Lunedì, mercoledì e venerdì cerca gli annunci degli ultimi 3 giorni, così c'è sempre un margine.
2. Apri solo quelli che superano i criteri da titolo e anteprima.
3. Elimina i doppioni: stessa azienda e stesso ruolo.
4. Segna come «fresca» ogni offerta pubblicata nelle ultime 24 ore.

## Dati
Non riscrivere il file da zero. Per ogni annuncio cerca la voce per `id` o URL:
- **esiste:** aggiorna stato e data di verifica, aggiungi una riga alla storia;
- **è nuova:** aggiungila con motivo e limite;
- **attiva ma non ricontrollata:** diventa `da-verificare`.

Stati: `top` (le 5 migliori), `aperta`, `da-verificare`, `chiusa`, `scartata` (con motivo).
Alla fine verifica che il JSON si rilegga senza errori.

## Riepilogo
Invia le 5 offerte migliori con motivo e limite, più i blocchi incontrati.
