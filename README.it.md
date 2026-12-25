# Fake Broken Screen (schermo guasto)

**Fa sembrare che la scheda video del PC si stia rompendo, finché non scrivi una parola segreta.** Per Windows e Linux.

[Read in English](README.md)

![Un desktop che si guasta: righe colorate, blocchi fuori posto, disturbo, poi schermo nero](preview.gif)

"Mi dispiace, il computer è rotto." È pensato per i genitori che vogliono far staccare un figlio dal PC senza trasformarlo in una lite.

Il programma fotografa il tuo vero desktop e lo rovina dal vivo. La tastiera non risponde, il puntatore del mouse diventa un quadratino di disturbo e ogni tanto lo schermo diventa nero. Scrivi la parola segreta e tutto torna normale.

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

## Far tornare normale lo schermo

Scrivi la parola della tua lingua, anche se non vedi le lettere. Il PC resta normale fino all'accesso o allo sblocco successivo.

| English | Italiano | Español | Français | Deutsch | Português |
|---|---|---|---|---|---|
| `repair` | `ripara` | `repara` | `repare` | `repariere` | `conserta` |

Ogni parola funziona in tutte le lingue. Se la dimentichi:

- **Windows:** premi **Ctrl+Alt+Canc** e apri **Gestione attività**. Anche così lo schermo torna normale.
- **Linux:** premi **Ctrl+Alt+F3**, accedi, scrivi `pkill -f fake-broken-screen` e torna al desktop con **Ctrl+Alt+F1** o **F2**.

## Prima di usarlo con un bambino

- **Digli subito che non è colpa sua.** Potrebbe pensare di averlo rotto lui.
- **Fa guadagnare tempo, non cambia le abitudini.** Fai tornare il PC con una regola, oppure imposta dei limiti di tempo, per esempio con [Microsoft Family Safety](https://www.microsoft.com/it-it/microsoft-365/family-safety).
- **Non usarlo con chi soffre di epilessia fotosensibile.** L'effetto è pensato per restare sotto i tre lampi al secondo sulle zone grandi, ma nessuno lo ha certificato.

## Cosa fa al tuo PC

- Funziona su Windows 10 e 11 e su Linux, senza installazione, senza permessi di amministratore e senza connessione a internet.
- Non modifica i tuoi file né i driver. La foto del desktop resta in memoria: non viene mai salvata né inviata.
- **Attiva** crea una cartella e una voce tra i programmi di avvio. **Disattiva** le cancella. La cartella è `%LOCALAPPDATA%\FakeBrokenScreen` su Windows e `~/.local/share/fake-broken-screen` su Linux.
- Legge la tastiera solo mentre lo schermo è guasto, per riconoscere la parola segreta. Non registra nulla.
- La schermata di accesso resta normale, perché il sistema non permette ai programmi di disegnarci sopra.
- Un antivirus può insospettirsi davanti a un programma fatto in casa che copre lo schermo e ignora la tastiera. Tutto il codice è in quell'unico file, quindi puoi controllarlo.

Usalo solo sul tuo computer, o con il permesso del proprietario.

## Come funziona

- **Windows:** il file `.bat` è insieme un menu e un programma in C#. Il menu costruisce il programma con il compilatore di .NET Framework 4, già presente in Windows: non c'è altro da scaricare.
- **Linux:** il file `.py` è un programma in Python che disegna con GTK 3.

## Aggiungere una lingua

**Windows**, in `fake-broken-screen.bat`:

1. Copia un blocco della sezione TRANSLATIONS e traducilo.
2. Aggiungilo all'elenco sotto `:language` e ai valori predefiniti appena sopra.
3. Aggiungi la sua parola segreta a `ExitWords`, usando solo lettere A-Z.

Tieni il file in UTF-8 senza BOM e con i fine riga di Windows (CRLF).

**Linux**, in `fake-broken-screen.py`: copia un blocco di `TEXTS`, traducilo e aggiungi la sua parola a `EXIT_WORDS`.

## Licenza

[MIT](LICENSE)
