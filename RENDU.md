# Rendu — état de travail

## État vérifié

- Les labs 4 à 7 sont considérés terminés selon le contexte fourni. Ils n’ont pas été refaits.
- Le registre S3 existait avec versioning activé lors du contrôle précédent. Aucun objet n’avait été retourné à ce moment-là.
- Colab a affiché une Tesla T4 de 14,6 Go.
- Les imports ont réussi avec transformers 4.57.6 et peft 0.21.3. Pip a signalé des conflits avec des paquets Colab non utilisés dans ces cellules.
- Le jeu de données du cours a fourni 58 faits, 232 exemples d’entraînement et 58 questions de test. Le fichier source indique que les faits doivent être validés par l’école avant usage réel.
- Le modèle de base a été chargé en float16, avec 6,0 Go alloués sur le GPU.

## Interface

Sur la branche `evaluation-verified-work`, le titre, la couleur principale, le bandeau et le message de bienvenue ont été personnalisés. Le test du titre a été adapté.

Tests locaux exécutés après modification

```text
pytest -q tests/test_api.py::test_page_accueil tests/test_api.py::test_health
2 passed, 1 warning
```

Le test du titre passait également avant la modification, car l’ancien titre contenait « LLM Lab ». Le test visuel dans un navigateur local n’a pas pu être confirmé.

## En cours et à vérifier

- Mesure de référence Colab terminée : rappel lexical moyen 30,8 % sur 10 questions, 0/10 au-dessus de 80 %, 51 s.
- v1 entraînée dans Colab : 6 époques, perte de 1,440 à 0,002, mémoire maximale 10,9 Go. Rappel lexical sur 10 questions : 91,2 % après entraînement, 9/10 au seuil de 80 %.
- Export Q4_K_M v1 : `/content/mon-assistant-q4_k_m.gguf`, 1,9 Go. SHA-256 `80cbd4f03fa182e459378d762110ba6910563b8a4aac0e724df5fbb6dac2b0e4`.
- Après deux erreurs CUDA, v2 a été entraînée indépendamment pendant 6 époques, avec un lot de 2, un taux de 0,0001 et le checkpointing des gradients. Perte de 1,486 à 0,002, mémoire maximale 6,9 Go. Adaptateur enregistré dans `/content/adapter_v2`.
- Évaluation v2 sur les mêmes 10 questions : rappel lexical 95,0 %, 9/10 au seuil de 80 %, contre 91,2 % et 9/10 pour v1. Le score lexical ne garantit pas l’exactitude factuelle.
- Export v2 Q4_K_M terminé dans Colab après reprise de la quantification. Le fichier validé contient 2 019 377 312 octets et porte l’en-tête GGUF. L’empreinte complète reste à reporter.
- Publication S3, configuration du modèle, déploiements et retours arrière non vérifiés à ce stade.
- Aucun changement fusionné dans `main`. Aucun déploiement AWS lancé dans cette session.

## Preuves à ajouter

Sorties des mesures Colab, empreintes des deux fichiers, inventaire S3 après publication, journaux du pipeline et vérification de l’interface en service.

## Correction du notebook

- La branche contient une correction du répartiteur TorchAO pour LoRA standard, sans désinstallation de paquet.
- La session Colab a exécuté un entraînement indépendant v2 après libération des tenseurs résiduels et activation du checkpointing des gradients.

## Partie 9 — Questions de synthèse

1. Le modèle pèse environ 2 Go par version. Git conserve les scripts et `deploy/modele.env`, qui indique le chemin S3, la version et l’empreinte attendue.
2. SHA-256 permet de comparer le fichier téléchargé à celui attendu. Si l’empreinte diffère, le script doit interrompre le déploiement avant la création du modèle.
3. L’URL d’envoi temporaire permet à Colab de transférer le fichier vers l’emplacement prévu sans enregistrer les identifiants AWS dans le notebook.
4. Les chemins v1 et v2 organisent les versions applicatives. Le versionnage S3 conserve aussi les révisions successives d’une même clé.
5. Le script réutilise un modèle déjà présent dans Ollama, ce qui accélère un retour arrière. Avec 20 versions, il faudrait suivre les empreintes, l’espace disque, les versions encore utilisées et une politique de rétention.
