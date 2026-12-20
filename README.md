# Far Cry 5 · AV Mods

Deset volitelných balíčků pro PC. Pro stažení se přihlas na GitHub účtem, který má přístup k repozitáři. Klikni na **Code → Download ZIP** a archiv rozbal. Jednotlivé mody najdeš také ve složce [packages](packages).

## První spuštění a aktualizace na Windows

1. Připrav si nainstalovaný Far Cry 5. Ukonči hru i Mod Installer a před instalací zálohuj pozice.
2. V rozbaleném ZIPu spusť dvojklikem **AV-FC5.cmd**. Při prvním spuštění potřebuješ internet. Skript stáhne [oficiální Mod Installer](https://downloads.fcmodding.com/all/mod-installer/), ověří SHA-256 a připraví deset balíčků v `%LOCALAPPDATA%\AV-FC5\FCModInstaller`. Autor nepovoluje nahrání programu na jiné weby.
3. V otevřeném instalátoru podle potřeby vyber `FarCry5.exe`, zaškrtni požadované mody v kategorii **AV** a potvrď instalaci. Příprava sama hru nemění.
4. **Pro aktualizaci** stáhni [nový ZIP z main](https://github.com/TheBeckeros/FC5-AV-Mods/archive/refs/heads/main.zip) a rozbal ho do nové složky, případně použij `git pull --ff-only` ve svém klonu. Spusť znovu **AV-FC5.cmd** a proveď instalaci v launcheru. Změněné balíčky se před přepsáním zálohují do `%LOCALAPPDATA%\AV-FC5\Backups`. Profil a další mody v této instalaci zůstávají zachované.

Spouštěč používá vlastní složku. Pokud už používáš jinou instalaci Mod Installeru a chceš její nastavení, postupuj ručně. Pro hraní ve čtyřech je zvlášť potřeba [CoopUnlock](https://github.com/zooloo-01/FarCry5-CoopUnlock). Pro samotných deset modů ho nepotřebuješ.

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

V rozbalené složce otevři PowerShell a spusť

```powershell
Get-Content .\SHA256SUMS | ForEach-Object {
    $hash, $file = $_ -split '  ', 2
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256 -ErrorAction Stop).Hash -ne $hash) { throw "Neshoda u $file" }
    Write-Output "OK  $file"
}
```

Očekávej deset řádků s OK. [Pokyny pro agenta](AGENTS.md) popisují bezpečnou přípravu instalace.
