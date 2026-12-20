# Pokyny pro agenta

Tento repozitář obsahuje hotové balíčky Far Cry 5 pro Windows. Přečti README.md a zjisti, zda uživatel hostuje kampaň nebo se připojuje. Komunikuj v jeho jazyce.

## Příprava a instalace

Na novém PC použij `AV-FC5.cmd` nebo pro přípravu bez spuštění okna `powershell.exe -NoProfile -File .\setup.ps1 -NoLaunch`. Při aktualizaci nejprve stáhni čerstvý ZIP nebo použij `git pull --ff-only`. Zkontroluj existující instalace, aby uživatel nepřišel o svůj výběr. Při změně kontrolního součtu launcheru ověř novou verzi u autora.

1. Porovnej deset souborů A3 v packages se SHA256SUMS podle README. Při neshodě zastav kopírování a zjisti příčinu.
2. Najdi skutečnou složku FC5ModInstaller.exe a vedle ní ModifiedFilesFC5. Zkontroluj SettingsFC5.xml, poslední log instalátoru a ModInstallerInstalled.bin v kořeni hry. Uložený výběr se může lišit od instalace.
3. Před přepsáním souborů ověř, že hra i instalátor jsou ukončené. Zálohuj dotčené balíčky, profil a před instalací také pozice a dotčená herní data mimo repozitář. Nemaž další mody ani nepřepisuj osobní volby bez zadání.
4. Zkopíruj vybrané A3 přímo do ModifiedFilesFC5 a ověř shodu SHA-256. Příprava nabídky končí tímto krokem. Instalaci do hry proveď jen na žádost uživatele.
5. Dodrž omezení v README. Encounters Plus patří hostiteli. U rozehrané kampaně zachovej stav Skip Intro. U násobičů upozorni na možné překrytí a výkon. Po instalaci ověř poslední log a seznam skutečně nainstalovaných modů.
6. V předání odděl kopírování, instalaci, test ve hře a ověření kooperace. Uveď, které kroky byly provedeny a kde je záloha.

## Aktualizace distribuce

Sdílej jen deset názvů uvedených v README. Při změně seznamu uprav i povolené soubory v `.gitignore`. Používej výslovný seznam souborů. Nepřenášej celý pracovní adresář, osobní profil, logy, zálohy ani herní pozice. Ověř čitelnost archivů a jejich popisy, aktualizuj SHA256SUMS a zkontroluj seznam připravených souborů před commitem. Neměň viditelnost veřejného repozitáře. Zachovej původní autorství. Do ZIPu launcheru patří pouze AV-FC5.cmd, launcher.ps1, updates.ps1 a setup.ps1.
