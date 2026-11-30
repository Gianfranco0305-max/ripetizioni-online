# Ripeti — lancio gratuito / Cobalt

Questa cartella è separata dal sito precedente. Il prototipo Workspace è disponibile in public/demo/. Nessuna funzione sociale reale: Connect resta una simulazione 18+.

## Cloudflare Pages
- Collega il repository ripetizioni-online al tuo account Cloudflare Pages. Root directory: launch. Framework: None. Build command: vuoto. Build output directory: public.
- Crea un database D1 separato, ad esempio ripeti-launch, applica schema.sql e associa il binding RIPETI_DB al progetto Pages.
- Crea un widget Turnstile per il dominio verificato. Imposta TURNSTILE_SITE_KEY e TURNSTILE_SECRET (quest'ultimo come secret, mai nel repository).
- Imposta PUBLIC_ORIGIN al dominio HTTPS esatto (senza slash finale), PRIVACY_PATH a una pagina locale di informativa completa verificata, PRIVACY_VERSION a un identificativo di versione. Mantieni ENABLE_SIGNUPS=false fino a revisione dell'informativa, verifica contatto/titolare, procedura di cancellazione e test del backend. La pagina non richiede dati personali quando non configurata.
- Dopo verifica della configurazione, abilita ENABLE_SIGNUPS=true. Effettua test con account autorizzati, controlla il database e cancella i record di prova. Il modulo non verifica l'identità o l'età, raccoglie soltanto manifestazioni di interesse di adulti dichiarati. Non autorizza l'accesso a Connect.
- Test di sicurezza prima dell'apertura: token Turnstile mancanti/scaduti/riutilizzati, provenienza e action errate, input non validi, duplicati e indisponibilità D1. Non inserire dati personali di minori.
- Analytics: abilita Cloudflare Web Analytics dal dashboard dopo la revisione privacy; la vista privata daily_conversions aggrega le adesioni uniche per data, ruolo e canale UTM (non rappresenta un tasso di conversione senza dati di visite).
- SEO: quando il dominio definitivo è verificato e le pagine sono pronte, esegui da launch: node tools/release.mjs https://DOMINIO. Verifica e committa sitemap/robots/canonical; invia la sitemap in Search Console. Non indicizzare la demo.
- QR: genera un QR con l'URL definitivo e utm_source=qr, dopo la pubblicazione. Non distribuire URL di prova come servizio operativo.
- Social: preparare profili Ripeti, reclutare tutor e ambassador; nessun invio automatico o pubblicazione esterna configurati.

## Limiti
Nessun database o servizio Cloudflare è creato automaticamente da questi file. Nessuna spesa attivata. Le adesioni sono disabilitate per default. Prima della raccolta occorre una informativa con identità e contatto del titolare, finalità, base giuridica, tempi di conservazione, destinatari e diritti, revisione dei fornitori e procedure per cancellazione. Per la piattaforma vera occorrono autenticazione, ruoli, prenotazioni, verifica 18+ indipendente e moderazione.

## Campagna iniziale
Obiettivo: 500 manifestazioni di interesse, non numero già acquisito. Nessuna scarsità fittizia. Accesso previsto gratuito, lezioni professionali a pagamento, commissione Ripeti prevista 0% durante pilota. Campagna concentrata su Teramo, L'Aquila, Chieti e Pescara.
