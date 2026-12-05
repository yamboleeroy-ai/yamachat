# Dobrovolné příspěvky Yamaportalu

Příspěvky jsou dobrovolné. Všechny aplikace Yama zůstávají zdarma; prostředky
jsou určeny na zdokonalování a vývoj aplikací, provoz serverů a rozšiřování
Yama ekosystému.

## Co je připravené

- QR platba SPD pro účet Fio `2700849629/2010` (IBAN nastavený v Edge Function).
- Jedinečný desetimístný variabilní symbol a jednorázový tajný odkaz pro stav
  příspěvku.
- Párování podle ID bankovního pohybu, VS, přesné celé částky a CZK; unikátní ID
  pohybu brání dvojímu započítání.
- Bezpečné databázové tabulky s RLS a přístupem pouze pro `service_role`.
- Veřejné jméno je výchozím stavem vypnuté; souhlas lze později odvolat.
- Správa, přehled, CSV, nespárované pohyby a audit jsou v Yama Admin Center a
  přístup k nim server ověřuje přes existující roli vlastníka.
- Přihlášený podporovatel obdrží po potvrzení příspěvku zprávu do schránky Yama.

## Aktuální stav

- Databázová migrace `supabase/migrations/202612050001_yamaportal_donations.sql`
  je aplikovaná na projektu `bxjvmjdppmqgbxfcowpf`.
- Edge Function `yama-donations` je nasazená s `verify_jwt=false`,
  aby platbu mohli vytvořit i hosté bez účtu. Každá administrátorská operace
  samostatně ověřuje přihlášení a roli vlastníka.
- Secret `FIO_API_TOKEN` je uložený v Supabase Edge Secrets. Ověření komunikace
  s Fio API se provede administrátorskou synchronizací; banka povoluje nejvýše
  jeden požadavek na token za 30 sekund.
- Veřejné změny portálu zatím čekají na dokončení kontroly a publikaci.

V Supabase projektu `bxjvmjdppmqgbxfcowpf` nastav pouze serverový secret:

- `FIO_API_TOKEN` — token z Fio Internetbankingu s oprávněním **pouze pro
  sledování účtu / čtení pohybů**. Nikdy jej nedávej do kódu prohlížeče,
  veřejného nastavení, logů ani chatu. Po expiraci token bezpečně obnov.

Adresu účtu už obsahuje serverový QR generátor. Dokud secret `FIO_API_TOKEN`
není nastavený, endpoint vrací `enabled=false` a tlačítko plateb zůstává vypnuté.
`FIO_API_TOKEN` zůstává pouze v Edge Secrets a má právo čtení pohybů. Plánovaná
Edge synchronizace používá oddělený `YAMA_DONATION_CRON_SECRET`; jeho kopie je
uložená v Edge Secrets a Supabase Vaultu, nikoli ve zdrojovém kódu. Funkce
`yama_donation_enqueue_fio_sync` volá stávající Edge Function každých pět minut.
Databázový zámek omezuje všechna volání na nejvýše jedno za 60 sekund; tento
interval zároveň překračuje limit Fio API (30 sekund na token).

## Provozní pravidla

- Nespárované pohyby se nezapočítají do součtu. V administraci zůstanou pro
  ruční kontrolu.
- Jeden bankovní pohyb se nikdy nezapočítá dvakrát; opakované stažení stejného
  pohybu je bezpečně ignorováno.
- Veřejný přehled vrací jen potvrzené příspěvky s výslovným souhlasem a
  nezobrazuje e-mail, bankovní účet ani Yama ID.
- Uživatel může zveřejnění odvolat přes tajný stavový odkaz. Nezveřejňuje se
  jméno, které Fio eviduje u odesílajícího účtu.
- API kontroluje posledních sedm dní s překryvem kvůli zpožděným převodům.
  Starší nebo částkou/VS odlišné pohyby se nezaúčtují automaticky.
