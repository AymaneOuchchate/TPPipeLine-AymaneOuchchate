# TP Intégration Slack

- **Auteur** Aymane Ouchchate
- **Projet** `TPPipeLine-AymaneOuchchate`
- **Branche** `SlackPipeLine-OuchchateAymane`

## Mise en œuvre

Le job Jenkins récupère la branche GitHub, compile le projet Java, exécute les tests JUnit, lance le JAR et l’archive. En fin d’exécution, il prépare une notification qui indique le job, le numéro du build, son statut et le lien vers la page Jenkins.

Le fichier `slack-notification.json` est archivé à chaque exécution. Le paramètre `SEND_SLACK` déclenche l’envoi au canal associé au webhook. Jenkins fournit son URL depuis l’identifiant **Secret text** `slack-webhook-tp`. Le dépôt et les journaux ne contiennent pas cette URL. Un envoi réussi exige une réponse `ok` de Slack.

## Configuration Jenkins

Configurer un job **Pipeline script from SCM** sur le dépôt et la branche `*/SlackPipeLine-OuchchateAymane`. Le script utilise l’agent Docker `maven-docker-tp`, équipé de Java 21, Maven, Git et `curl`. Laisser `SEND_SLACK` décoché pour vérifier la compilation et l’aperçu. Pour tester l’envoi, configurer le webhook entrant du canal d’essai, enregistrer l’identifiant Jenkins et démarrer le build avec `SEND_SLACK` activé.

## Résultats

Le compte rendu de l’exécution Jenkins sera complété après vérification du build. L’envoi en conditions réelles nécessite un canal Slack et son webhook.

[Documentation Slack sur les webhooks entrants](https://docs.slack.dev/messaging/sending-messages-using-incoming-webhooks/)
