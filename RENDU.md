# Rendu — Évaluation LLM Lab

> Ce document distingue les éléments vérifiés des preuves encore à joindre. Ne pas présenter une capture ou un déploiement comme réalisé tant qu'il n'a pas été exécuté.

## État des preuves

- [ ] Lab 4 — CloudFormation : joindre la capture de la pile et de l'instance.
- [ ] Lab 5 — CI/CD : joindre une exécution complète réussie.
- [ ] Lab 6 — modèle affiné : joindre les résultats d'entraînement et le modèle Ollama.
- [ ] Lab 7 — RAG : joindre le test de recherche et la réponse avec sources.
- [ ] Partie 1 — versioning S3 activé : joindre `get-bucket-versioning`.
- [ ] Partie 2 — modèle v1 publié : joindre `aws s3 ls` et l'empreinte SHA-256.
- [ ] Parties 3–5 — profil, script et pipeline : joindre le journal « Déployer le modèle » et l'interface affichant v1.
- [ ] Partie 6 — v2 publiée : joindre la liste S3 et son SHA-256.
- [ ] Partie 7 — déploiement v2 puis rollback v1 puis retour v2 : joindre les trois journaux.
- [ ] Partie 8 — interface personnalisée : joindre les captures avant/après et le test volontairement échoué.
- [ ] Partie 9 — réponses ci-dessous.
- [ ] Bonus A — bascule directe v1/v2 : joindre deux réponses signées.
- [ ] Bonus B — notebook Colab exécuté : joindre le notebook et les preuves d'empreinte.

## Partie 9 — Questions de synthèse

### 1. Pourquoi le fichier du modèle n'est-il pas dans Git ?

Un modèle GGUF pèse environ 2 Go. Le placer dans Git alourdirait fortement le dépôt, ralentirait les clones et dépasserait les usages normaux de GitHub. Le dépôt contient à la place une description versionnée dans `deploy/modele.env` : nom, version, URI S3, empreinte SHA-256 et prompt système. Le binaire reste dans S3.

### 2. À quoi sert SHA-256 ?

SHA-256 calcule une empreinte du contenu téléchargé. Le script compare l'empreinte calculée à `MODEL_SHA256` avant de créer ou d'activer le modèle. Si le fichier S3 est remplacé sans mise à jour du profil, la comparaison échoue et le déploiement s'arrête : le fichier `.env` actif n'est pas modifié par cette tentative.

### 3. Pourquoi générer une URL d'envoi dans CloudShell plutôt que mettre des identifiants AWS dans Colab ?

L'URL pré-signée autorise une opération limitée sur un objet et pendant une durée limitée. Colab n'a donc pas besoin de recevoir des clés AWS permanentes ou des identifiants du compte. Cela réduit l'exposition des secrets et limite les droits accordés au notebook.

### 4. À quoi sert le versionnage S3 si le chemin contient déjà v1 ou v2 ?

Les dossiers `v1` et `v2` organisent les versions logiques de l'application. Le versionnage S3 conserve en plus l'historique des versions d'un même objet si celui-ci est remplacé ou supprimé. Il apporte une possibilité de récupération indépendante de la convention de nommage.

### 5. Pourquoi le retour à v1 est-il rapide ? Que prévoir pour 20 versions ?

Le script vérifie d'abord si le tag exact, par exemple `eps-assistant:v1`, existe déjà dans Ollama. S'il existe, il évite le téléchargement et la recréation du fichier GGUF : il suffit de réorienter la configuration vers ce tag puis de redémarrer l'application. Avec 20 versions, il faut prévoir l'espace disque nécessaire, une politique de rétention, des contrôles de disponibilité et éventuellement supprimer les anciens modèles qui ne sont plus nécessaires.

## Captures et résultats à compléter

Ajoutez ici les captures demandées dans la fiche officielle, avec la date et le contexte. Les cases restent décochées tant que les preuves ne sont pas ajoutées.
