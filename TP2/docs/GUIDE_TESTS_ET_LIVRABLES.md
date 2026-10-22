# Tests à faire et livrables à rendre

Je n'ai pas pu exécuter l'application : voici la marche à suivre pour valider chaque point de contrôle
et obtenir les captures demandées. Filtrer Logcat sur `okhttp`.

## Séance A
- [ ] Sync Gradle sans erreur ; `http://10.0.2.2:5001/api/health` OK dans Chrome de l'émulateur.
- [ ] Au lancement : indicateur de chargement puis liste. Logcat : `--> GET http://10.0.2.2:5001/api/patients` puis `<-- 200 OK`.  **[Capture 1 : liste]**
- [ ] Arrêter Node (Ctrl+C), toucher Actualiser : « Serveur injoignable… » + bouton Réessayer. **[Capture 2 : erreur]**
- [ ] Relancer Node, Réessayer : la liste revient.
- [ ] Rotation de l'émulateur : la liste reste, **aucune** nouvelle requête dans Logcat.

## Séance B
- [ ] Ajouter un patient : apparaît en bas, Snackbar « … ajouté ». **[Capture 3]** Logcat `--> POST …/api/patients` puis `<-- 201 Created`. **[Capture 4 : extrait Logcat POST]**
- [ ] Validation serveur : mettre provisoirement `enabled = true` dans `PatientDialog`, enregistrer un formulaire vide → messages Mongoose en Snackbar ; remettre `enabled = formulaireValide`.
- [ ] Supprimer : disparaît + Snackbar ; Logcat `<-- 204 No Content`.
- [ ] Supprimer avec Postman puis dans l'app sans actualiser : Snackbar « Patient introuvable » (404).

## Exercices
- [ ] Ex. 1 : toucher une carte → « Modifier le patient », champs pré-remplis ; enregistrer → carte mise à jour + Snackbar « … modifié » (`PUT … 200`).
- [ ] Ex. 2 : puces Tous / Actif / Inactif. Logcat : `GET /api/patients?statut=Actif`. Pour **« Tous »**, le paramètre est **omis** : `GET /api/patients` (Retrofit n'ajoute pas un `@Query` nul).
- [ ] Ex. 3 : icône calendrier d'une carte → écran « Consultations – Prénom Nom » ; Logcat `GET /api/consultations?patient=<id>`. Adapter `Consultation.kt` à votre schéma si des champs restent vides.

## À rendre
1. Dépôt Git du projet (`git init`, `git add .`, `git commit`, puis push) + API du TP 1 à jour.
2. Captures : liste, état d'erreur, Snackbar après ajout, extrait Logcat avec un POST.
3. `docs/REPONSES_QUESTIONS.md`.
