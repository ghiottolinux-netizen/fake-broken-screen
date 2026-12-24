// 2>nul||@goto :start
/*
:start
@echo off
rem ============================================================================
rem  FAKE BROKEN SCREEN - makes a Windows PC look like its graphics card is dying
rem
rem  Double-click this file, choose a language, choose an option.
rem  To bring the screen back, type the word shown in the menu: "repair" works in
rem  every language. Emergency exit: Ctrl+Alt+Del, then Task Manager.
rem
rem  It does not change your files or drivers. It takes a picture of the desktop,
rem  keeps it in memory only, and shows it full screen, "broken".
rem  "Turn on" adds it to the programs that start with Windows.
rem  "Turn off" removes everything.
rem
rem  The menu is right below. The program itself (C#) is further down: it is built
rem  on your PC with the compiler that is already part of Windows.
rem
rem  License: MIT
rem ============================================================================
setlocal EnableExtensions DisableDelayedExpansion
title Fake Broken Screen
set "SELF=%~f0"
set "DIR=%LOCALAPPDATA%\FakeBrokenScreen"
set "EXE=%DIR%\FakeBrokenScreen.exe"
set "RUN=HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"

rem --- accented letters need UTF-8; the previous code page comes back on exit
set "OLDCP="
for /f "tokens=2 delims=:" %%a in ('chcp') do set "OLDCP=%%a"
chcp 65001 >nul

rem --- the default choice is the language of Windows
set "SYS="
for /f "tokens=3" %%a in ('reg query "HKCU\Control Panel\International" /v LocaleName 2^>nul') do set "SYS=%%a"
call :default 1 English
if /i "%SYS:~0,2%"=="it" call :default 2 Italiano
if /i "%SYS:~0,2%"=="es" call :default 3 Español
if /i "%SYS:~0,2%"=="fr" call :default 4 Français
if /i "%SYS:~0,2%"=="de" call :default 5 Deutsch
if /i "%SYS:~0,2%"=="pt" call :default 6 Português

:language
cls
echo.
echo   FAKE BROKEN SCREEN 1.0
echo.
echo   1 = English
echo   2 = Italiano
echo   3 = Español
echo   4 = Français
echo   5 = Deutsch
echo   6 = Português
echo.
set "N="
set /p "N=  1-6, Enter = %DEFNAME%: "
if "%N%"=="" set "N=%DEF%"
set "L="
if "%N%"=="1" set "L=en"
if "%N%"=="2" set "L=it"
if "%N%"=="3" set "L=es"
if "%N%"=="4" set "L=fr"
if "%N%"=="5" set "L=de"
if "%N%"=="6" set "L=pt"
if not defined L goto language
call :text_%L%

:menu
cls
echo.
echo   %T_TITLE%
echo.
echo   1 = %T_TRY%
echo   2 = %T_ON%
echo   3 = %T_OFF%
echo   4 = %T_EXIT%
echo   5 = %T_LANG%
echo.
echo   %T_BACK%  %WORD%
echo   %T_HELP%
echo.
set "N="
set /p "N=  %T_ASK% "
if "%N%"=="1" goto try
if "%N%"=="2" goto turn_on
if "%N%"=="3" goto turn_off
if "%N%"=="4" goto quit
if "%N%"=="5" goto language
goto menu

:try
call :build
if errorlevel 1 goto error
start "" /wait "%EXE%" /try
if not "%errorlevel%"=="0" goto trouble
call :tidy
goto menu

:turn_on
call :build
if errorlevel 1 goto error
call :remove_old
reg add "%RUN%" /v FakeBrokenScreen /t REG_SZ /d "\"%EXE%\" /signin" /f >nul
if errorlevel 1 goto error
call :tidy
echo.
echo   %T_ON1%
echo   %T_ON2%
echo   %T_BACK%  %WORD%
echo.
echo   %T_KEY%
pause >nul
goto menu

:turn_off
call :remove_old
taskkill /f /im FakeBrokenScreen.exe >nul 2>nul
reg delete "%RUN%" /v FakeBrokenScreen /f >nul 2>nul
ping -n 2 127.0.0.1 >nul
if exist "%DIR%" rmdir /s /q "%DIR%"
echo.
echo   %T_OFF1%
echo.
echo   %T_KEY%
pause >nul
goto menu

:trouble
if exist "%DIR%\error.txt" type "%DIR%\error.txt"

:error
echo.
echo   %T_ERR%
echo.
echo   %T_KEY%
pause >nul

:quit
if defined OLDCP chcp %OLDCP:.=% >nul
endlocal
exit /b 0

rem --- if it is turned on, go back to waiting for the next sign-in; if not, leave nothing behind
:tidy
reg query "%RUN%" /v FakeBrokenScreen >nul 2>nul
if errorlevel 1 goto clean
start "" "%EXE%" /wait
exit /b 0
:clean
rmdir /s /q "%DIR%" >nul 2>nul
exit /b 0

rem --- builds the program from this same file
:build
if not exist "%CSC%" echo   %T_CSC%
if not exist "%CSC%" exit /b 1
taskkill /f /im FakeBrokenScreen.exe >nul 2>nul
if not errorlevel 1 ping -n 2 127.0.0.1 >nul
if not exist "%DIR%" mkdir "%DIR%"
"%CSC%" /nologo /codepage:65001 /optimize+ /target:winexe /out:"%EXE%" /r:System.dll /r:System.Drawing.dll /r:System.Windows.Forms.dll "%SELF%"
exit /b %errorlevel%

rem --- removes the first, Italian-only version if it is still installed
:remove_old
taskkill /f /im SchermoGuasto.exe >nul 2>nul
reg delete "%RUN%" /v SchermoGuasto /f >nul 2>nul
if exist "%LOCALAPPDATA%\SchermoGuasto" rmdir /s /q "%LOCALAPPDATA%\SchermoGuasto" >nul 2>nul
exit /b 0

:default
set "DEF=%~1"
set "DEFNAME=%~2"
exit /b 0

rem ============================================================================
rem  TRANSLATIONS
rem  To add a language: copy a block, translate it, then add it to :language above.
rem  WORD must also be in ExitWords, in the program below: letters A-Z only.
rem  Do not use ampersands, pipes, percent signs or angle brackets in the texts.
rem ============================================================================

:text_en
set "WORD=repair"
set "T_TITLE=FAKE BROKEN SCREEN"
set "T_TRY=Try it        lasts 45 seconds, then ends by itself"
set "T_ON=Turn on       the screen breaks every time you sign in to Windows"
set "T_OFF=Turn off      stops it and removes everything"
set "T_EXIT=Exit"
set "T_LANG=Language"
set "T_BACK=To bring the screen back, type (even if you cannot see the letters):"
set "T_HELP=Emergency exit: Ctrl+Alt+Del, then Task Manager."
set "T_ASK=Number, then Enter:"
set "T_ON1=It is on: a few seconds after your next sign-in, the screen breaks."
set "T_ON2=To see it now, press Win+L and sign in again."
set "T_OFF1=It is off: nothing is left on this PC except this file."
set "T_ERR=Something went wrong. Copy the lines above and report them on the GitHub page."
set "T_CSC=The Windows compiler is missing: .NET Framework 4 is required."
set "T_KEY=Press any key to continue."
exit /b 0

:text_it
set "WORD=ripara"
set "T_TITLE=SCHERMO GUASTO"
set "T_TRY=Prova         dura 45 secondi, poi si chiude da sola"
set "T_ON=Attiva        lo schermo si guasta ogni volta che entri in Windows"
set "T_OFF=Disattiva     spegne e cancella tutto"
set "T_EXIT=Esci"
set "T_LANG=Lingua"
set "T_BACK=Per far tornare normale lo schermo scrivi (anche se non vedi le lettere):"
set "T_HELP=Uscita di emergenza: Ctrl+Alt+Canc, poi Gestione attività."
set "T_ASK=Numero e Invio:"
set "T_ON1=Attivato: dal prossimo accesso lo schermo si guasta dopo qualche secondo."
set "T_ON2=Per vederlo subito premi Win+L e rientra."
set "T_OFF1=Disattivato: sul PC non resta nulla, a parte questo file."
set "T_ERR=Qualcosa non ha funzionato. Copia le righe qui sopra e segnalale sulla pagina GitHub."
set "T_CSC=Manca il compilatore di Windows: serve .NET Framework 4."
set "T_KEY=Premi un tasto per continuare."
exit /b 0

:text_es
set "WORD=repara"
set "T_TITLE=PANTALLA AVERIADA"
set "T_TRY=Probar        dura 45 segundos y termina sola"
set "T_ON=Activar       la pantalla se avería cada vez que inicias sesión"
set "T_OFF=Desactivar    lo detiene y lo borra todo"
set "T_EXIT=Salir"
set "T_LANG=Idioma"
set "T_BACK=Para recuperar la pantalla escribe (aunque no veas las letras):"
set "T_HELP=Salida de emergencia: Ctrl+Alt+Supr y luego Administrador de tareas."
set "T_ASK=Número e Intro:"
set "T_ON1=Activado: la próxima vez que inicies sesión, la pantalla se averiará en unos segundos."
set "T_ON2=Para verlo ahora, pulsa Win+L y vuelve a iniciar sesión."
set "T_OFF1=Desactivado: en el PC no queda nada, salvo este archivo."
set "T_ERR=Algo ha fallado. Copia las líneas de arriba e infórmanos en la página de GitHub."
set "T_CSC=Falta el compilador de Windows: se necesita .NET Framework 4."
set "T_KEY=Pulsa una tecla para continuar."
exit /b 0

:text_fr
set "WORD=repare"
set "T_TITLE=ÉCRAN EN PANNE"
set "T_TRY=Essayer       dure 45 secondes, puis s'arrête tout seul"
set "T_ON=Activer       l'écran tombe en panne à chaque ouverture de session"
set "T_OFF=Désactiver    arrête et supprime tout"
set "T_EXIT=Quitter"
set "T_LANG=Langue"
set "T_BACK=Pour rétablir l'écran, tapez (même sans voir les lettres) :"
set "T_HELP=Sortie de secours : Ctrl+Alt+Suppr, puis Gestionnaire des tâches."
set "T_ASK=Numéro, puis Entrée :"
set "T_ON1=Activé : quelques secondes après la prochaine ouverture de session, l'écran tombera en panne."
set "T_ON2=Pour le voir tout de suite, faites Win+L et rouvrez la session."
set "T_OFF1=Désactivé : il ne reste rien sur ce PC, à part ce fichier."
set "T_ERR=Un problème est survenu. Copiez les lignes ci-dessus et signalez-les sur la page GitHub."
set "T_CSC=Le compilateur de Windows est introuvable : .NET Framework 4 est nécessaire."
set "T_KEY=Appuyez sur une touche pour continuer."
exit /b 0

:text_de
set "WORD=repariere"
set "T_TITLE=KAPUTTER BILDSCHIRM"
set "T_TRY=Testen        dauert 45 Sekunden und endet dann von selbst"
set "T_ON=Einschalten   der Bildschirm geht bei jeder Anmeldung kaputt"
set "T_OFF=Ausschalten   beendet und entfernt alles"
set "T_EXIT=Beenden"
set "T_LANG=Sprache"
set "T_BACK=Um den Bildschirm zurückzuholen, tippen Sie (auch ohne die Buchstaben zu sehen):"
set "T_HELP=Notausgang: Strg+Alt+Entf, dann Task-Manager."
set "T_ASK=Nummer, dann Eingabetaste:"
set "T_ON1=Eingeschaltet: Wenige Sekunden nach der nächsten Anmeldung geht der Bildschirm kaputt."
set "T_ON2=Sofort ansehen: Win+L drücken und wieder anmelden."
set "T_OFF1=Ausgeschaltet: Auf dem PC bleibt nichts zurück, außer dieser Datei."
set "T_ERR=Etwas hat nicht geklappt. Kopieren Sie die Zeilen oben und melden Sie sie auf der GitHub-Seite."
set "T_CSC=Der Windows-Compiler fehlt: .NET Framework 4 wird benötigt."
set "T_KEY=Weiter mit einer beliebigen Taste."
exit /b 0

:text_pt
set "WORD=conserta"
set "T_TITLE=TELA QUEBRADA"
set "T_TRY=Testar        dura 45 segundos e termina sozinho"
set "T_ON=Ativar        a tela quebra toda vez que você entra no Windows"
set "T_OFF=Desativar     para e remove tudo"
set "T_EXIT=Sair"
set "T_LANG=Idioma"
set "T_BACK=Para a tela voltar ao normal, digite (mesmo sem ver as letras):"
set "T_HELP=Saída de emergência: Ctrl+Alt+Del e depois Gerenciador de Tarefas."
set "T_ASK=Número e Enter:"
set "T_ON1=Ativado: alguns segundos depois de você entrar de novo, a tela quebra."
set "T_ON2=Para ver agora, pressione Win+L e entre de novo."
set "T_OFF1=Desativado: não sobra nada no PC, além deste arquivo."
set "T_ERR=Algo deu errado. Copie as linhas acima e avise na página do GitHub."
set "T_CSC=Falta o compilador do Windows: é necessário o .NET Framework 4."
set "T_KEY=Pressione uma tecla para continuar."
exit /b 0
*/

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Win32;

namespace FakeBrokenScreen
{
    // ------------------------------------------------------------------ settings
    static class Settings
    {
        // Typing any of these words brings the screen back, whatever the language.
        // Upper case, letters A-Z only.
        public static readonly string[] ExitWords = { "REPAIR", "RIPARA", "REPARA", "REPARE", "REPARIERE", "CONSERTA" };

        // Seconds of normal desktop before the fault begins.
        public const int Delay = 3;

        // Length of the trial, in seconds.
        public const int TrialSeconds = 45;
    }

    // ------------------------------------------------------------------ start
    static class Program
    {
        [STAThread]
        static void Main(string[] args)
        {
            bool signIn = Array.IndexOf(args, "/signin") >= 0;   // started by Windows when the user signs in
            bool wait = Array.IndexOf(args, "/wait") >= 0;       // just turned on: wait for the next sign-in
            bool resident = signIn || wait;

            Native.EnableDpiAwareness();

            // If anything goes wrong the program ends, and the screen is back to normal.
            Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
            Application.ThreadException += delegate(object sender, ThreadExceptionEventArgs e)
            {
                try { System.IO.File.WriteAllText(AppDomain.CurrentDomain.BaseDirectory + "error.txt", e.Exception.ToString()); }
                catch (Exception) { }
                Environment.Exit(1);
            };

            if (!resident)
            {
                Application.Run(new Director(false, true));
                return;
            }

            bool first;
            using (Mutex single = new Mutex(true, "FakeBrokenScreen_resident", out first))
            {
                if (first) Application.Run(new Director(true, signIn));
            }
        }
    }

    // ------------------------------------------------------------------ decides when to break the screen and when to repair it
    sealed class Director : ApplicationContext
    {
        readonly bool resident;
        readonly System.Windows.Forms.Timer animation = new System.Windows.Forms.Timer();
        readonly System.Windows.Forms.Timer watch = new System.Windows.Forms.Timer();
        readonly Stopwatch clock = new Stopwatch();
        readonly List<GlitchWindow> windows = new List<GlitchWindow>();
        readonly KeyboardGuard keyboard = new KeyboardGuard();
        volatile bool signedIn;
        DateTime due = DateTime.MaxValue;
        int frames, taskManagers;

        public Director(bool resident, bool now)
        {
            this.resident = resident;
            animation.Interval = 80;
            animation.Tick += delegate { NextFrame(); };
            watch.Interval = 500;
            watch.Tick += delegate { Check(); };

            // After sleep or Win+L, Windows does not start programs again:
            // this event says that the user has just signed back in.
            if (resident) SystemEvents.SessionSwitch += SessionChanged;

            if (now) due = DateTime.UtcNow.AddSeconds(resident ? Settings.Delay : 0);
            watch.Start();
        }

        void SessionChanged(object sender, SessionSwitchEventArgs e)
        {
            if (e.Reason == SessionSwitchReason.SessionUnlock || e.Reason == SessionSwitchReason.ConsoleConnect)
                signedIn = true;
        }

        void Check()
        {
            if (signedIn)
            {
                signedIn = false;
                if (windows.Count == 0) due = DateTime.UtcNow.AddSeconds(Settings.Delay);
            }
            if (windows.Count > 0 || DateTime.UtcNow < due) return;
            if (resident && !Native.DesktopReady() && DateTime.UtcNow < due.AddSeconds(20)) return;
            due = DateTime.MaxValue;
            Break();
        }

        void Break()
        {
            Screen[] screens = Screen.AllScreens;
            Bitmap[] shots = new Bitmap[screens.Length];
            for (int i = 0; i < screens.Length; i++) shots[i] = Native.Capture(screens[i].Bounds);

            int seed = Environment.TickCount;
            for (int i = 0; i < screens.Length; i++)
                windows.Add(new GlitchWindow(screens[i].Bounds, new Glitch(shots[i], seed, i), keyboard));
            foreach (GlitchWindow w in windows) w.Show();
            StayOnTop();
            keyboard.Lock();
            taskManagers = Native.CountTaskManagers();

            clock.Reset();
            clock.Start();
            animation.Start();
        }

        void NextFrame()
        {
            double t = clock.Elapsed.TotalSeconds;
            bool over = keyboard.WordTyped || (!resident && t > Settings.TrialSeconds);
            if (++frames % 6 == 0)
            {
                // Emergency exit: opening Task Manager (from Ctrl+Alt+Del) brings the screen back.
                if (Native.CountTaskManagers() > taskManagers) over = true;
                else StayOnTop();
            }
            if (over)
            {
                Repair();
                return;
            }
            foreach (GlitchWindow w in windows) w.Advance(t);
        }

        void StayOnTop()
        {
            bool active = false;
            foreach (GlitchWindow w in windows)
            {
                Native.BringToTop(w.Handle, w.Place);
                if (Native.IsActive(w.Handle)) active = true;
            }
            if (!active && windows.Count > 0) windows[0].Activate();
        }

        void Repair()
        {
            animation.Stop();
            keyboard.Unlock();
            foreach (GlitchWindow w in windows) w.Dismiss();
            windows.Clear();
            GC.Collect();
            if (!resident) ExitThread();
        }
    }

    // ------------------------------------------------------------------ one window for each monitor
    sealed class GlitchWindow : Form
    {
        public readonly Rectangle Place;
        readonly Glitch glitch;
        readonly KeyboardGuard keyboard;
        Cursor broken;
        bool dismissed;

        public GlitchWindow(Rectangle place, Glitch glitch, KeyboardGuard keyboard)
        {
            Place = place;
            this.glitch = glitch;
            this.keyboard = keyboard;
            AutoScaleMode = AutoScaleMode.None;
            FormBorderStyle = FormBorderStyle.None;
            StartPosition = FormStartPosition.Manual;
            ShowInTaskbar = false;
            TopMost = true;
            KeyPreview = true;
            BackColor = Color.Black;
            Bounds = place;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint |
                     ControlStyles.Opaque | ControlStyles.OptimizedDoubleBuffer, true);
        }

        protected override CreateParams CreateParams
        {
            get
            {
                CreateParams p = base.CreateParams;
                p.ExStyle |= 0x80;      // hidden from Alt+Tab
                return p;
            }
        }

        public void Advance(double t)
        {
            glitch.Advance(t);
            if (broken == null && glitch.PointerBroken)
            {
                broken = glitch.CreatePointer();
                Cursor = broken;
            }
            Invalidate();
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            glitch.Paint(e.Graphics);
        }

        // Only needed if the keyboard guard could not start.
        protected override void OnKeyDown(KeyEventArgs e)
        {
            keyboard.Read((int)e.KeyCode);
            e.Handled = true;
        }

        // Alt+F4 does not close it; shutting Windows down does.
        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            if (!dismissed && e.CloseReason == CloseReason.UserClosing) e.Cancel = true;
        }

        public void Dismiss()
        {
            dismissed = true;
            Close();
            Dispose();
            glitch.Dispose();
        }
    }

    // ------------------------------------------------------------------ ignores the keyboard, except for the exit words
    //
    // Works only while the screen is "broken", and remembers only the last few letters.
    // It runs on its own thread, so it answers at once even while the screen is being drawn.
    // Ctrl+Alt+Del cannot be blocked: it always works.
    sealed class KeyboardGuard
    {
        readonly Native.KeyHandler handler;
        Thread thread;
        IntPtr hook = IntPtr.Zero;
        volatile bool locked, found;
        string typed = "";

        public bool WordTyped { get { return found; } }

        public KeyboardGuard()
        {
            handler = OnKey;
        }

        public void Lock()
        {
            if (thread != null) thread.Join(2000);
            typed = "";
            found = false;
            locked = true;
            thread = new Thread(Listen);
            thread.IsBackground = true;
            thread.SetApartmentState(ApartmentState.STA);
            thread.Start();
        }

        public void Unlock()
        {
            locked = false;
        }

        void Listen()
        {
            hook = Native.SetWindowsHookEx(13, handler, Native.GetModuleHandle(null), 0);
            using (System.Windows.Forms.Timer end = new System.Windows.Forms.Timer())
            {
                end.Interval = 100;
                end.Tick += delegate { if (!locked) Application.ExitThread(); };
                end.Start();
                Application.Run();
            }
            if (hook != IntPtr.Zero) Native.UnhookWindowsHookEx(hook);
            hook = IntPtr.Zero;
        }

        IntPtr OnKey(int code, IntPtr message, IntPtr data)
        {
            if (code >= 0 && locked)
            {
                int m = message.ToInt32();
                if (m == 0x100 || m == 0x104)       // key down (key up is let through)
                {
                    Read(Marshal.ReadInt32(data));
                    return (IntPtr)1;
                }
            }
            return Native.CallNextHookEx(hook, code, message, data);
        }

        public void Read(int key)
        {
            if (key < 'A' || key > 'Z') return;
            typed += (char)key;
            if (typed.Length > 24) typed = typed.Substring(typed.Length - 12);
            foreach (string word in Settings.ExitWords)
                if (typed.EndsWith(word, StringComparison.Ordinal)) found = true;
        }
    }

    // ------------------------------------------------------------------ the fault itself
    //
    // Safety rule: large areas change about twice a second at most, to stay well away from
    // the three flashes a second that can trigger photosensitive seizures.
    sealed class Glitch : IDisposable
    {
        sealed class Run { public Rectangle To; public Point From; public int Kind; public int Pattern; }
        sealed class Patch { public readonly List<Run> Runs = new List<Run>(); public double Born; }
        sealed class Band { public int Y, H, Shift; public bool Wrong; }
        sealed class Line { public int X, W; public Color Ink; public double Born; }

        const double FirstBlackout = 6.2;

        readonly int W, H;
        readonly float scale;               // 1 on a screen 1080 pixels high
        readonly int cell;
        readonly Rectangle all;
        readonly Random random, blackoutRandom;
        readonly Bitmap shot;               // the desktop as it was
        readonly Bitmap wrong;              // the same picture with its colours scrambled
        readonly Bitmap canvas;             // what is on the screen now
        readonly Bitmap noise;
        readonly Bitmap[] tiles;
        readonly TextureBrush[] patterns;
        readonly Graphics g;

        readonly List<Patch> patches = new List<Patch>();
        readonly List<Band> bands = new List<Band>();
        readonly List<Line> lines = new List<Line>();
        readonly List<Line> barcode = new List<Line>();
        Rectangle slanted, tint1, tint2, dots1, dots2, snow;
        int slant, shake;
        bool black, failed;
        double now, nextStep, nextBlackout = FirstBlackout, blackoutEnd;

        public bool PointerBroken { get { return now > 2.2; } }

        public Glitch(Bitmap picture, int seed, int monitor)
        {
            W = picture.Width;
            H = picture.Height;
            scale = Math.Max(0.6f, H / 1080f);
            cell = Math.Max(16, (int)Math.Round(32 * scale));
            all = new Rectangle(0, 0, W, H);
            random = new Random(seed + 7919 * monitor);
            blackoutRandom = new Random(seed);      // the same on every monitor: they go black together

            shot = new Bitmap(W, H, PixelFormat.Format32bppPArgb);
            wrong = new Bitmap(W, H, PixelFormat.Format32bppPArgb);
            Develop(picture);
            picture.Dispose();

            canvas = new Bitmap(W, H, PixelFormat.Format32bppPArgb);
            g = Graphics.FromImage(canvas);
            Fast(g);
            noise = CreateNoise();
            tiles = CreateTiles();
            patterns = new TextureBrush[tiles.Length];
            for (int i = 0; i < tiles.Length; i++) patterns[i] = new TextureBrush(tiles[i], WrapMode.Tile);

            CreateLines();
            for (int i = 0; i < 9; i++)
            {
                Patch p = new Patch();
                p.Born = i < 5 ? 3.0 + 0.6 * i : FirstBlackout;
                Corrupt(p);
                patches.Add(p);
            }
            Shuffle();
            Compose();
        }

        static void Fast(Graphics d)
        {
            d.InterpolationMode = InterpolationMode.NearestNeighbor;
            d.PixelOffsetMode = PixelOffsetMode.Half;
            d.SmoothingMode = SmoothingMode.None;
        }

        int S(double v) { return Math.Max(1, (int)Math.Round(v * scale)); }

        // ---- timeline: 0-2 s normal, then lines and patches, black at 6 s, then full failure

        public void Advance(double t)
        {
            now = t;
            if (black && t >= blackoutEnd)
            {
                black = false;
                failed = true;
                Shuffle();
                Compose();
                nextStep = t + 0.6;
            }
            else if (!black && t >= nextBlackout)
            {
                black = true;
                blackoutEnd = t + 0.8 + blackoutRandom.NextDouble() * 1.0;
                nextBlackout = blackoutEnd + 13 + blackoutRandom.NextDouble() * 14;
            }
            else if (!black && t >= nextStep)
            {
                Worsen();
                Compose();
                nextStep = t + 0.45 + random.NextDouble() * 0.45;
            }
        }

        // Small change: one or two areas, the rest stays still.
        void Worsen()
        {
            shake = random.NextDouble() < 0.3 ? random.Next(-S(9), S(9) + 1) : 0;
            Corrupt(patches[random.Next(patches.Count)]);
            if (failed && random.NextDouble() < 0.6) Corrupt(patches[random.Next(patches.Count)]);
            if (bands.Count > 0) Move(bands[random.Next(bands.Count)]);
        }

        // Big change: only after the screen has been black.
        void Shuffle()
        {
            foreach (Patch p in patches) Corrupt(p);
            bands.Clear();
            for (int i = 0; i < 7; i++)
            {
                Band b = new Band();
                Move(b);
                bands.Add(b);
            }
            slanted = new Rectangle(0, random.Next(H * 35 / 100, H * 66 / 100), W, H * random.Next(16, 25) / 100);
            slant = (random.Next(2) == 0 ? -1 : 1) * S(random.Next(5, 9));
            tint1 = new Rectangle(0, 0, W * random.Next(26, 44) / 100, H);
            tint2 = new Rectangle(W * random.Next(52, 66) / 100, 0, W, H);
            dots1 = Area(20, 34, 26, 48);
            dots2 = Area(16, 30, 18, 34);
            snow = new Rectangle(0, random.Next(H * 5 / 100, H * 30 / 100), W, S(random.Next(26, 52)));
        }

        Rectangle Area(int minW, int maxW, int minH, int maxH)
        {
            int w = W * random.Next(minW, maxW) / 100 / cell * cell;
            int h = H * random.Next(minH, maxH) / 100 / cell * cell;
            return new Rectangle(random.Next(0, (W - w) / cell) * cell, random.Next(0, (H - h) / cell) * cell, w, h);
        }

        // ---- damaged areas

        // A patch is a group of rows of small squares taken from another part of the screen.
        void Corrupt(Patch p)
        {
            p.Runs.Clear();
            int rows = random.Next(3, 11), length = random.Next(5, 16);
            int x = random.Next(-2, W / cell - 4), y = random.Next(0, H / cell - 2);
            int jumpX = random.Next(-W / 2, W / 2), jumpY = random.Next(-H / 2, H / 2);
            int kind = random.Next(4), pattern = random.Next(patterns.Length);
            for (int i = 0; i < rows; i++)
            {
                if (random.NextDouble() < 0.12) continue;
                int n = Math.Max(2, length + random.Next(-4, 5));
                Rectangle r = new Rectangle((x + random.Next(-2, 3)) * cell, (y + i) * cell, n * cell, cell);
                r.Intersect(all);
                if (r.Width <= 0 || r.Height <= 0) continue;
                Run run = new Run();
                run.To = r;
                run.From = new Point(Clamp(r.X + jumpX, W - r.Width), Clamp(r.Y + jumpY, H - r.Height));
                run.Kind = random.NextDouble() < 0.2 ? random.Next(4) : kind;
                run.Pattern = pattern;
                p.Runs.Add(run);
            }
        }

        void Move(Band b)
        {
            b.Y = random.Next(0, H);
            b.H = S(random.Next(5, 58));
            b.Shift = (random.Next(2) == 0 ? -1 : 1) * S(random.Next(14, 190));
            b.Wrong = random.NextDouble() < 0.4;
        }

        static int Clamp(int v, int max) { return Math.Max(0, Math.Min(v, max)); }

        // Fixed vertical lines, plus a dense area that looks like a barcode.
        void CreateLines()
        {
            Color[] inks = {
                Color.FromArgb(255, 0, 214), Color.FromArgb(0, 255, 98), Color.FromArgb(0, 232, 255),
                Color.FromArgb(255, 255, 255), Color.FromArgb(70, 60, 255), Color.FromArgb(0, 0, 0),
                Color.FromArgb(255, 230, 0)
            };
            for (int i = 0; i < 11; i++)
            {
                Line l = new Line();
                l.X = random.Next(0, W);
                l.W = S(random.Next(1, 4));
                l.Ink = inks[random.Next(inks.Length)];
                l.Born = 1.8 + 0.4 * i;
                lines.Add(l);
            }
            int x = W * random.Next(12, 76) / 100, end = x + W * random.Next(7, 12) / 100;
            while (x < end)
            {
                Line l = new Line();
                l.X = x;
                l.W = S(random.Next(1, 7));
                l.Ink = Color.FromArgb(random.Next(150, 256), inks[random.Next(inks.Length)]);
                l.Born = 5.0;
                barcode.Add(l);
                x += l.W + S(random.Next(0, 8));
            }
        }

        // ---- composition: redone only when something changes

        void Compose()
        {
            g.CompositingMode = CompositingMode.SourceCopy;
            g.DrawImage(shot, all, 0, 0, W, H, GraphicsUnit.Pixel);

            if (failed)
            {
                int step = S(3);
                for (int y = slanted.Top, i = 0; y < slanted.Bottom && y < H; y += step, i++)
                    Slide(shot, y, step, i * slant);
            }
            foreach (Patch p in patches)
            {
                if (now < p.Born) continue;
                foreach (Run r in p.Runs)
                {
                    if (r.Kind == 3) g.FillRectangle(Brushes.Black, r.To);
                    else g.DrawImage(r.Kind == 0 ? shot : wrong, r.To, r.From.X, r.From.Y, r.To.Width, r.To.Height, GraphicsUnit.Pixel);
                }
            }
            if (failed) foreach (Band b in bands) Slide(b.Wrong ? wrong : shot, b.Y, b.H, b.Shift);
            else if (shake != 0) Slide(shot, bands[0].Y, bands[0].H, bands[0].Shift);

            g.CompositingMode = CompositingMode.SourceOver;
            foreach (Patch p in patches)
            {
                if (now < p.Born) continue;
                foreach (Run r in p.Runs)
                    if (r.Kind >= 2) g.FillRectangle(patterns[r.Pattern], r.To);
            }
            if (failed)
            {
                using (Brush b = new SolidBrush(Color.FromArgb(58, 214, 0, 190))) g.FillRectangle(b, tint1);
                using (Brush b = new SolidBrush(Color.FromArgb(40, 0, 220, 120))) g.FillRectangle(b, tint2);
                g.FillRectangle(patterns[0], dots1);
                g.FillRectangle(patterns[1], dots2);
            }
            foreach (Line l in barcode) Draw(l);
            foreach (Line l in lines) Draw(l);
        }

        void Draw(Line l)
        {
            if (now < l.Born) return;
            using (Brush b = new SolidBrush(l.Ink)) g.FillRectangle(b, l.X, 0, l.W, H);
        }

        // A horizontal strip moved sideways: what leaves one edge comes back from the other.
        void Slide(Bitmap from, int y, int h, int shift)
        {
            h = Math.Min(h, H - y);
            if (h <= 0) return;
            shift = ((shift % W) + W) % W;
            g.DrawImage(from, new Rectangle(shift, y, W - shift, h), 0, y, W - shift, h, GraphicsUnit.Pixel);
            if (shift > 0) g.DrawImage(from, new Rectangle(0, y, shift, h), W - shift, y, shift, h, GraphicsUnit.Pixel);
        }

        // ---- every frame

        public void Paint(Graphics d)
        {
            if (black)
            {
                d.Clear(Color.Black);
                return;
            }
            Fast(d);
            d.CompositingMode = CompositingMode.SourceCopy;
            d.DrawImage(canvas, all, 0, 0, W, H, GraphicsUnit.Pixel);
            if (shake != 0)
            {
                int gap = shake > 0 ? 0 : W + shake, width = Math.Abs(shake);
                d.DrawImage(canvas, new Rectangle(shake, 0, W, H), 0, 0, W, H, GraphicsUnit.Pixel);
                d.FillRectangle(Brushes.Black, gap, 0, width, H);
            }
            if (!failed) return;

            // fine-grained static: always moving, but only in a thin strip
            for (int x = 0; x < W; x += noise.Width)
                d.DrawImage(noise, new Rectangle(x, snow.Y, noise.Width, snow.Height),
                            0, random.Next(0, noise.Height - snow.Height), noise.Width, snow.Height, GraphicsUnit.Pixel);
            for (int i = 0; i < 3; i++)
            {
                int y = random.Next(0, H), h = S(random.Next(1, 3));
                d.DrawImage(wrong, new Rectangle(0, y, W, h), random.Next(-W / 3, W / 3), y, W, h, GraphicsUnit.Pixel);
            }
        }

        // ---- raw material

        void Develop(Bitmap picture)
        {
            int n = W * H;
            int[] p = new int[n];
            BitmapData data = picture.LockBits(all, ImageLockMode.ReadOnly, PixelFormat.Format32bppRgb);
            Marshal.Copy(data.Scan0, p, 0, n);
            picture.UnlockBits(data);

            for (int i = 0; i < n; i++) p[i] |= unchecked((int)0xFF000000);
            Write(shot, p);

            for (int i = 0; i < n; i++)
            {
                int r = (p[i] >> 16) & 255, v = (p[i] >> 8) & 255, b = p[i] & 255;
                int r2 = v & 0xE0 | 0x0C, v2 = (b ^ 0x38) & 0xC0 | 0x18, b2 = r & 0xE0 | 0x1C;
                p[i] = unchecked((int)0xFF000000) | r2 << 16 | v2 << 8 | b2;
            }
            Write(wrong, p);
        }

        void Write(Bitmap target, int[] p)
        {
            BitmapData data = target.LockBits(all, ImageLockMode.WriteOnly, PixelFormat.Format32bppPArgb);
            Marshal.Copy(p, 0, data.Scan0, p.Length);
            target.UnlockBits(data);
        }

        Bitmap CreateNoise()
        {
            int w = 1024, h = S(200), grain = Math.Max(1, (int)Math.Round(scale));
            int[] p = new int[w * h];
            for (int y = 0; y < h; y += grain)
                for (int x = 0; x < w; x += grain)
                {
                    int v = random.Next(20, 235);
                    int c = unchecked((int)0xFF000000) | v << 16 | v << 8 | v;
                    if (random.Next(9) == 0) c = unchecked((int)0xFF000000) | random.Next(256) << 16 | random.Next(256) << 8 | random.Next(256);
                    for (int j = y; j < y + grain && j < h; j++)
                        for (int i = x; i < x + grain && i < w; i++) p[j * w + i] = c;
                }
            Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppPArgb);
            BitmapData data = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppPArgb);
            Marshal.Copy(p, 0, data.Scan0, p.Length);
            b.UnlockBits(data);
            return b;
        }

        // Small coloured dashes at regular intervals: the classic sign of failing video memory.
        Bitmap[] CreateTiles()
        {
            Bitmap[] t = new Bitmap[4];
            for (int i = 0; i < t.Length; i++)
            {
                t[i] = new Bitmap(cell * 2, cell, PixelFormat.Format32bppPArgb);
                using (Graphics q = Graphics.FromImage(t[i]))
                {
                    Fast(q);
                    q.Clear(Color.Transparent);
                    int u = Math.Max(2, cell / 8);
                    if (i == 0)
                    {
                        q.FillRectangle(Brushes.Magenta, 0, 0, u * 2, u / 2 + 1);
                        q.FillRectangle(Brushes.Lime, u * 8, u * 2, u * 2, u / 2 + 1);
                        q.FillRectangle(Brushes.Magenta, u * 4, u * 4, u * 2, u / 2 + 1);
                        q.FillRectangle(Brushes.Lime, u * 12, u * 6, u * 2, u / 2 + 1);
                    }
                    else if (i == 1)
                    {
                        for (int x = 0; x < 16; x += 4)
                        {
                            q.FillRectangle(Brushes.Cyan, x * u, 0, u / 2 + 1, u * 2);
                            q.FillRectangle(Brushes.Black, x * u + u * 2, u * 4, u / 2 + 1, u * 3);
                        }
                    }
                    else if (i == 2)
                    {
                        using (Brush b = new SolidBrush(Color.FromArgb(170, 0, 0, 0)))
                            for (int x = 0; x < 16; x += 2) q.FillRectangle(b, x * u, 0, u, cell);
                        q.FillRectangle(Brushes.Yellow, u * 3, u, u, u * 2);
                        q.FillRectangle(Brushes.DeepPink, u * 11, u * 5, u, u * 2);
                    }
                    else
                    {
                        using (Brush b = new SolidBrush(Color.FromArgb(150, 60, 0, 200)))
                            for (int y = 0; y < 8; y += 2)
                                for (int x = (y / 2) % 2 * 2; x < 16; x += 4) q.FillRectangle(b, x * u, y * u, u * 2, u * 2);
                        q.FillRectangle(Brushes.White, u * 6, u * 3, u * 3, u / 2 + 1);
                    }
                }
            }
            return t;
        }

        // The mouse pointer breaks too: it becomes a square of static that still follows the hand.
        public Cursor CreatePointer()
        {
            int side = S(32), u = Math.Max(2, side / 8);
            using (Bitmap b = new Bitmap(side, side, PixelFormat.Format32bppArgb))
            {
                Color[] inks = { Color.Magenta, Color.Lime, Color.Black, Color.White, Color.Cyan, Color.FromArgb(40, 40, 60) };
                using (Graphics q = Graphics.FromImage(b))
                {
                    q.Clear(Color.Transparent);
                    for (int y = 0; y < side; y += u)
                        for (int x = 0; x < side; x += u)
                            if (random.Next(5) > 0)
                                using (Brush s = new SolidBrush(inks[random.Next(inks.Length)])) q.FillRectangle(s, x, y, u, u);
                }
                return new Cursor(b.GetHicon());
            }
        }

        public void Dispose()
        {
            g.Dispose();
            foreach (TextureBrush p in patterns) p.Dispose();
            foreach (Bitmap t in tiles) t.Dispose();
            shot.Dispose();
            wrong.Dispose();
            canvas.Dispose();
            noise.Dispose();
        }
    }

    // ------------------------------------------------------------------ calls to Windows
    static class Native
    {
        public delegate IntPtr KeyHandler(int code, IntPtr message, IntPtr data);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern IntPtr SetWindowsHookEx(int type, KeyHandler handler, IntPtr module, uint thread);
        [DllImport("user32.dll")]
        public static extern bool UnhookWindowsHookEx(IntPtr hook);
        [DllImport("user32.dll")]
        public static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr message, IntPtr data);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
        public static extern IntPtr GetModuleHandle(string name);
        [DllImport("user32.dll")]
        static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")]
        static extern IntPtr GetShellWindow();
        [DllImport("user32.dll")]
        static extern bool SetWindowPos(IntPtr window, IntPtr after, int x, int y, int w, int h, uint flags);
        [DllImport("user32.dll")]
        static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")]
        static extern bool SetProcessDpiAwarenessContext(IntPtr context);

        // Without this, with the display at 125% or 150%, the picture of the desktop would be cropped.
        public static void EnableDpiAwareness()
        {
            try { if (SetProcessDpiAwarenessContext(new IntPtr(-4))) return; }
            catch (EntryPointNotFoundException) { }
            SetProcessDPIAware();
        }

        public static bool DesktopReady() { return GetShellWindow() != IntPtr.Zero; }

        public static bool IsActive(IntPtr window) { return GetForegroundWindow() == window; }

        // Always on top, without taking the focus.
        public static void BringToTop(IntPtr window, Rectangle r)
        {
            SetWindowPos(window, new IntPtr(-1), r.X, r.Y, r.Width, r.Height, 0x0050);
        }

        public static int CountTaskManagers()
        {
            Process[] found = Process.GetProcessesByName("Taskmgr");
            foreach (Process p in found) p.Dispose();
            return found.Length;
        }

        public static Bitmap Capture(Rectangle r)
        {
            Bitmap b = new Bitmap(r.Width, r.Height, PixelFormat.Format32bppRgb);
            using (Graphics d = Graphics.FromImage(b))
            {
                try { d.CopyFromScreen(r.Location, Point.Empty, r.Size); }
                catch (Exception) { d.Clear(Color.FromArgb(24, 48, 92)); }
            }
            return b;
        }
    }
}
