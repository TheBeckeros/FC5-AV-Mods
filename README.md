# Far Cry 5 · AV Mods

[**Stáhnout AV Launcher pro Windows**](https://github.com/TheBeckeros/FC5-AV-Mods/releases/latest/download/AV-FC5-Launcher.zip)

**10 modů** · [Výběr modů](#co-zapnout) · [Ruční instalace](#ruční-instalace) · [Balíčky A3](packages) · [Kontrolní součty](SHA256SUMS)

## Jak začít

1. Rozbal celý ZIP a spusť **AV-FC5.cmd**. Nepotřebuješ účet ani Git. Starý launcher stačí vyměnit jednou.
2. Launcher připraví [oficiální Mod Installer](https://downloads.fcmodding.com/all/mod-installer/) v `%LOCALAPPDATA%\AV-FC5\FCModInstaller`. Existující instalaci v této složce zachová. Pro jinou instalaci použij **Změnit složku**, vyber `FC5ModInstaller.exe` a klikni na **Aktualizovat nyní**.
3. Po stažení změn vyber **Spustit Mod Installer**. Při prvním spuštění najdi `FarCry5.exe`. Domluv se s hostitelem na výběru modů, zaškrtni je v kategorii **AV** a klikni na **Instalovat**. Před instalací zálohuj pozice a ukonči hru. Hru pak spusť přes Steam.
4. Pro čtyři hráče je zvlášť potřeba [CoopUnlock](https://github.com/zooloo-01/FarCry5-CoopUnlock). Launcher nekopíruje osobní profil hostitele ani nastavení modů.

## Kontrola a aktualizace

- **Obnovit seznam** jen porovná místní balíčky s větví main. **Aktualizovat nyní** stáhne chybějící a změněné balíčky. Při otevřené hře nebo instalátoru se zápis zablokuje.
- Kontrola a automatické aktualizace při spuštění jsou ve výchozím stavu zapnuté. Nastavení se ukládá do `%LOCALAPPDATA%\AV-FC5\launcher.json`. Při výpadku internetu můžeš otevřít už připravený instalátor.
- **Aktuální** označuje soubor v instalátoru. Změny do hry přenese až **Instalovat**. Nové mody se automaticky nezaškrtnou.
- Launcher ověřuje SHA-256 podle seznamu ze stejného commitu. Staré verze zálohuje v `Backups` vedle `FC5ModInstaller.exe`. Ostatní soubory nemaže. Automaticky aktualizuje jen balíčky A3. Novou verzi samotného launcheru stáhneš odkazem nahoře.

## Ruční instalace

1. Ukonči Far Cry 5. Zálohuj uložené pozice, profil instalátoru a původní balíčky.
2. Připrav si [Far Cry Mod Installer](https://downloads.fcmodding.com/all/mod-installer/) pro FC5. Do jeho složky `ModifiedFilesFC5` zkopíruj vybrané soubory `.a3` z `packages`. Samotné soubory A3 nerozbaluj.
3. Spusť `FC5ModInstaller.exe`, vyber Far Cry 5 a v kategorii **AV** zaškrtni požadované mody. Zkontroluj volby a spusť instalaci. Po dokončení spusť hru.
4. Pro změnu výběru hru ukonči, uprav zaškrtnutí a znovu proveď instalaci. U rozehrané kampaně dodrž upozornění pro Skip Intro.

## Co zapnout

| Balíček | Účinek a omezení |
|---|---|
| AV Ammo Reserve 2x | Zdvojnásobí rezervu včetně speciální munice, šípů, raket, paliva a bonusů z perků. Puška 120 → 240, s perkem 270 → 540. Zásobníky a vrhací předměty zůstávají stejné. Nekombinuj s Amount of Ammo. |
| AV Auto Supplies | Experimentální. Po rozpoznání nákupu podle ceny a změny inventáře doplňuje 13 druhů speciální munice, 8 vrhacích předmětů, lékárničky a vestu. Může utratit všechny herní dolary. Účtuje plnou cenu balení i při částečném doplnění. Slevy mohou nákup skrýt, souběžné změny ho mohou napodobit. Před testem zálohuj pozici. Ve hře a v kooperaci neověřeno. |
| AV Encounters Plus | Pouze pro hostitele kampaně. Násobí rozpoznané skupiny nepřátel. Posádkám za jízdy nepřidává pěšáky. Při 1× je vypnutý. |
| AV Multiplicator V3 | Přidává kopie označených pěšáků a Angels mezi 10 a 100 m jednorázově. Při 10× přidá devět kopií. Vysoké hodnoty mohou způsobit záseky. |
| AV Flamethrower 4x | Mění velikost plamene z 12,5 na 50 včetně NPC. Skutečný dosah zapálení zatím není změřený. Nekombinuj s FlamerRange. |
| AV Mounted Weapons | Hráčovy M60 a M2 na pickupech 2CAB a 4CAB mají 1 200 ran/min bez přehřívání. Experimentální. |
| AV Road Speed | Nabízí různé režimy výkonu a jízdních vlastností včetně vozidel NPC. Nekombinuj s FC5 Vehicles Speed. |
| AV Shotgun Spread | Snižuje základní rozptyl 28 variant brokovnic o 60 % včetně NPC. |
| AV Skip Intro | Pro novou hru. Začneš v Dutchově bunkru. **Nech zapnuté až do konce kampaně**, jinak se může opakovat úvod. Původní Skip Intro Missions vytvořil ArmanIII. Obě verze nekombinuj. |
| AV Weapons | AR-CL hráče má 30 nebo 40 ran podle zásobníku. Nekombinuj s E3 AR-CL Ammo Amount. |

Pro první zkoušku násobení doporučujeme zapnout jen jeden násobič na 2×. Při souběhu se účinky mohou překrývat. Synchronizace všech kombinací v kooperaci není ověřená. ZIP neobsahuje osobní profil ani nastavení násobků.

## Kontrola stažených souborů

Pro ruční kontrolu stáhni celý [zdrojový ZIP](https://github.com/TheBeckeros/FC5-AV-Mods/archive/refs/heads/main.zip). V rozbalené složce otevři PowerShell a spusť

```powershell
Get-Content .\SHA256SUMS | ForEach-Object {
    $hash, $file = $_ -split '  ', 2
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256 -ErrorAction Stop).Hash -ne $hash) { throw "Neshoda u $file" }
    Write-Output "OK  $file"
}
```

Očekávej deset řádků s OK. [Pokyny pro agenta](AGENTS.md) popisují bezpečnou přípravu instalace.
