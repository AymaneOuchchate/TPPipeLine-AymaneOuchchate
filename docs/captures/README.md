# Captures Jenkins

Captures réelles du build **n° 1** du job **TPPipeLine-AymaneOuchchate**,
exécuté le **17 novembre 2026** avec **Jenkins 2.580.2**.

| Fichier | Preuve |
| --- | --- |
| `01-pipeline-success.jpg` | Build réussi, étapes en vert et JAR archivé |
| `02-tests-junit.jpg` | 12 tests réussis, aucun échec ni test ignoré |
| `03-console-success.jpg` | Archivage et fin du journal `Finished: SUCCESS` |

La pipeline a récupéré la révision Git
`747bf1013b8b84585fdda728a35ed762040e0979` de la branche `main` dans le dépôt local.
Les commandes de compilation, de test, de packaging et d'exécution ont réellement
été lancées par Jenkins ; il ne s'agit pas de captures simulées.

Ces preuves valident le Jenkinsfile et le projet depuis Git local. Elles ne
prouvent pas une publication ou une récupération depuis GitHub : après création
du dépôt distant, configurer son URL dans Jenkins selon le README.
