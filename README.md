# TP Jenkins Pipeline — Aymane Ouchchate

Dépôt attendu : **TPPipeLine-AymaneOuchchate**.

Ce TP met en place l'intégration continue d'une application Java : récupération
du code, compilation, tests JUnit, génération d'un JAR exécutable, exécution et
archivage dans Jenkins. La calculatrice sert de support aux tests automatisés.

## TP Intégration Slack

La branche `SlackPipeLine-OuchchateAymane` prépare une notification de fin de build pour Slack. L’aperçu est disponible dans les artefacts Jenkins. Le paramètre `SEND_SLACK` active l’envoi vers le canal associé au webhook. Le [rapport du TP Slack](RAPPORT-SLACK.md) décrit la configuration et les résultats.

![Build Slack nº 1 et notification archivée en mode aperçu](docs/captures/slack-pipeline.jpg)

![Compilation et publication des tests JUnit](docs/captures/slack-tests.jpg)

## TP Intégration SonarQube

La branche `SonarQubePipeLine-OuchchateAymane` ajoute l’analyse SAST avec SonarQube à ce projet Maven Java. Le build Jenkins nº 3 a compilé le projet, exécuté les 12 tests JUnit et validé le Quality Gate.

Le [rapport du TP SonarQube](RAPPORT-SONARQUBE.md) décrit la configuration, le périmètre de l’analyse et les résultats.

![Étapes du build Jenkins nº 3, dont l’analyse SAST](docs/captures/build-3-jenkins.jpg)

![Résultats SonarQube sur la branche du TP](docs/captures/build-3-sonarqube.jpg)

## Prérequis

- JDK **21** et Maven **3.9 ou supérieur**, accessibles dans le `PATH` de l'agent Jenkins.
- Git et accès à Maven Central pour télécharger les dépendances.
- Jenkins avec les plugins **Pipeline**, **Git**, **JUnit** et, pour la vue des étapes,
  **Pipeline: Stage View**.

L'agent peut fonctionner sous Windows ou Linux : le Jenkinsfile sélectionne
automatiquement les commandes `bat` ou `sh`. Aucun serveur de base de données
ni Docker n'est nécessaire.

## Compiler et exécuter localement

```sh
mvn -B -ntp clean verify
java -jar target/jenkins-pipeline-1.0.0.jar
```

La première commande compile, lance les 12 tests et construit le JAR.
Les tests couvrent les quatre opérations, les nombres négatifs, la division
fractionnaire, la division par zéro et les dépassements de capacité entière.

Si `java -version` ne montre pas Java 21, sélectionner le JDK avec `JAVA_HOME`
et ajouter son dossier `bin` en tête du `PATH` avant de lancer Maven.

## Pipeline Jenkins

| Étape | Action |
| --- | --- |
| Checkout | Nettoyage de l'espace de travail et `checkout scm` |
| Environnement | Affichage des versions Java et Maven |
| Compilation | `mvn -B -ntp clean compile` |
| Tests | `mvn -B -ntp test`, publication des rapports JUnit |
| Packaging | Construction du JAR après la réussite des tests |
| Execution | Lancement du JAR avec Java |
| Archivage | Conservation du JAR avec empreinte dans Jenkins |

Une commande en erreur interrompt la pipeline. Les rapports JUnit sont publiés
même si des tests échouent. Leur absence est une erreur. Les tests ne sont pas
relancés pendant le packaging, car ils viennent de réussir à l'étape précédente.
La durée maximale est de 15 minutes et les dix dernières exécutions sont conservées.

## Configurer le job depuis GitHub

1. Créer un dépôt GitHub vide nommé `TPPipeLine-AymaneOuchchate`.
2. Publier les fichiers de ce dossier à la racine du dépôt, y compris `Jenkinsfile`.
3. Dans Jenkins, créer un élément de type **Pipeline**.
4. Choisir **Pipeline script from SCM**, puis **Git**.
5. Renseigner l'URL HTTPS du dépôt et la branche `*/main`.
6. Pour un dépôt privé, sélectionner un identifiant GitHub stocké dans Jenkins.
7. Conserver **Script Path : Jenkinsfile**, enregistrer puis lancer **Build Now**.
8. Vérifier le statut `SUCCESS`, les 12 tests et le JAR archivé.

Exemple de publication depuis PowerShell, après création du dépôt et remplacement
de `VOTRE_COMPTE` par le compte GitHub destinataire :

```powershell
git init -b main
git add .
git commit -m "Ajout du TP Jenkins Pipeline"
git remote add origin https://github.com/VOTRE_COMPTE/TPPipeLine-AymaneOuchchate.git
git push -u origin main
```

Si le dépôt local est déjà initialisé, conserver son historique et passer les
commandes `git init` et `git commit` qui sont déjà réalisées.
Les fichiers générés, caches et données Jenkins locales sont exclus du dépôt.

## Captures d'exécution

Exécution réelle **n° 1**, le **17 novembre 2026**, sous **Jenkins 2.580.2** :
**SUCCESS**, **12 tests réussis**, JAR exécuté puis archivé, durée totale **44 s**.
Le job a récupéré le Jenkinsfile depuis le dépôt **Git local**, branche `main` ;
la publication et le checkout depuis GitHub restent à finaliser.

### Vue de la pipeline et artefact

![Pipeline Jenkins réussie et JAR archivé](docs/captures/01-pipeline-success.jpg)

### Résultats JUnit

![Les douze tests JUnit réussissent dans Jenkins](docs/captures/02-tests-junit.jpg)

### Fin du journal

![Journal Jenkins terminé avec Finished SUCCESS](docs/captures/03-console-success.jpg)

Le détail et les limites des preuves sont décrits dans
[docs/captures/README.md](docs/captures/README.md).

## Rapport

Le petit rapport est disponible au
[format Word avec les captures](Rapport_TP_JenkinsPipeline_AymaneOuchchate.docx)
pour le joindre dans Google Classroom, ainsi qu'au [format Markdown](RAPPORT.md).

## Remise

Après publication, ouvrir le dépôt sur GitHub pour vérifier les sources, le
Jenkinsfile, le rapport et les images. Envoyer ensuite l'URL du dépôt dans le
devoir Google Classroom concerné.

## Références

- [Syntaxe déclarative Jenkins](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [Publication des rapports JUnit](https://www.jenkins.io/doc/pipeline/steps/junit/)
