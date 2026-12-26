# AirTrail

## Wymagania

- Home Assistant OS na komputerze 64-bitowym (amd64 lub aarch64).
- Działający dodatek PostgreSQL w wersji 13 lub nowszej, np. Postgres z repozytorium alexbelgium.
- Ok. 600 MB wolnej pamięci RAM przy pierwszym uruchomieniu, potem znacznie mniej.

## Pierwsze uruchomienie

1. W zakładce „Konfiguracja” wpisz:
   - `origin`: adres, pod którym będziesz otwierać AirTrail, np. `http://ADRES-HA:8300`,
   - `database_password`: nowe hasło tylko dla AirTrail,
   - `postgres_admin_password`: hasło administratora z konfiguracji dodatku PostgreSQL (opcje nieobowiązkowe są ukryte pod przełącznikiem).
2. Uruchom dodatek. Sam założy użytkownika i bazę `airtrail`. Innych baz nie zmienia.
3. Otwórz AirTrail i załóż pierwsze konto. Jest ono kontem właściciela.
4. Usuń `postgres_admin_password` z konfiguracji. Nie jest już potrzebne.

## Dostęp

AirTrail działa pod osobnym portem (domyślnie 8300), a nie wewnątrz Home Assistant, bo nie obsługuje adresu z podkatalogiem. Po zmianie portu popraw też `origin`.

## Kopia zapasowa

- Loty, konta i ustawienia są w bazie, więc trafiają do kopii **dodatku PostgreSQL**.
- Wgrane ikony linii lotniczych są w kopii dodatku AirTrail.

Do pełnego odtworzenia potrzebne są obie kopie. Odinstalowanie AirTrail nie usuwa bazy.

## Aktualizacja

Przed aktualizacją zrób kopię dodatku PostgreSQL, bo nowa wersja może zmienić strukturę bazy.

## Rozwiązywanie problemów

- **Błąd „Cross-site” przy logowaniu:** `origin` różni się od adresu w przeglądarce.
- **Dodatek nie startuje:** przyczyna jest w zakładce „Log”, w wierszu `[dodatek] BŁĄD`.
