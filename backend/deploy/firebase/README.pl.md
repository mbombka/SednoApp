# Wdrożenie backendu Sedno

## Stan produkcji

27.11.2026 przełączono cały ruch `sedno-api` i Firebase Hosting na rewizję
Go `sedno-api-go-20261127-114319`. Backend nadal korzysta z istniejącej bazy
Firestore `(default)` i konta `sedno-api@sednoapp-79241.iam.gserviceaccount.com`.
Cloud Run używa sondy startowej TCP na porcie 8080 i skaluje usługę do zera.

| Element | Wartość |
| --- | --- |
| Publiczne API | [sednoapp-79241-api.web.app](https://sednoapp-79241-api.web.app/health/ready) |
| Rewizja Cloud Run | `sedno-api-go-20261127-114319` |
| Wydanie Firebase Hosting | `b41c8bb43aea2a24` |
| Obraz API i sprzątania | `europe-central2-docker.pkg.dev/sednoapp-79241/backend/api@sha256:d1c3f632716959f9f5fbd3fea62b869b47f197fa254f2ab264f793baa3945552` |
| Kontrolne wykonanie sprzątania | `sedno-cleanup-pqplk`, zakończone pomyślnie |
| Ostatnia rewizja .NET | `sedno-api-tcp-20261126` |

Po przełączeniu sprawdzono publiczną gotowość API, ochronę endpointów przed
żądaniami bez uwierzytelnienia i zgodność strony prywatności z wersją z repozytorium.
Adresy tagów poprzednich rewizji zwracają HTTP 404. Właściciel potwierdził
upraszczanie na telefonie. Zakup pakietu i przywrócenie subskrypcji wymagają
[prób na telefonie](../../../mobile/docs/google_play_subscription_sandbox.md).

[Wcześniejsze wdrożenia i pomiary](../../../docs/README.md#wcześniejsze-wdrożenia-i-pomiary).

## Działające zasoby

| Element | Konfiguracja |
| --- | --- |
| Region API i bazy | `europe-central2` — Warszawa |
| Baza | Cloud Firestore Standard, Native mode, `(default)` |
| Cloud Run | `sedno-api`, 1 CPU, 512 MiB, 0–3 instancje rewizji, CPU podczas żądań, współbieżność 80 |
| Sprzątanie | Cloud Run Job `sedno-cleanup`, uruchamiany co godzinę przez Cloud Scheduler |
| Hosting API | `sednoapp-79241-api`, HTTPS przekazywane do przypiętej rewizji Cloud Run |
| Obrazy | Artifact Registry `backend` |

Firestore ma darmowe pule, a Blaze rozlicza nadwyżki. Backupy/PITR i TTL są
odrębnie płatne; te manifesty ich nie włączają. Nie zakładaj zerowego rachunku
całego projektu: obrazy, sekrety, Cloud Build, zadania, transfer i AI mają własne
zasady. Ustaw alerty rozliczeń; alert nie jest automatycznym limitem wydatków.

21.10.2026 ustawiono w generatorze manifestów `containerConcurrency=80` na
instancję jako wartość początkową do pomiarów i wdrożono ją w rewizji `00011`.
Przy 3 instancjach
daje to nominalnie do 240 równoczesnych żądań całego API. Nie jest to potwierdzona
testem wydajność uproszczeń. Limity ruchu na minutę pozostają niezależne.

## Konfiguracja zasobów

1. Dla istniejącego projektu `sednoapp-79241` użyj bazy `(default)` w Firestore
   Standard (Native mode) w Warszawie. Przy nowej instalacji sprawdź bazę i
   region przed utworzeniem zasobu.
2. Włącz Firestore API i Cloud Scheduler API (pozostałe API są opisane w historycznym wdrożeniu).
3. Nadaj kontu `sedno-api@sednoapp-79241.iam.gserviceaccount.com`
   `roles/datastore.user` z warunkiem
   `resource.name=="projects/sednoapp-79241/databases/(default)"`, zachowując jego dostęp do Secret Manager,
   `firebaseauth.users.get/delete`, Service Usage i pozostałych integracji Google.
   Dostęp serwera do Firestore jest kontrolowany przez IAM, nie Security Rules.
4. Przygotuj konto `sedno-scheduler@sednoapp-79241.iam.gserviceaccount.com`.
   Nadaj mu `roles/run.invoker` na zadaniu `sedno-cleanup` po jego utworzeniu
   (można wcześniej utworzyć zadanie z `cleanup.json`). Wdrażający musi mieć
   prawo `iam.serviceAccounts.actAs` do tego konta. Scheduler używa tokenu OAuth
   do Google Run Admin API; jego agent usługi musi zachować rolę Cloud Scheduler Service Agent.
5. Wdróż reguły i indeksy z tego katalogu. Reguły blokują cały dostęp SDK klientów;
   nie dodawaj biblioteki Firestore do Fluttera. Sprawdź, czy wszystkie indeksy
   są `READY` przed wysłaniem ruchu — publikacja konfiguracji nie czeka na ich zbudowanie.

## Archiwalna migracja z PostgreSQL

Migrację Sedno zakończono 19.10.2026. Stara baza i kopie zostały wtedy
usunięte. Poniższa procedura dotyczy importu z dostępnej bazy PostgreSQL.
[Raport migracji](../../../docs/archiwum/firestore-deployment-2026-10-19.pl.md).

Przygotuj i przećwicz te kroki na odrębnej bazie testowej. Migracja wymaga krótkiej
przerwy; nie wykonujemy podwójnego zapisu do dwóch baz.

1. Zachowaj stary obraz, wydanie Hosting i konfigurację. Zasady zachowania SQL
   i ewentualnej kopii ustal przed migracją. W migracji z 19.10.2026 właściciel
   wyraźnie zrezygnował z nowego backupu, ponieważ nie było kont użytkowników. Zapisz
   dokładny digest starego obrazu. Zachowaj wersje kluczy sesji, fingerprintów i
   Data Protection. Nie losuj kluczy ponownie.
2. Przygotuj połączenie tylko do odczytu ze źródłem (np. przez Cloud SQL Auth Proxy).
   Ustaw `SEDNO_MIGRATION_POSTGRES` bez zapisywania hasła w Git, historii poleceń
   lub raporcie. Narzędzie nie wypisuje rekordów, tokenów ani połączenia.
3. Z katalogu głównego uruchom analizę — bez zapisu do Firestore:

   ```sh
   dotnet run --project backend/tools/Sedno.FirestoreMigration
   ```

4. Zatrzymaj dostęp do starego API **zarówno przez Hosting, jak i bezpośredni Cloud Run**,
   zatrzymaj jego zadania i dopływ RTDN (wiadomości muszą pozostać do ponowienia).
   Poczekaj na zakończenie żądań. Samo ustawienie minimum instancji na zero nie
   zatrzymuje przyjmowania ruchu. Docelowy backend również nie może jeszcze przyjmować zapisów.
5. Używając ADC z uprawnieniami do docelowego Firestore, uruchom:

   ```sh
   export Firestore__ProjectId=sednoapp-79241
   dotnet run --project backend/tools/Sedno.FirestoreMigration -- --apply --source-stopped
   ```

   Import zachowuje identyfikatory kont/instalacji/sesji, skróty poświadczeń,
   zaszyfrowane zakupy i powiadomienia; odtwarza liczniki z metadanych żądań.
   Nie zmienia źródła. Działa wyłącznie na pustym celu lub wznawia przerwany import
   identycznego źródła. Sprawdza zapisane dokumenty. Produkcyjny `Firestore:RequireMigration=true` blokuje gotowość API i cleanup
   także przed rozpoczęciem importu, dopóki nie ma markera zakończenia migracji. Po sukcesie ponowny import jest zabroniony.
   `--source-stopped` to potwierdzenie operatora, nie automatyczna blokada starego serwera.
6. Zbuduj i wdróż nowy obraz, uruchom cleanup, sprawdź gotowość, istniejące sesje,
   limity przed/po logowaniu, usuwanie konta i ewentualne zakupy. Odtwórz dopływ RTDN.
7. Po odbiorze zaplanuj wycofanie `sedno-migrate`, dostępu Cloud SQL Client,
   sekretów SQL i instancji `sedno-postgres`. **Skrypty nie usuwają tych zasobów.**
   Samo zatrzymanie SQL nie musi usuwać opłat za dysk i backupy. Ustal czas
   zachowania kopii, zanim usuniesz źródło. Sprawdź również stare, otagowane rewizje
   Cloud Run: mogą nadal utrzymywać minimum jednej instancji. Po okresie wycofania
   zmiany usuń zbędne przypięcia lub skoryguj konfigurację, aby zakończyć ten koszt.

Próba lokalna importu używa `--emulator` i `FIRESTORE_EMULATOR_HOST` z odrębnym
projektem `demo-*`. Nie używaj danych użytkowników do testów.

Wycofanie: przed dopuszczeniem zapisów do nowej bazy można wrócić do starego API
z nienaruszonym SQL. **Po nowych zapisach w Firestore proste przełączenie obrazu
utraci nowe sesje i wykorzystanie limitów** — zatrzymaj ruch i uzgodnij dane przed
powrotem. Nie ma automatycznego migratora wstecznego.

## Budowa i wdrożenie

Manifest API korzysta z domyślnego próbnika startowego TCP na porcie 8080.
Cloud Run może przekazać pierwsze żądanie po otwarciu portu przez serwer.
Endpoint `/health/live` służy do sprawdzania działającego procesu, a
`/health/ready` do sprawdzania dostępu do Firestore i stanu migracji podczas
weryfikacji wdrożenia. Przy zmianie samej konfiguracji startu można ponownie
użyć obrazu bieżącej rewizji. Przed przełączeniem ruchu sprawdź
`/health/ready` nowej rewizji i zweryfikuj trasę używaną przez Firebase Hosting.

Z katalogu głównego zbuduj obraz Go. Cloud Build zapisuje jego digest po
zakończeniu budowania. Wstaw go do generatora manifestów.

```sh
gcloud builds submit --project sednoapp-79241 --billing-project sednoapp-79241 \
  --region europe-central2 \
  --service-account projects/sednoapp-79241/serviceAccounts/sedno-build@sednoapp-79241.iam.gserviceaccount.com \
  --config backend/deploy/firebase/cloudbuild.yaml \
  --substitutions _IMAGE=europe-central2-docker.pkg.dev/sednoapp-79241/backend/api:NOWY_TAG .
python3 tools/prepare_firebase.py \
  --project sednoapp-79241 --region europe-central2 --site sednoapp-79241-api \
  --image europe-central2-docker.pkg.dev/sednoapp-79241/backend/api@sha256:DIGEST_OBRAZU \
  --google-credentials cloud-run --billing-product subscription_full \
  --push-email sedno-billing-push@sednoapp-79241.iam.gserviceaccount.com \
  --output backend/deploy/generated
```

Przejrzyj `service.json`, `cleanup.json`, `firebase.json` oraz reguły i indeksy.

Przy zmianie obrazu na istniejącym `sedno-api` zachowaj konfigurację usługi,
konto, bazę i wersje sekretów. Wdrożenie Go wykonano w następującej kolejności.

1. Utwórz otagowaną rewizję z docelowym digestem bez przydzielania jej ruchu
   (`gcloud run deploy --no-traffic --tag`). Sprawdź `/health/ready` na adresie
   tej rewizji oraz odpowiedzi publicznych i chronionych endpointów.
2. Zaktualizuj obraz istniejącego `sedno-cleanup` i wykonaj zadanie kontrolnie.
3. Przełącz ruch na sprawdzoną rewizję, opublikuj Firebase Hosting z `pinTag`
   i potwierdź, że kanał `live` wskazuje nową rewizję oraz zwraca HTTP 200
   z `/health/ready`.
4. Uruchom `retire_routes.py` po potwierdzeniu działania publicznego adresu.
   Przy problemie przed wyłączeniem starych tagów przywróć poprzedni ruch,
   poprzednie wydanie Hosting i obraz zadania.

Do pierwszej konfiguracji służy skrypt z wygenerowanego katalogu.
Uruchom go po przygotowaniu IAM oraz potwierdzeniu gotowości indeksów.

```sh
cd backend/deploy/generated
bash deploy.sh
```

Skrypt ignoruje historyczne tagi z lokalnego `service.json`; przed zmianą obrazu
zachowuje tylko tagi z bieżącej konfiguracji Cloud Run. Następnie kieruje 100%
ruchu na gotową rewizję, publikuje Hosting i uruchamia `retire_routes.py`.
Narzędzie sprawdza rzeczywiste przypięcie kanału `live` i gotowość Hosting,
usuwając wszystkie pozostałe tagi. Weryfikuje odpowiedzi 404 starych adresów
oraz 200 Hosting. Błąd kontroli kończy wdrożenie niepowodzeniem; wymaga sprawdzenia
routingu przed kolejnym wdrożeniem. Nie uruchamiaj równoległych wdrożeń usługi.
Stare wydania lub kanały podglądu Hosting tracą działanie przypiętych adresów API.
Nie przywracaj starych tagów ani rewizji sprzed `00010`; ewentualne wycofanie
zmiany musi zachować kontrolę `AccountAccessVerified` i ponownie przejść tę procedurę.
Rewizje bez ruchu i tagów pozostają dostępne administracyjnie, bez publicznej drogi API.

Skrypt wykonuje cleanup, zakłada/aktualizuje harmonogram `0 * * * *` UTC, wdraża
API i Hosting oraz sprawdza publiczne `/health/ready`. Nie importuje danych SQL,
nie tworzy bazy i nie usuwa starego SQL. Zadanie cleanup ma pełną obsługę retencji
bez klucza OpenAI i sekretów zakupów. Sprawdź jego wykonania oraz alerty o błędach;
przy awarii harmonogramu wygasłe sesje/rezerwacje nadal są odrzucane w odczycie,
ale fizyczne usuwanie metadanych wymaga naprawy zadania.

Sekrety API: `sedno-credential-key`, `sedno-fingerprint-key`, `sedno-openai-key`.
Przy włączonych płatnościach dochodzi `sedno-billing-keyring`. Manifesty przypinają
wersje sekretów; zachowaj działające wersje z poprzedniego wdrożenia.

## Prywatność, kopie i odbiór

Obraz backendu zawiera plik `docs/public/prywatnosc/index.html`. Osobna domena
`sedno.xyz` korzysta z [plików do publikacji](../../../docs/public/README.pl.md).
Godzinowy cleanup usuwa metadane żądań i liczniki po 8 dniach, wygasłe sesje oraz
niepowiązane tożsamości gości po 90 dniach, gdy nie mają sesji ani żądań.
Przerwane usuwanie kont jest wznawiane, również po błędzie lub timeoutcie Firebase;
konto oczekujące na usunięcie nie przyjmuje nowych uproszczeń ani zakupów. Wszystkie kolekcje są płaskie; usunięcie
konta jawnie usuwa dokumenty potomne oraz jego wkład we wspólne liczniki.

**Firestore nie dziedziczy kopii SQL.** Manifesty nie włączają backupów ani PITR.
Właściciel zrezygnował z backupów na obecnym etapie (19.10.2026, brak kont).
Nie ma automatycznego odtworzenia nowej bazy z kopii. Jeśli ta decyzja się zmieni,
skonfiguruj kopie z retencją do 30 dni i przećwicz odtworzenie oraz ponowne
zastosowanie usunięć. Nie włączaj płatnych kopii ani PITR bez zmiany tej decyzji.

Przed większym ruchem zmierz operacje Firestore i koszty Cloud Run oraz sprawdź
limit IP za proxy. Sedno jest dostępne w Google Play, a testy zakupu pakietu
i subskrypcji zakończyły się powodzeniem.
[Wynik i procedura testów zakupów](../../../mobile/docs/google_play_subscription_sandbox.md).
Historyczne wdrożenie SQL: [raport z 19.10.2026](../../../docs/archiwum/task-14-deployment.pl.md).
