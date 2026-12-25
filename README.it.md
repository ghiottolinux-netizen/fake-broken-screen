# Fake Broken Screen (schermo guasto)

**Fa sembrare rotto un computer o un telefono, finché non scrivi una parola segreta o tocchi i quattro angoli.** Per Windows, Mac, Linux e Android.

[Read in English](README.md)

![Un desktop che si guasta: righe colorate, blocchi fuori posto, disturbo, poi schermo nero](preview.gif)

"Mi dispiace, il computer è rotto." È pensato per i genitori che vogliono far staccare un figlio dallo schermo senza trasformarlo in una lite.

Compaiono righe colorate, pezzi dell'immagine saltano fuori posto e ogni tanto lo schermo diventa nero. Tastiera, mouse e schermo tattile non rispondono. Con la parola segreta, o con i quattro angoli sul telefono, tutto torna normale.

| | Scarica | Poi |
|---|---|---|
| **Windows** 10 e 11 | [fake-broken-screen.bat](fake-broken-screen.bat) | [Come si usa su Windows](#come-si-usa-su-windows) |
| **Mac** | [fake-broken-screen.command](fake-broken-screen.command) | [Come si usa su Mac](#come-si-usa-su-mac) |
| **Linux** | [fake-broken-screen.py](fake-broken-screen.py) | [Come si usa su Linux](#come-si-usa-su-linux) |
| **Android** 8 o successivo | [fake-broken-screen.apk](https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.apk) | [Come si usa su Android](#come-si-usa-su-android) |

Per iPhone non c'è, perché iOS non permette a un'app di coprire il resto del telefono.

## Come si usa su Windows

1. Apri [fake-broken-screen.bat](fake-broken-screen.bat) e premi il pulsante di download in alto a destra (**Download raw file**). Mettilo dove tuo figlio non lo trova.
2. Fai doppio clic. Se Windows avvisa che l'autore è sconosciuto, scegli **Ulteriori informazioni** e poi **Esegui comunque**.
3. Scegli la lingua: inglese, italiano, spagnolo, francese, tedesco o portoghese.
4. Scegli cosa fare:

| Opzione | Cosa succede |
|---|---|
| **1 Prova** | Lo schermo si guasta per 45 secondi, poi torna normale da solo. Comincia da qui. |
| **2 Attiva** | Lo schermo si guasta qualche secondo dopo ogni accesso: all'accensione, dopo la sospensione, dopo Win+L. |
| **3 Disattiva** | Spegne e cancella tutto. |

Quando è attivo puoi farlo comparire al volo: premi **Win+L** e rientra.

## Come si usa su Mac

Apri **Terminale** e scrivi:

```
curl -LO https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.command
bash fake-broken-screen.command
```

Il menu, le lingue e le parole segrete sono gli stessi di Windows. Quando è attivo, lo schermo si guasta dopo ogni accesso e ogni volta che viene sbloccato. Per farlo comparire al volo premi **Ctrl+Cmd+Q** e sblocca lo schermo.

- macOS non lascia vedere la scrivania a un programma senza permesso. Per questo lo schermo diventa nero per un secondo, poi torna con il tuo sfondo guasto, senza Dock e senza icone.
- Quando lo attivi, macOS può avvisarti che **osascript** può funzionare in background. È questo programma: lascialo attivo.

## Come si usa su Linux

Apri un terminale sul desktop e scrivi:

```
curl -LO https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.py
python3 fake-broken-screen.py
```

Il menu, le lingue e le parole segrete sono gli stessi di Windows. Quando è attivo, lo schermo si guasta dopo ogni accesso e ogni volta che viene sbloccato.

- Servono Python 3 e GTK 3, che la maggior parte dei desktop ha già. Se manca qualcosa, il programma dice cosa installare.
- Funziona con X11 e con Wayland. Con Wayland guasta il vero desktop dove il sistema lo permette (KDE Plasma, Sway e simili) e lo sfondo negli altri casi, come su GNOME.
- GNOME con Wayland chiede una volta se il programma può bloccare le scorciatoie di sistema: scegli **Consenti**, altrimenti il tasto Super svela il trucco.

## Come si usa su Android

1. Dal telefono scarica [fake-broken-screen.apk](https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.apk) e aprilo. Android chiede se il browser può installare app, e può avvisarti perché questa non viene da un negozio di app.
2. Apri l'app, che si chiama **FBS**, e scegli la lingua.
3. Tocca **Prova per 30 secondi**. La prima volta Android vuole il permesso di mostrarsi sopra le altre app: trova FBS nell'elenco, attivala e torna indietro. Se poi il telefono mostra il messaggio **Visualizzazione a schermo intero**, tocca **OK**: non compare più.
4. Tocca **Attiva**. Da quel momento lo schermo si guasta qualche secondo dopo ogni sblocco, anche dopo un riavvio. Per farlo comparire al volo, blocca il telefono e sbloccalo.

Per toglierla, disinstalla l'app.

Google sta rendendo più severe le regole per le app che non vengono da un negozio. Nel corso del 2027 Android potrebbe chiederti di autorizzare prima le app di sviluppatori non verificati, e ci vuole un giorno.

## Far tornare normale lo schermo

**Sul computer** scrivi la parola della tua lingua, anche se non vedi le lettere. Lo schermo resta normale fino all'accesso o allo sblocco successivo.

| English | Italiano | Español | Français | Deutsch | Português |
|---|---|---|---|---|---|
| `repair` | `ripara` | `repara` | `repare` | `repariere` | `conserta` |

Ogni parola funziona in tutte le lingue.

**Su Android** tocca i quattro angoli dello schermo in ordine, in senso orario da quello in alto a sinistra, senza far passare più di tre secondi tra un tocco e l'altro.

Se non basta:

- **Windows:** premi **Ctrl+Alt+Canc** e apri **Gestione attività**. Anche così lo schermo torna normale.
- **Mac:** tieni premuti **Cmd** e **Opzione** per tre secondi.
- **Linux:** premi **Ctrl+Alt+F3**, accedi, scrivi `pkill -f fake-broken-screen` e torna al desktop con **Ctrl+Alt+F1** o **F2**.
- **Android:** tieni premuto per cinque secondi il tasto che abbassa il volume. Oppure apri la notifica chiamata **FBS** e tocca **Disattiva**. Oppure riavvia il telefono in modalità provvisoria, dove l'app non funziona.

## Prima di usarlo con un bambino

- **Digli subito che non è colpa sua.** Potrebbe pensare di averlo rotto lui.
- **Fa guadagnare tempo, non cambia le abitudini.** Fai tornare lo schermo con una regola, oppure imposta dei limiti di tempo, per esempio con [Microsoft Family Safety](https://www.microsoft.com/it-it/microsoft-365/family-safety).
- **Non usarlo con chi soffre di epilessia fotosensibile.** L'effetto è pensato per restare sotto i tre lampi al secondo sulle zone grandi, ma nessuno lo ha certificato.
- **Non usarlo su un telefono che a tuo figlio può servire per chiedere aiuto.** Mentre lo schermo è guasto si può solo rispondere alle chiamate e fare quelle di emergenza dalla schermata di blocco.

## Cosa fa al tuo dispositivo

- Non chiede permessi di amministratore né una connessione a internet. L'app per Android non ha nemmeno il permesso di collegarsi.
- Non modifica i tuoi file né i driver. La foto del desktop non viene mai inviata e resta in memoria. Solo un Mac che permette già al Terminale di registrare lo schermo la mette in un file temporaneo, cancellato subito.
- L'app per Android non vede il tuo schermo: ci disegna soltanto sopra.
- **Attiva** lo fa partire insieme al computer e **Disattiva** cancella tutto quello che ha creato:
  - Windows: `%LOCALAPPDATA%\FakeBrokenScreen` e una voce tra i programmi di avvio;
  - Mac: `~/Library/Application Support/FakeBrokenScreen` e un file in `~/Library/LaunchAgents`;
  - Linux: `~/.local/share/fake-broken-screen` e un file in `~/.config/autostart`.
- Legge la tastiera solo mentre lo schermo è guasto, per riconoscere la parola segreta. Non registra nulla.
- La schermata di accesso resta normale, perché il sistema non permette ai programmi di disegnarci sopra. Su Android lo stesso vale per le notifiche e per l'app Impostazioni.
- Un antivirus può insospettirsi davanti a un programma fatto in casa che copre lo schermo e ignora la tastiera. Tutto il codice è qui, quindi puoi controllarlo.

Usalo solo sui tuoi dispositivi, o con il permesso del proprietario.

## Come funziona

- **Windows:** il file `.bat` è insieme un menu e un programma in C#. Il menu costruisce il programma con il compilatore di .NET Framework 4, già presente in Windows: non c'è altro da scaricare.
- **Mac:** il file `.command` è insieme un menu e un programma in JavaScript, eseguito da `osascript`, che fa parte di macOS.
- **Linux:** il file `.py` è un programma in Python che disegna con GTK 3.
- **Android:** il file `.apk` è una piccola app in Kotlin. Il codice è in [android](android); `./gradlew assembleRelease` la costruisce.

## Aggiungere una lingua

**Windows**, in `fake-broken-screen.bat`:

1. Copia un blocco della sezione TRANSLATIONS e traducilo.
2. Aggiungilo all'elenco sotto `:language` e ai valori predefiniti appena sopra.
3. Aggiungi la sua parola segreta a `ExitWords`, usando solo lettere A-Z.

Tieni il file in UTF-8 senza BOM e con i fine riga di Windows (CRLF).

**Mac**, in `fake-broken-screen.command`: copia un blocco `text_`, traducilo, aggiungi la sua sigla a `LANGUAGES` e la sua parola a `EXIT_WORDS`.

**Linux**, in `fake-broken-screen.py`: copia un blocco di `TEXTS`, traducilo e aggiungi la sua parola a `EXIT_WORDS`.

**Android**, in `android/app/src/main`: traduci `res/values/strings.xml` in una nuova cartella `values-` e aggiungi la lingua a `Settings.kt`.

## Licenza

[MIT](LICENSE)
