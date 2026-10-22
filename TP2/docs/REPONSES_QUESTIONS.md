# Réponses aux questions de compréhension – TP 2

**1. Pourquoi les données de la liste ne sont-elles pas perdues lors d'une rotation ?**
Lors d'une rotation, Android détruit puis recrée l'Activity et donc l'interface Compose, mais le
**ViewModel est conservé** (il est rattaché à l'Activity et non à une instance précise de l'écran).
La liste vit dans `uiState`, un `StateFlow` du ViewModel : l'écran recréé se réabonne au même ViewModel
et récupère immédiatement l'état existant. De plus `loadPatients()` est lancé dans `init`, c'est-à-dire
une seule fois à la création du ViewModel : aucune nouvelle requête n'est faite (on ne la voit pas dans Logcat).

**2. Pourquoi `_uiState` est-il privé et modifiable, alors que `uiState` est public et en lecture seule ?**
C'est l'encapsulation qui garantit le **flux unidirectionnel** : seul le ViewModel peut modifier l'état,
l'UI ne peut que le lire (`StateFlow`) et envoyer des événements (`loadPatients()`, `deletePatient()`...).
L'état n'a ainsi qu'une seule source de vérité, l'écran en est le reflet exact, et aucune modification
accidentelle n'est possible depuis l'interface.

**3. Différence entre un état (StateFlow) et un événement (SharedFlow) ? Exemples.**
Un **état** décrit « ce qu'il faut afficher maintenant » : il a toujours une valeur, que tout nouvel
observateur reçoit (même après une rotation). Un **événement** est une information ponctuelle, consommée
une fois et non conservée (sans `replay`).
- État : `uiState` (Loading / Success(liste) / Error) ; aussi `filter` (filtre choisi).
- Événement : `messages` (Snackbar « Dupont ajouté », « Patient introuvable »). Avec un StateFlow, ce message
  réapparaîtrait après chaque rotation.

**4. Que se passe-t-il si `Patient` contient `val age: Int` (non nullable) et que l'API renvoie un patient sans âge ?**
kotlinx.serialization ne trouve pas la clé `age` et n'a pas de valeur par défaut : il lève une
`MissingFieldException` (sous-classe de `SerializationException`). Si l'âge est présent mais vaut `null`,
l'erreur est aussi une `SerializationException`. Elle est interceptée par `safeCall`, qui renvoie
« Réponse inattendue du serveur. » : **toute la liste** échoue à cause d'un seul patient. D'où la règle :
champ facultatif côté serveur = type nullable avec valeur par défaut (`val age: Int? = null`).

**5. HttpException vs IOException : laquelle si le serveur est arrêté ? si le patient n'existe pas ?**
- `HttpException` : le serveur a **répondu** avec un code 4xx/5xx. Patient inexistant → 404 → `HttpException`
  (message « Patient introuvable » lu dans le corps JSON).
- `IOException` : **aucune réponse** (serveur arrêté, mauvaise IP, Wi-Fi coupé, délai dépassé).
  Serveur arrêté → `IOException` (`ConnectException`) → « Serveur injoignable… ».

**6. Si l'on remplaçait l'API par une base Room, quels fichiers modifier ? Lesquels resteraient identiques ?**
- **À créer/modifier** : un `data/local` (Entity, DAO, Database Room) ; `PatientRepository` (il appellerait le DAO
  au lieu de `PatientApi`, avec éventuellement une conversion Entity ↔ `Patient`) ; `AppContainer` (construire la base
  et passer le DAO au repository) ; les dépendances Gradle (Room, KSP).
- **Inchangés** : `PatientViewModel`, `PatientsUiState`, `PatientsScreen` / `PatientDialog`, `MainActivity`, `PatientsApplication`,
  la Factory (le ViewModel ne connaît que le Repository). `PatientApi` ne serait plus utilisé.
  C'est tout l'intérêt de la séparation en couches (le Repository peut même combiner Room en cache et l'API).
