# Rendu — évaluation

## État des labs

Les éléments disponibles pour les labs 4 à 7 figurent dans les sections suivantes. Les quatre rappels du Lab 7 sont présentés avec les résultats de la nouvelle évaluation.

## Entraînement et évaluation dans Colab

[Notebook Colab exécuté — v1 et v2](https://github.com/oussama12358/llm-lab/blob/evaluation-verified-work/rendu/fine_tuning_execute.ipynb)

Une Tesla T4 de 14,6 Go a été utilisée. Le jeu du cours contient 58 faits, 232 exemples d’entraînement et 58 questions de test. Les faits doivent être validés par l’école avant usage réel.

| Mesure | Base | v1 | v2 |
| --- | --- | --- | --- |
| Rappel lexical moyen sur 10 questions | 30,8 % | 91,2 % | 95,0 % |
| Questions au seuil de 80 % | 0/10 | 9/10 | 9/10 |
| Perte initiale à finale | — | 1,440 à 0,002 | 1,486 à 0,002 |
| Mémoire maximale | — | 10,9 Go | 6,9 Go |

Les deux entraînements ont été exécutés séparément pendant 6 époques. Pour v2, le lot était de 2 et le taux d’apprentissage de 0,0001, avec checkpointing des gradients. Le rappel lexical ne garantit pas l’exactitude factuelle.

### Preuves du bonus B

- [Sorties de l’entraînement v1](rendu/bonus-b-notebook-v1.png)
- [Sorties de l’entraînement v2](rendu/bonus-b-notebook-v2.png)
- [Notebook boutique dans Colab](https://colab.research.google.com/github/oussama12358/llm-lab/blob/evaluation-verified-work/finetune/boutique_personnalisee_colab.ipynb)

Les captures historiques de ce notebook documentent un entraînement précédent sur 43 faits fictifs de démonstration (172 exemples d’entraînement et 43 questions de test). Sur la Tesla T4, six époques ont alors été exécutées. La perte moyenne par époque était de 1,212, 0,129, 0,038, 0,013, 0,001 et 0,001. La mémoire maximale rapportée était de 9,2 Go. Le rappel lexical sur les 10 questions mesurées est passé de 38,0 % avant l’entraînement à 100,0 % après, de 0/10 à 10/10 réponses au seuil de 80 %.

Le notebook a depuis été modifié pour charger `lamini/product-catalog-questions`, un catalogue public sous CC BY 4.0 construit à partir du jeu Instacart de Kaggle. Il sélectionne au maximum 300 produits, avec séparation par produit entre entraînement et test. Le catalogue décrit des produits publics, pas les stocks, prix ou politiques d’une boutique réelle.

#### Exécution sur le catalogue public

Les sorties visibles dans Colab indiquent 27 443 lignes brutes, 300 produits uniques retenus (240 entraînement, 60 test), et une Tesla T4 de 14,6 Go. Le fine-tuning LoRA a été exécuté pendant 6 époques. Les pertes moyennes affichées étaient de 1,095, 0,620, 0,294, 0,112, 0,040 et 0,018, avec 13,4 Go de mémoire GPU maximale rapportée.

Sur les 10 premières questions de test, le rappel lexical est passé de 2,3 % avant à 37,2 % après l’entraînement ; aucune réponse n’a atteint 80 %. Ce résultat montre un apprentissage, mais la qualité mesurée reste insuffisante pour présenter le modèle comme prêt pour les clients.

Colab a affiché l’export quantifié `/content/boutique-atlas-catalogue-q4_k_m.gguf`, taille 2 019 377 312 octets. La cellule de validation a confirmé l’en-tête GGUF et affiché le SHA-256 `5d2b02656ca968bb8914536903ce821114e595cfb6968165ea820ee601b068fd`. L’export et ces sorties sont confirmés dans l’exécution Colab ; leur disponibilité après la session Colab reste à vérifier. Le modèle n’a pas été transféré au registre S3 ni déployé.

La fusion de l’adaptateur et l’export GGUF f16 vers `/content/f16.gguf` figurent dans les sorties enregistrées du notebook. La sortie finale de la quantification Q4_K_M n’est pas présente. La cellule SHA-256 a échoué avec `NameError: SORTIE is not defined` après une réinitialisation du runtime. Le T4 est de nouveau connecté sous le compte Colab choisi, mais l’espace de fichiers de cette nouvelle session ne contient que `sample_data`. L’adaptateur et les exports ne sont donc pas disponibles dans le runtime courant. Le GGUF Q4, son checksum et tout éventuel transfert S3 restent à vérifier.

Ces faits sont fictifs et servent à tester le notebook. Ils ne constituent pas un jeu de données personnel vérifié pour une boutique réelle. Le résultat de 100 % concerne 10 questions d’un petit jeu synthétique et ne démontre pas l’exactitude sur des informations réelles.

## Registre et exports

Les deux exports Q4_K_M ont un en-tête GGUF. Le registre S3 existant `llm-lab-modeles-403213001826` a le versionnage activé.

| Version | Clé S3 | SHA-256 |
| --- | --- | --- |
| v1 | `mon-assistant/v1/model.gguf` | `80cbd4f03fa182e459378d762110ba6910563b8a4aac0e724df5fbb6dac2b0e4` |
| v2 | `mon-assistant/v2/model.gguf` | `c2fb74955ed76c95f454e663ffc57460ffb17ffee0a681589eb40f1bdbe6452f` |

Chaque fichier contient 2 019 377 312 octets. Les empreintes sont utilisées par le pipeline pour vérifier les téléchargements.

[Résultat de la vérification S3 du versionnage et des dates de dépôt](rendu/registre-s3-20261229.json).

[Console S3 — versionnage activé](rendu/s3-versionnage-console.png).

## Déploiement et retour arrière

Les exécutions du pipeline ont réussi dans cet ordre

1. [Déploiement v1](https://github.com/oussama12358/llm-lab/actions/runs/52537952024)
2. [Déploiement v2](https://github.com/oussama12358/llm-lab/actions/runs/52539585220)
3. [Retour à v1](https://github.com/oussama12358/llm-lab/actions/runs/52540110587)
4. [Retour à v2](https://github.com/oussama12358/llm-lab/actions/runs/52540534314)

La réponse de santé a confirmé le modèle prêt. La version en service après restauration est v2. Les profils v1 et v2 permettent également de changer de modèle sur l’instance.

[Exécution du pipeline après ajout des profils](https://github.com/oussama12358/llm-lab/actions/runs/52541097130)

[Journal du déploiement v2 — vérification SHA-256](rendu/pipeline-v2-sha256.png).

## Interface et tests

Le titre, le bandeau, la couleur principale et le message de bienvenue ont été personnalisés pour Assistant Polytechnique Sousse. L’interface affiche le modèle associé aux réponses. Deux tests locaux ont réussi, ainsi que les tests du pipeline.

La bascule directe des profils et les réponses de santé ont été vérifiées. Une requête sans code d’accès a été refusée.

### Preuves du bonus A

- [Réponse avec v1](rendu/bonus-a-v1.png)
- [Réponse avec v2](rendu/bonus-a-v2.png)
- [Session directe — réponse v2](rendu/bonus-a-v2-session-directe.png)
- [Même session — bascule vers v1 sans rechargement](rendu/bonus-a-bascule-directe.png)

Après la bascule de retour, la dernière vérification de santé indiquait `mon-assistant:v2`. Le profil v2 avait été restauré. Les commits de documentation sur `evaluation-verified-work` ne déclenchent pas le déploiement automatique configuré pour `main`.

En production, une bascule par commit conserve la configuration choisie dans Git, permet de relire les changements et fournit un historique des déploiements et retours arrière.

## Preuves des labs 4 à 7

- [Lab 4 — Sorties CloudFormation](rendu/lab4-cloudformation-sorties.png)
- [Lab 5 — Historique GitHub Actions](rendu/lab5-actions-historique.png)
- [Lab 6 — Réponse sur l’adresse de l’école avec le modèle actuel](rendu/lab6-adresse-modele-actuel.png)
- [Lab 7 — Réponse RAG sur les frais](rendu/lab7-rag-frais.png)
- [Lab 7 — Réponse RAG sur le TEF](rendu/lab7-rag-tef.png)

### Mesures du Lab 7 — nouvelle exécution du 29 décembre 2026

Les deux modèles ont été évalués sur les 58 questions de `finetune/test.jsonl`, chacun avec et sans RAG. Les 232 réponses uniques ont été vérifiées. Le calcul utilise le rappel lexical de `finetune/evaluer.py`, avec une température de 0 et une limite de 200 tokens.

| Modèle | Sans RAG | Avec RAG |
| --- | --- | --- |
| `llama3.2:3b` | 19,4 % | 56,7 % |
| `eps-assistant:latest` | 88,3 % | 89,9 % |

[Scores par question](rendu/lab7-evaluation-20261229.json). Le RAG utilise les passages et le seuil configurés dans l’application. Le rappel lexical ne mesure pas à lui seul l’exactitude des réponses. Ces résultats proviennent de cette nouvelle exécution. Les mesures Colab ci-dessus correspondent à une évaluation différente.

Aucune fusion dans `main` n’a été effectuée.

## Partie 9 — Questions de synthèse

1. Le modèle pèse environ 2 Go par version. Git conserve les scripts et `deploy/modele.env`, qui indique le chemin S3, la version et l’empreinte attendue.
2. SHA-256 permet de comparer le fichier téléchargé à celui attendu. Si l’empreinte diffère, le script doit interrompre le déploiement avant la création du modèle.
3. L’URL d’envoi temporaire permet à Colab de transférer le fichier vers l’emplacement prévu sans enregistrer les identifiants AWS dans le notebook.
4. Les chemins v1 et v2 organisent les versions applicatives. Le versionnage S3 conserve aussi les révisions successives d’une même clé.
5. Le script réutilise un modèle déjà présent dans Ollama, ce qui accélère un retour arrière. Avec 20 versions, il faudrait suivre les empreintes, l’espace disque, les versions encore utilisées et une politique de rétention.
