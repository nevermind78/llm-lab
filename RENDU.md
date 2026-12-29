# RENDU — Évaluation LLM Lab

**Dépôt :** https://github.com/oussama12358/llm-lab  
**Branche de travail :** `evaluation/implementation`  
**Étudiant :** [PRÉNOM]  
**Compte AWS :** [COMPTE — ne pas publier d'identifiants ou de secrets]

> Ce document distingue les preuves réellement obtenues des éléments restant à compléter. Aucune capture ni aucun résultat AWS ne doit être inventé.

## Étapes obligatoires — Labs 4 à 7

### Lab 4 — CloudFormation
- [ ] Capture de la pile CloudFormation à l'état `CREATE_COMPLETE` ou `UPDATE_COMPLETE`.
- [ ] Capture de l'instance EC2 `llm-lab` en état `running`.
- [ ] Capture de l'application accessible et de son état de santé.

**Observations :** [À compléter avec les résultats réels.]

### Lab 5 — Pipeline CI/CD
- [ ] Capture du workflow GitHub Actions avec les jobs `test` et `deploy` réussis.
- [ ] Capture du runner self-hosted en ligne.
- [ ] Capture de l'image publiée dans ECR.

**Observations :** [À compléter avec les résultats réels.]

### Lab 6 — Modèle affiné
- [ ] Capture du modèle spécialisé disponible dans Ollama.
- [ ] Capture d'une réponse de test pertinente.

**Observations :** [À compléter avec les résultats réels.]

### Lab 7 — Recherche documentaire (RAG)
- [ ] Capture de la configuration RAG activée.
- [ ] Capture d'une recherche documentaire et des passages retournés.
- [ ] Capture d'une réponse de l'assistant s'appuyant sur les documents.

**Observations :** [À compléter avec les résultats réels.]

## Évaluation — Parties 1 à 5

### Partie 1 — Registre S3 versionné
- [ ] Capture de `get-bucket-versioning` indiquant `Enabled`.

### Partie 2 — Publication de v1
- [ ] Capture de `aws s3 ls --recursive` montrant `eps-assistant/v1/model.gguf`.
- **SHA-256 v1 :** `08cf3dd18ab37ae4392fb490059ac1f1e30cf8935749f8a8d4a341b1cbf86d36` [à confirmer sur le fichier réellement publié].

### Partie 3 — Métadonnées du modèle
- [ ] `deploy/modele.env` présent et vérifié.

### Partie 4 — Script de déploiement
- [ ] `deploy/deployer_modele.sh` présent et vérifié.

**Questions :**
1. Le script ne télécharge pas un modèle déjà présent dans Ollama afin d'éviter un transfert de plusieurs gigaoctets et de gagner du temps lors d'un rollback. Le modèle versionné reste disponible localement.
2. Si le SHA-256 ne correspond pas, la vérification échoue et le script interrompt le déploiement avant de modifier le fichier `.env`. Le fichier temporaire est supprimé.
3. Le nom `eps-assistant:v1` conserve explicitement l'identité de la version. On peut garder v1 et v2 côte à côte dans Ollama, puis revenir à l'une ou l'autre sans écraser l'autre.

### Partie 5 — Pipeline de déploiement du modèle
- [ ] Capture du job `deploy`, étape « Déployer le modèle », avec vérification SHA-256 réussie.
- [ ] Capture du contrôle de santé confirmant le bon modèle et la bonne version.
- [ ] Capture de l'en-tête de l'interface affichant le modèle actif.

## Évaluation — Parties 6 et 7

### Partie 6 — Publication de v2
- **Voie choisie :** [A — fine-tuning personnel Colab / B — modèle fourni par l'enseignant]
- [ ] Capture de la présence de v1 et v2 dans le registre S3.
- **Nom v2 :** [À compléter]
- **SHA-256 v2 :** [À compléter à partir du fichier réellement publié]

### Partie 7 — Déploiement et rollback
- [ ] Capture du commit qui déclenche le déploiement de v2.
- [ ] Capture du pipeline confirmant v2 active.
- [ ] Capture du rollback vers v1.
- [ ] Capture du retour vers v2.

## Évaluation — Partie 8 : interface personnalisée
- [ ] Capture de l'interface avant personnalisation.
- [ ] Capture de l'interface après personnalisation.
- [ ] Capture du test volontairement échoué après changement du titre.
- [ ] Capture du test corrigé et du pipeline redevenu vert.
- **Personnalisation réalisée :** [Couleur, bandeau, sous-titre, bulles, message d'accueil, titre et modification personnelle.]

## Évaluation — Partie 9 : questions de synthèse

### 1. Pourquoi le fichier du modèle n'est-il pas dans Git ?
Un modèle GGUF pèse environ 2 Go. Le stocker dans Git alourdirait fortement le dépôt et l'historique. Git contient donc sa description (nom, version, URI S3, SHA-256 et prompt système), tandis que le binaire est conservé dans le registre S3.

### 2. À quoi sert SHA-256 ?
L'empreinte permet de vérifier que le fichier téléchargé est identique à celui attendu. Si un objet S3 est remplacé sans mettre à jour `deploy/modele.env`, l'empreinte ne correspond plus : le déploiement est interrompu avant la modification de la configuration active. SHA-256 vérifie l'intégrité, mais ne prouve pas à lui seul l'identité de l'auteur du fichier.

### 3. Pourquoi générer une URL d'envoi dans CloudShell plutôt que mettre des identifiants AWS dans Colab ?
Une URL pré-signée donne un accès temporaire et limité à une opération précise sur un objet S3. Colab n'a donc pas besoin de recevoir des clés AWS permanentes ou des identifiants de session. Cela réduit l'exposition des identifiants et la portée d'un éventuel incident.

### 4. À quoi sert le versionnage S3 si le chemin contient déjà v1 ou v2 ?
Les dossiers `v1` et `v2` organisent les versions logiques du projet. Le versionnage S3 conserve en plus les anciennes versions d'un même objet si sa clé est écrasée ou supprimée accidentellement. Il apporte une possibilité de récupération indépendante du nom de version choisi dans le projet.

### 5. Pourquoi le retour à v1 est-il rapide ? Que prévoir pour 20 versions ?
Le modèle v1 est déjà présent dans Ollama : le script le détecte et évite de le télécharger et de le recréer. Avec 20 versions, il faut gérer l'espace disque, mesurer l'usage, définir une politique de rétention et supprimer uniquement les modèles devenus inutiles après vérification qu'ils ne sont plus utilisés. Il faut également prévoir une capacité disque suffisante.

## Bonus A — Bascule directe
- [ ] Capture d'une réponse signée v1.
- [ ] Capture d'une réponse signée v2.
- [ ] Explication du modèle actif après un commit ne modifiant pas `deploy/modele.env`.
- [ ] Explication de l'intérêt d'une bascule par commit en production.

## Bonus B — Fine-tuning personnel Colab
- [ ] Notebook Colab exécuté ajouté dans `rendu/`.
- [ ] Sorties du notebook montrant `SOURCE = "perso"`, les faits et les refus.
- [ ] Sorties des époques et perte finale.
- [ ] Même empreinte SHA-256 dans le notebook, l'historique Git de `deploy/modele.env` et ce rendu.
- [ ] Capture de l'objet S3 et de sa date de dépôt.
- [ ] Capture du pipeline confirmant le SHA-256.
- [ ] Capture de l'assistant répondant sur le sujet personnel.

**Empreinte v2 personnelle :** [À compléter après exécution réelle dans Colab.]

---

## Journal de réalisation

| Date | Action | Résultat vérifié | Preuve |
|---|---|---|---|
| [date] | Préparation du dépôt et du rendu | Branche de travail créée | Historique Git |
| [date] | [Action AWS / Colab / pipeline] | [Résultat réel] | [Capture ou lien] |
