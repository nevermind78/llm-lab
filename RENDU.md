# Rendu — Évaluation LLM Lab

> Document de travail. Les preuves marquées **À compléter** doivent être remplacées par vos propres captures et sorties réelles. Aucune preuve de déploiement n'est simulée ici.

## État du projet
- Dépôt : https://github.com/oussama12358/llm-lab
- Région AWS : us-east-1
- Ressources existantes conservées : instance EC2 `llm-lab` et stack CloudFormation `llm-lab`.
- Registre S3 : à créer/vérifier dans le compte Learner Lab.
- Modèle v1 / v2 : à publier et vérifier avant d'activer le déploiement du modèle.

## Partie 1 — Registre S3
**À compléter :** sortie réelle de `get-bucket-versioning` montrant `Enabled`.

## Partie 2 — Publication v1
**À compléter :** chemin S3, taille, empreinte SHA-256 et sortie de `aws s3 ls`.

## Parties 3 à 5 — Déploiement
**À compléter :** contenu réel de `deploy/modele.env`, exécution GitHub Actions, contrôle de `/api/health`.

## Parties 6 et 7 — v2 et rollback
**À compléter :** preuve de publication v2, commit de bascule, exécution de rollback v1 et retour v2.

## Partie 8 — Interface et tests
**À compléter :** captures avant/après et journal réel du test demandé.

## Partie 9 — Synthèse

1. Le fichier du modèle est volumineux (environ plusieurs Go) et n'a pas sa place dans Git. Git contient seulement les métadonnées de déploiement : nom, version, URI S3, empreinte SHA-256 et prompt système.
2. SHA-256 permet de vérifier l'intégrité du fichier téléchargé. Si le contenu S3 change sans mise à jour de l'empreinte, la vérification échoue et le script interrompt le déploiement avant de modifier la configuration active.
3. Une URL présignée limite l'accès à une opération et à un objet pendant une durée définie. Elle évite de copier des identifiants AWS durables dans Colab.
4. Le chemin versionné distingue les versions logiques v1 et v2. Le versionnage S3 conserve en plus l'historique des versions d'un même objet et permet une récupération après remplacement accidentel.
5. Le rollback est rapide si l'ancien modèle existe déjà dans Ollama : il suffit de réappliquer son profil et de redémarrer l'application. Avec de nombreuses versions, il faut définir une politique de rétention et surveiller l'espace disque.

## Bonus A
**À compléter :** captures réelles des réponses servies par v1 et v2, puis explication du modèle actif après le commit.

## Bonus B
**À compléter uniquement si un fine-tuning personnel a réellement été exécuté :** notebook Colab exporté, empreinte identique dans le notebook, le profil Git et ce rendu, plus preuves S3 et GitHub Actions.
