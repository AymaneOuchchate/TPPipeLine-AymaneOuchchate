# TP Intégration SonarQube

- **Auteur** Aymane Ouchchate
- **Projet** TPPipeLine-AymaneOuchchate
- **Branche de travail** `SonarQubePipeLine-OuchchateAymane`

## Configuration

Le projet Maven utilise Java 21 et la suite JUnit du dépôt. Jenkins récupère la branche, compile le projet, publie les résultats JUnit, construit et exécute le JAR. Le SonarScanner pour Maven envoie ensuite l’analyse au serveur local `sonarqube` sur le réseau Docker. Le pipeline attend le résultat du Quality Gate et archive la référence de l’analyse dans `target/sonar/report-task.txt`.

La clé du projet est `tppipeline-aymaneouchchate`. Jenkins injecte le jeton depuis l’identifiant de type **Secret text** `sonarqube-tppipeline-aymaneouchchate` uniquement pendant l’analyse. Le jeton est absent du dépôt et des journaux.

## Exécution locale

Dans un job Jenkins configuré pour lire le `Jenkinsfile` depuis Git, sélectionner la branche du TP et laisser `USE_LOCAL_BUNDLE` désactivé. Pour le job de vérification local, Jenkins a accès à un bundle de la branche dans le conteneur de l’agent Maven. Dans ce job, `USE_LOCAL_BUNDLE` sélectionne cette copie.

## Résultats

Le build Jenkins nº 3 du 20 décembre 2026 a compilé le projet, exécuté le JAR et terminé avec le statut `SUCCESS`. Les 12 tests JUnit ont réussi, sans échec, erreur ni test ignoré. SonarQube a validé le Quality Gate.

Le tableau de bord affiche 0 vulnérabilité, 0 bug, 0 point sensible et 5 problèmes de maintenabilité. SonarQube affiche une couverture de 0,0 % car le pipeline ne lui transmet aucun rapport de couverture JaCoCo. Les mesures concernent le code indexé et les règles actives du projet.

Le périmètre correspond au dépôt Java existant `TPPipeLine-AymaneOuchchate`, une calculatrice exécutée en ligne de commande. Le code analysé et ses résultats sont documentés tels qu’ils se présentaient lors du build nº 3.

- [Capture du pipeline Jenkins](docs/captures/build-3-jenkins.jpg)
- [Capture du Quality Gate SonarQube](docs/captures/build-3-sonarqube.jpg)

- [Résultats SonarQube](http://127.0.0.1:9000/dashboard?id=tppipeline-aymaneouchchate)
- [Build Jenkins nº 3](http://127.0.0.1:8080/job/SonarQube-TPPipeLine-AymaneOuchchate/3/stages/)
