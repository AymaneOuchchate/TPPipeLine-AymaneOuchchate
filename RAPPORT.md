# Rapport du TP Jenkins Pipeline

**Étudiant :** Aymane Ouchchate  
**Dépôt demandé :** TPPipeLine-AymaneOuchchate  
**Date :** 17 novembre 2026

## 1. Objectif

L'objectif est d'automatiser la construction et la validation d'un projet Java
avec Jenkins. Le script de pipeline est versionné dans un fichier `Jenkinsfile`,
ce qui permet de conserver les étapes de construction avec le code source.

## 2. Application et outils

Le projet utilise Java 21, Maven et JUnit 5. Une calculatrice implémente
l'addition, la soustraction, la multiplication et la division. La division par
zéro et les dépassements de capacité entière sont explicitement rejetés.
Une classe principale permet d'exécuter une démonstration depuis le JAR généré.

## 3. Fonctionnement de la pipeline

La pipeline commence par récupérer une copie propre du dépôt Git. Elle affiche
les versions des outils puis compile les sources. Elle lance ensuite les tests
et publie les rapports XML Surefire grâce au plugin JUnit de Jenkins.
Après réussite, Maven produit le JAR, Jenkins l'exécute puis l'archive avec une
empreinte permettant d'identifier l'artefact. Une erreur de compilation ou de
test empêche la livraison de l'artefact.

Les commandes sont adaptées à Windows et Linux. Le job limite sa durée à
15 minutes et conserve dix exécutions. La configuration GitHub est décrite dans
le README ; les identifiants éventuels sont enregistrés dans Jenkins.

## 4. Vérification locale

La commande `mvn -B -ntp clean verify` a été exécutée avec Java 21.0.11 et Maven
3.9.12 : **BUILD SUCCESS**, **12 tests**, **0 échec**, **0 erreur**, **0 ignoré**.
Le JAR produit est `target/jenkins-pipeline-1.0.0.jar`.
Cette vérification locale est distincte de l'exécution du Jenkinsfile.

## 5. Preuves et remise

Une instance locale Jenkins **2.580.2** a exécuté le Jenkinsfile depuis Git,
sur la branche `main`, révision `747bf1013b8b84585fdda728a35ed762040e0979`.
Le build **n° 1** s'est terminé avec **SUCCESS** en **44 secondes** :
les **12 tests ont réussi**, le JAR a été exécuté et archivé avec son empreinte.

Trois captures réelles sont intégrées au README : vue des étapes avec l'artefact,
résultats JUnit et fin du journal `Finished: SUCCESS`. Les fichiers se trouvent
dans `docs/captures/`.

La validation utilise un dépôt Git local. La publication sous le nom
`TPPipeLine-AymaneOuchchate`, la configuration du checkout GitHub et la remise
du lien sur Google Classroom restent à effectuer avec les accès du compte étudiant.

## 6. Bilan

Le TP illustre une chaîne d'intégration continue reproductible : récupération
du code, compilation, validation automatique, création et conservation d'un
livrable. Le Jenkinsfile permet de réutiliser ces étapes après chaque modification.
