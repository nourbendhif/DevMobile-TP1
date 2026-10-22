# API de gestion des patients et des consultations

Cette application est une API REST développée avec Node.js et Express. Elle permet de gérer des patients et leurs consultations médicales. Les données sont enregistrées dans MongoDB, en local ou sur MongoDB Atlas.

> L’application fournit une API, pas une interface graphique.

## Technologies utilisées

- **Node.js** : exécution du serveur JavaScript.
- **Express** : création des routes HTTP de l’API.
- **MongoDB** : base de données.
- **Mongoose** : modèles, validation et accès à MongoDB.
- **dotenv** : lecture de la configuration depuis `.env`.
- **cors** : autorisation des requêtes provenant d’autres applications.

## Prérequis

- Node.js **20.19 ou supérieur** et npm.
- Un accès à une base MongoDB locale ou un cluster MongoDB Atlas.

## Installation

Ouvrez un terminal dans le dossier du projet, celui qui contient `package.json`, puis installez les dépendances :

```powershell
npm install
```

## Configuration de MongoDB

Créez un fichier nommé `.env` à la racine du projet, au même niveau que `server.js`. Ajoutez-y l’URI de votre base de données et le port du serveur :

```env
MONGO_URI=mongodb://<utilisateur>:<mot_de_passe>@<hote-mongodb>:27017/cabinet?ssl=true&authSource=admin
PORT=5001
```

Pour Atlas, récupérez l’URI de connexion dans l’interface Atlas (**Connect → Drivers**) et remplacez les valeurs entre chevrons. Si le mot de passe contient des caractères spéciaux, encodez-les pour une URI.

Dans Atlas, vérifiez également que :

1. L’utilisateur de base de données existe et possède les droits nécessaires.
2. Votre adresse IP est autorisée dans **Network Access**.

Ne publiez pas `.env` et n’ajoutez jamais de mot de passe à ce README. Le fichier `.env` est prévu pour rester ignoré par Git.

## Démarrer le serveur

Depuis le dossier qui contient `server.js` :

```powershell
node server.js
```

Après une connexion réussie à MongoDB, le serveur écoute sur `http://localhost:5001` (ou sur le port défini dans `.env`).

Vérifiez qu’il fonctionne avec :

```text
GET http://localhost:5001/api/health
```

Réponse attendue :

```json
{
  "status": "ok"
}
```

## Routes de l’API

Toutes les données envoyées dans le corps d’une requête doivent être au format JSON.

### Patients

| Méthode | Route | Description |
|---|---|---|
| `GET` | `/api/patients` | Liste les patients |
| `GET` | `/api/patients?statut=Actif` | Filtre les patients par statut |
| `GET` | `/api/patients/:id` | Récupère un patient par son identifiant |
| `POST` | `/api/patients` | Crée un patient |
| `PUT` | `/api/patients/:id` | Modifie un patient |
| `DELETE` | `/api/patients/:id` | Supprime un patient |

Exemple de création (`POST /api/patients`) :

```json
{
  "nom": "Ben Ali",
  "prenom": "Sami",
  "age": 35,
  "telephone": "12345678",
  "medecin": "Dr Exemple",
  "statut": "Actif"
}
```

Le nom et le prénom sont obligatoires. L’âge, s’il est fourni, doit être positif. Le statut peut être `Actif` ou `Inactif` ; sa valeur par défaut est `Actif`.

### Consultations

| Méthode | Route | Description |
|---|---|---|
| `GET` | `/api/consultations` | Liste les consultations |
| `GET` | `/api/consultations?patient=:id` | Filtre par patient |
| `GET` | `/api/consultations?statut=Terminée` | Filtre par statut |
| `GET` | `/api/consultations/:id` | Récupère une consultation |
| `POST` | `/api/consultations` | Crée une consultation |
| `PUT` | `/api/consultations/:id` | Modifie une consultation |
| `DELETE` | `/api/consultations/:id` | Supprime une consultation |

Exemple de création (`POST /api/consultations`) :

```json
{
  "patient": "IDENTIFIANT_DU_PATIENT",
  "date": "2026-10-22T10:00:00.000Z",
  "motif": "Consultation de contrôle",
  "medecin": "Dr Exemple",
  "traitement": "Traitement prescrit",
  "notes": "Suivi dans un mois",
  "statut": "En attente"
}
```

Le patient indiqué doit déjà exister. La date, le motif et le médecin sont obligatoires. Le statut peut être `En attente` ou `Terminée` ; sa valeur par défaut est `En attente`.

## Codes de réponse et erreurs

- `200` : requête réussie.
- `201` : ressource créée.
- `204` : ressource supprimée.
- `400` : données invalides, JSON mal formé ou identifiant invalide.
- `404` : patient, consultation ou route introuvable.
- `500` : erreur serveur.

## Organisation du projet

```text
TP1/
├── models/
│   ├── consultation.js
│   └── patient.js
├── routes/
│   ├── consultationRoutes.js
│   └── patientRoutes.js
├── .env
├── package.json
└── server.js
```

- `server.js` configure Express, charge les routes et se connecte à MongoDB.
- `models/` définit les champs et validations des patients et consultations.
- `routes/` contient les opérations de l’API pour chaque ressource.
- `.env` contient la configuration locale de la base et du port.

## Limites

L’API ne comporte actuellement **aucune authentification ni autorisation**. Ne l’exposez pas publiquement et ne l’utilisez pas pour stocker des données médicales réelles sans ajouter les protections et mesures de conformité nécessaires.

Aucun script `start` ni suite de tests n’est actuellement configuré dans `package.json`.