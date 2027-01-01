# Rendu — évaluation

## État des labs

Les éléments disponibles pour les labs 4 à 7 figurent dans les sections suivantes. Les quatre rappels du Lab 7 sont présentés avec les résultats de la nouvelle évaluation.

## Modèle Polytechnique — v1 et v2 (évaluation obligatoire)

Le tableau ci-dessous concerne uniquement l’assistant Polytechnique entraîné sur le jeu du cours. Il ne concerne pas Boutique Atlas.

- [Notebook Colab Polytechnique — source](https://colab.research.google.com/github/oussama12358/llm-lab/blob/evaluation-verified-work/finetune/fine_tuning_colab.ipynb)
- [Notebook exécuté — sorties v1 et v2](rendu/fine_tuning_execute.ipynb)
- ![Sorties d’entraînement v1](rendu/polytechnique-v1-entrainement.png)
- ![Sorties d’entraînement v2](rendu/polytechnique-v2-entrainement.png)

Une Tesla T4 de 14,6 Go a été utilisée. Le jeu du cours contient 58 faits, 232 exemples d’entraînement et 58 questions de test. Les faits doivent être validés par l’école avant usage réel.

| Mesure — assistant Polytechnique | Base | v1 | v2 |
| --- | --- | --- | --- |
| Rappel lexical moyen sur 10 questions | 30,8 % | 91,2 % | 95,0 % |
| Questions au seuil de 80 % | 0/10 | 9/10 | 9/10 |
| Perte initiale à finale | — | 1,440 à 0,002 | 1,486 à 0,002 |
| Mémoire maximale | — | 10,9 Go | 6,9 Go |

Les deux entraînements ont été exécutés séparément pendant 6 époques. Pour v2, le lot était de 2 et le taux d’apprentissage de 0,0001, avec checkpointing des gradients. Le rappel lexical ne garantit pas l’exactitude factuelle.

## Registre et exports

Les deux exports Q4_K_M ont un en-tête GGUF. Le registre S3 existant `llm-lab-modeles-403213001826` a le versionnage activé.

| Version | Clé S3 | SHA-256 |
| --- | --- | --- |
| v1 | `mon-assistant/v1/model.gguf` | `80cbd4f03fa182e459378d762110ba6910563b8a4aac0e724df5fbb6dac2b0e4` |
| v2 | `mon-assistant/v2/model.gguf` | `c2fb74955ed76c95f454e663ffc57460ffb17ffee0a681589eb40f1bdbe6452f` |

Chaque fichier contient 2 019 377 312 octets. Les empreintes sont utilisées par le pipeline pour vérifier les téléchargements.

[Résultat de la vérification S3 du versionnage et des dates de dépôt](rendu/registre-s3-20261229.json).

![Console S3 — versionnage activé](rendu/s3-versionnage-console.png)

## Déploiement et retour arrière

Les exécutions du pipeline ont réussi dans cet ordre

1. [Déploiement v1](https://github.com/oussama12358/llm-lab/actions/runs/52537952024)
2. [Déploiement v2](https://github.com/oussama12358/llm-lab/actions/runs/52539585220)
3. [Retour à v1](https://github.com/oussama12358/llm-lab/actions/runs/52540110587)
4. [Retour à v2](https://github.com/oussama12358/llm-lab/actions/runs/52540534314)

La réponse de santé a confirmé le modèle prêt. La version en service après restauration est v2. Les profils v1 et v2 permettent également de changer de modèle sur l’instance.

[Exécution du pipeline après ajout des profils](https://github.com/oussama12358/llm-lab/actions/runs/52541097130)

![Journal du déploiement v2 — vérification SHA-256](rendu/pipeline-v2-sha256.png)

## Interface et tests

Le titre, le bandeau, la couleur principale et le message de bienvenue ont été personnalisés pour Assistant Polytechnique Sousse. L’interface affiche le modèle associé aux réponses. Deux tests locaux ont réussi, ainsi que les tests du pipeline.

La bascule directe des profils et les réponses de santé ont été vérifiées. Une requête sans code d’accès a été refusée.

## Preuves des labs 4 à 7

- ![Lab 4 — Sorties CloudFormation](rendu/lab4-cloudformation-sorties.png)
- ![Lab 5 — Historique GitHub Actions](rendu/lab5-actions-historique.png)
- ![Lab 6 — Réponse sur l’adresse de l’école avec le modèle actuel](rendu/lab6-adresse-modele-actuel.png)
- ![Lab 7 — Réponse RAG sur les frais](rendu/lab7-rag-frais.png)
- ![Lab 7 — Réponse RAG sur le TEF](rendu/lab7-rag-tef.png)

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

## Bonus A — bascule directe entre v1 et v2

- ![Réponse avec v1](rendu/bonus-a-v1.png)
- ![Réponse avec v2](rendu/bonus-a-v2.png)
- ![Session directe — réponse v2](rendu/bonus-a-v2-session-directe.png)
- ![Même session — bascule vers v1 sans rechargement](rendu/bonus-a-bascule-directe.png)

Après la bascule de retour, la dernière vérification de santé indiquait `mon-assistant:v2`. Le profil v2 avait été restauré. Les commits de documentation sur `evaluation-verified-work` ne déclenchent pas le déploiement automatique configuré pour `main`.

En production, une bascule par commit conserve la configuration choisie dans Git, permet de relire les changements et fournit un historique des déploiements et retours arrière.

## Bonus B — fine-tuning Colab supplémentaire : Boutique Atlas

Cette expérience est distincte des versions v1/v2 obligatoires de Polytechnique. Le notebook Boutique est un fichier séparé : [ouvrir dans Colab](https://colab.research.google.com/github/oussama12358/llm-lab/blob/evaluation-verified-work/finetune/boutique_personnalisee_colab.ipynb). Il charge `lamini/product-catalog-questions`, un catalogue public sous CC BY 4.0 construit à partir du jeu Instacart de Kaggle. Il sélectionne au maximum 300 produits, avec séparation par produit entre entraînement et test. Ce catalogue décrit des produits publics, pas les stocks, prix ou politiques d’une boutique réelle. Si l’enseignant exige des données propres à une boutique réelle pour le bonus B, cette expérience ne suffit pas à le démontrer. Les sorties visibles dans Colab indiquent 27 443 lignes brutes, 300 produits uniques retenus (240 entraînement, 60 test), et une Tesla T4 de 14,6 Go. Le fine-tuning LoRA a été exécuté pendant 6 époques. Les pertes moyennes affichées étaient de 1,096, 0,619, 0,293, 0,111, 0,040 et 0,017, avec 13,4 Go de mémoire GPU maximale rapportée.

Sur les 10 premières questions de test, le rappel lexical est passé de 2,3 % avant à 37,7 % après l’entraînement ; aucune réponse n’a atteint 80 %. Ce résultat montre un apprentissage, mais la qualité mesurée reste insuffisante pour présenter le modèle comme prêt pour les clients.

Colab a affiché l’export quantifié `/content/boutique-atlas-catalogue-q4_k_m.gguf`, taille 2 019 377 312 octets. La cellule de validation a confirmé l’en-tête GGUF et affiché le SHA-256 `bb813c4c09b50badfd348a73f21803718aac1d7d5dc681edb0237db749c34095`.

Le fichier présent sur le poste local a la même taille. Son SHA-256 calculé localement est `73d4d996f80ca793bbdd815e47500971b28dcabc6d84193623d0be0b9c1987c9`, différent de la valeur affichée dans la sortie Colab ci-dessus. Il ne faut donc pas associer ces deux empreintes au même export sans revérifier la sortie Colab correspondant au fichier téléchargé.

Le registre S3 contient deux objets de cette taille, `boutique-atlas/boutique-atlas-catalogue-q4_k_m.gguf` et `boutique-atlas/v1/boutique-atlas-catalogue-q4_k_m.gguf`. Pour l’objet sans `/v1`, l’ETag S3 correspond au MD5 calculé sur le fichier local (`055d87aa73021f0d40e9d01645b70a66`), ce qui confirme le transfert de ces mêmes octets avec le contrôle MD5. Pour l’objet sous `/v1`, la liste S3 indique un transfert multipart et un checksum CRC64NVME, mais sa valeur n’est pas disponible dans le relevé consulté ; l’identité exacte avec le fichier local reste à vérifier. Aucun déploiement Boutique Atlas n’a été exécuté. L’accès SSM au contrôle était indisponible.
