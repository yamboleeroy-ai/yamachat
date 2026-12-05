# Přidávání aplikací do YamaPortalu

Tato pravidla platí pro každou novou aplikaci a změnu existujícího propojení.

1. Přidej položku do existujícího katalogu Portalu. Uveď název, podporované platformy, vlastníka služby, skutečný zdroj verze a vydané soubory. Ověř otevření aplikace i stažení na uvedených platformách.
2. Zapiš aplikaci také do přehledu Yama Control Center. U každé funkce uveď zdroj dat a rozsah správy. Rozlišuj záznam v katalogu, dostupné administrační rozhraní a aktuální provozní stav. Výpadek nebo chybějící údaj zobraz jako nedostupný. Nulu zobraz jen při ověřené prázdné odpovědi. U výpisů uváděj limit a časové období.
3. Popiš, kdo ověřuje identitu. Pro společný účet použij stávající přihlášení Portalu. Samostatné účty propojuj pouze po ověření obou identit a se souhlasem uživatele. Zachovej existující účty, data a vlastnictví.
4. Zachovej vstup přes Správu Yamaportalu na trase #sprava. Server ověří oprávnění pro každé čtení a změnu. Správu globálních rolí vyhraď hlavnímu vlastníkovi. Chraň jeho účet proti zablokování, odebrání role a smazání. Pověření služby uchovávej na serveru.
5. Uživatelům zobrazuj jen potřebná metadata. Citlivé zásahy omez na příslušnou aplikaci a oprávnění, vyžádej důvod, potvrzení a zaznamenej výsledek. Před přidáním mazání stanov pravidla uchovávání, vazby na jiné služby a postup obnovy.
6. Ověř přístup vlastníka, omezeného správce i běžného uživatele, selhání služby, prázdný výsledek a změnu účtu. U změn databáze připrav zálohu a ověř postup obnovy. Zaznamenej rozsah ověření a zbývající omezení.
7. Vycházej z aktuální produkční větve. Vydávej přes produkční postup Portalu. Po vydání ověř veřejný vstup, dostupnost nových souborů a vazbu na původní vlastnickou správu. Přidání aplikace samo o sobě neopravňuje ke změně rolí ani ke sloučení databází.

## Jednotný vzhled a historie vydání

8. Zachovávej jednotný vzhled Portalu napříč katalogem, kartou detailu, stránkami aplikace, správou, nastavením, propojením a profilem. Používej schválenou paletu grafitové černé, neutrálních šedých ploch a vlastního zeleného akcentu Yama v moderním grafitovém stylu. Zachovej vlastní značku Yama; nepřebírej cizí logo ani značkové symboly. Karty musí mít viditelný odstín vůči pozadí, jasnou typografickou hierarchii a stejné chování na desktopu i mobilu. Po změně stylů zkontroluj katalog, detail aplikace a alespoň jednu stránku s formulářem nebo správou.
9. Každá aplikace má vlastní historii vydání včetně všech platforem. Platí to pro nové i již vydávané aplikace. Každé nové vydání přidá samostatný chronologický záznam s aplikací, verzí, datem, platformami, ověřeným souhrnem změn a pouze skutečně funkčními odkazy. Starší záznamy se nepřepisují ani nemažou při přidání nové verze.
10. Při zavedení této historie pro existující aplikaci doplň všechny dříve vydané verze, které lze doložit důvěryhodnými zdroji. Neznámá data nebo změny nevymýšlej; označ je jako historický záznam s neověřenými podrobnostmi. Každý release feed, katalogová karta, detail a stránka aktualizací musí ukazovat tutéž ověřenou verzi pro danou platformu. Aplikaci nepovažuj za vydanou jen podle vývojového buildu nebo místního souboru.
11. Před nasazením ověř, že se nový release zobrazuje v historii, předchozí záznamy zůstaly dostupné, karta a detail ukazují shodnou verzi a všechny nabízené soubory odpovídají právě vydanému balíčku. Nasazení vzhledu ani samotné přidání aplikace nevydá novou verzi aplikace.



## Vizuál a vydávání Yamaportalu

- Drž se aktuálního motivu z `marketplace-theme.css`: téměř černé pozadí, grafitové plochy a okraje, světlý text a výchozí zelený akcent. Nové části musí podporovat uživatelskou barvu z `user-theme.css`; nepřidávej modré ani tyrkysové karty.
- Chyby zobrazuj červeně a přístupně přes stavovou oblast.
- Každé vydání zaznamenej do `release-feed.json` a poznámek verze, aktualizuj `package.json`, `portal-version.json` a cache Service Workeru. Platformy a verze v katalogu uváděj podle skutečně vydaných balíčků.
