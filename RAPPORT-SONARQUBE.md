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

La compilation et les 12 tests JUnit ont réussi. Le résultat de l’analyse SonarQube reste à confirmer après configuration de l’autorisation pour ce projet.
