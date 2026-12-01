# Oferta Sedna w Google Play

Materiały do głównej oferty aplikacji `xyz.sedno.app` w sekcji **Zwiększanie
liczby użytkowników → Obecność w sklepie → Główna strona aplikacji** w Play Console.

## Opis aplikacji

[listing.json](listing.json) zawiera gotowe pola dla 13 wersji językowych
Google Play. Ustaw polski (`pl-PL`) jako język domyślny. Dla każdej wersji
skopiuj do konsoli wartości `title` (nazwa), `shortDescription` (krótki opis)
oraz `fullDescription` (pełny opis). Sekwencja `\n\n` oznacza nowy akapit.
Opis obejmuje funkcje dostępne bez włączania panelu zakupów.

Strona wsparcia to [sedno.xyz](https://sedno.xyz), adres kontaktowy
to `contact@sedno.xyz`. Osobne pola dotyczące danych mają adresy
[polityki prywatności](https://sedno.xyz/prywatnosc/) oraz
[usuwania konta](https://sedno.xyz/usun-konto).

## Grafiki

- **Ikona aplikacji**. Użyj [istniejącej ikony Sedna 512 × 512](../../../docs/Content/sedno-icon-A-512.png).
- **Grafika wyróżniająca**. Użyj [feature-graphic.png](feature-graphic.png)
  (1024 × 500, PNG RGB). Grafika bez napisów nadaje się do każdej wersji językowej.
  Tekst alternatywny po polsku: „Strzałka prowadzi od kartki z gęstym tekstem do
  kartki z trzema krótszymi, wyraźnymi wierszami”.
- **Zrzuty telefonu po polsku**. Cztery widoki z bieżących widgetów Fluttera
  (1296 × 2304, PNG RGB), z przykładowymi tekstami. Wygenerowano je lokalnie,
  bez wywołań AI. Kolejność i proponowane teksty alternatywne są w tabeli.

| Plik | Tekst alternatywny |
| --- | --- |
| [01-edytor.png](screenshots/pl-PL/01-edytor.png) | Edytor Sedna z oryginalnym ogłoszeniem o przerwie w dostawie wody oraz przyciskami aparatu i mikrofonu. |
| [02-uproszczenie.png](screenshots/pl-PL/02-uproszczenie.png) | Uproszczone ogłoszenie podaje, w jakich godzinach nie będzie wody. |
| [03-korekta.png](screenshots/pl-PL/03-korekta.png) | Poprawiona wiadomość o wysłaniu dokumentów z przyciskiem odczytu na głos. |
| [04-historia.png](screenshots/pl-PL/04-historia.png) | Historia z uproszczonym i poprawionym tekstem oraz informacją o usuwaniu wpisów po 7 dniach. |

[Limity pól](https://support.google.com/googleplay/android-developer/answer/9859152) ·
[Kody językowe oferty](https://support.google.com/googleplay/android-developer/answer/9844778?hl=pl) ·
[Wymagania dla grafik](https://support.google.com/googleplay/android-developer/answer/9866151)
