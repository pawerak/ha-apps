# ha-apps

Repozytorium dodatków (aplikacji) do Home Assistant.

[![Dodaj repozytorium do Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fpawerak%2Fha-apps)

| Dodatek | Do czego służy | Architektury | Port |
|---|---|---|---|
| [AirTrail](airtrail/) | Osobista historia lotów z mapą i statystykami | amd64, aarch64 | 8300 |

## AirTrail

[AirTrail](https://github.com/johanohly/AirTrail) zapisuje Twoje loty we własnej bazie i pokazuje je na mapie świata.

![Podgląd AirTrail](https://raw.githubusercontent.com/johanohly/AirTrail/v3.16.0/static/showcase/toggle.png)

- Mapa wszystkich lotów, lista i statystyki.
- Import między innymi z MyFlightradar24, App in the Air, TripIt, Flighty i OpenFlights.
- Osobne konta dla kilku osób, jasny i ciemny motyw.
- Loty w Home Assistant dzięki osobnej [integracji](#loty-w-home-assistant).

### Wymagania

- Home Assistant OS na komputerze 64-bitowym (amd64 lub aarch64).
- Działający dodatek PostgreSQL w wersji 13 lub nowszej, np. Postgres z [repozytorium alexbelgium](https://github.com/alexbelgium/hassio-addons).
- Ok. 600 MB wolnej pamięci RAM przy pierwszym uruchomieniu. Potem dodatek zużywa znacznie mniej.

### Szybka instalacja

1. Kliknij przycisk „Add app repository” na górze strony. Możesz też wejść w Ustawienia → Aplikacje → sklep z aplikacjami → trzy kropki → Repozytoria i wkleić `https://github.com/pawerak/ha-apps`.
2. Znajdź w sklepie **AirTrail** i kliknij „Zainstaluj”.
3. W zakładce „Konfiguracja” włącz pokazywanie opcji nieobowiązkowych i uzupełnij:

   | Pole | Co wpisać |
   |---|---|
   | Adres AirTrail (`origin`) | Adres, pod którym będziesz otwierać AirTrail, np. `http://ADRES-HA:8300` |
   | Hasło bazy AirTrail (`database_password`) | Nowe hasło, tylko dla AirTrail |
   | Hasło administratora PostgreSQL (`postgres_admin_password`) | Hasło z konfiguracji dodatku PostgreSQL, potrzebne tylko za pierwszym razem |

4. Uruchom dodatek. Sam założy osobną bazę dla AirTrail.
5. Otwórz wpisany adres i załóż pierwsze konto. Będzie to konto właściciela.
6. Usuń hasło administratora PostgreSQL z konfiguracji AirTrail.

Pełny opis, w tym kopie zapasowe i rozwiązywanie problemów, jest w [dokumentacji dodatku](airtrail/DOCS.md).

### Loty w Home Assistant

Integracja [hass-airtrail](https://github.com/owenvoke/hass-airtrail) dodaje czujniki (np. następny lot, liczba lotów, dystans), kalendarz i kartę na pulpit. Instaluje się ją osobno, jako własne repozytorium w HACS. Podaje się w niej adres AirTrail i klucz API z Settings → Security.

## Aktualizacje

Gdy w repozytorium pojawi się nowa wersja, Home Assistant pokaże przycisk „Aktualizuj”. Przed aktualizacją AirTrail zrób kopię dodatku PostgreSQL, bo tam są zapisane loty.

Nowych wydań AirTrail szuka codziennie automat [AirTrail - nowe wydanie](.github/workflows/airtrail-nowe-wydanie.yaml). Podnosi wersję, sprawdza, czy dodatek uruchamia się na bazie z poprzedniej wersji, i otwiera pull request. Zmiana trafia do Home Assistant dopiero po jego zatwierdzeniu.

## Problemy

Błędy instalacji i uruchamiania dodatku zgłaszaj [tutaj](https://github.com/pawerak/ha-apps/issues), a błędy samej aplikacji [autorom AirTrail](https://github.com/johanohly/AirTrail/issues).

## Licencja

Dodatek korzysta z oficjalnego obrazu i logo projektu AirTrail, udostępnianego na licencji GPL-3.0. To nieoficjalny dodatek, niezwiązany z autorami AirTrail.
