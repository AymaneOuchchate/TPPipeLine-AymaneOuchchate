# Déploiement et préparation des artefacts

Le frontend affiche l’état de l’API Java et de PostgreSQL. L’API vérifie la connexion en exécutant `SELECT 1`. Docker Compose expose le frontend sur `127.0.0.1:8088`. L’API et PostgreSQL communiquent sur le réseau interne.

## Organisation

- `frontend-repo` contient la page, le relais HTTP, le Dockerfile et le pipeline frontend.
- `backend-repo` contient le projet Maven, le Dockerfile et le pipeline backend.
- `infra-deploy-repo` contient le fichier Compose et le pipeline qui lance les deux builds et déploie leurs images.

Les trois composants peuvent être séparés en dépôts. Avec le dépôt GitHub fourni, ils restent dans trois dossiers et chaque job pointe vers son propre Jenkinsfile.

## Configuration Jenkins

Créer deux dépôts d’images Docker Hub, `tp-deploiement-frontend` et `tp-deploiement-backend`, dans le compte ou l’organisation qui publie les images. Dans Jenkins, ajouter le compte et son jeton Docker Hub comme identifiant de type « Username with password » nommé `dockerhub-creds`. Ajouter le mot de passe de la base comme secret de type « Secret text » nommé `tp-postgres-password`. Pour un volume PostgreSQL existant, ce secret doit correspondre au mot de passe déjà configuré sur la base.

| Job Jenkins | Chemin du script dans le dépôt GitHub | Agent |
| --- | --- | --- |
| `tp-frontend` | `frontend-repo/Jenkinsfile` | `tp-docker` |
| `tp-backend` | `backend-repo/Jenkinsfile` | `tp-docker` |
| `tp-release` | `infra-deploy-repo/Jenkinsfile` | `tp-deploy` |

Configurer les trois jobs Pipeline avec la même branche Git pour ce dépôt. Les agents sont Linux. Les agents de build disposent de Git et Docker. L’agent de déploiement dispose aussi de Docker Compose et accède au moteur Docker de la machine cible.

Lancer `tp-release` avec le nom du compte Docker Hub. Le job récupère le commit Git et génère un tag commun de forme `rel-<numéro>-<commit>`. Il attend la publication des deux images avant de lancer Compose et de vérifier la réponse de l’API depuis le conteneur frontend. Chaque exécution utilise les deux images de la même version. Par défaut, le job publie le frontend sur le port 8089 et le script de vérification locale sur le port 8088.

## Vérification

La page locale est accessible à `http://127.0.0.1:8088/` et l’API à `http://127.0.0.1:8088/api/status`. Quand PostgreSQL répond, l’API renvoie HTTP 200 et `"database":"connected"`. Un arrêt de la base provoque HTTP 503. Pour examiner les services et leurs journaux sur l’hôte de déploiement, utiliser `docker compose --project-name tp-deploiement ps` et `docker compose --project-name tp-deploiement logs` depuis le dossier d’infrastructure, avec les mêmes variables que celles utilisées pour le déploiement.

## Déploiement de vérification avec un registre local

Depuis la racine du projet, sous PowerShell avec Docker Desktop lancé, construire les deux images et exécuter le script suivant.

```powershell
docker build -t tp-deploiement-frontend:local frontend-repo
docker build -t tp-deploiement-backend:local backend-repo
.\infra-deploy-repo\publish-local.ps1
```

Le script publie les deux images avec le même tag sur `127.0.0.1:5000`, les récupère par Compose et vérifie la réponse HTTP et la version déployée. Le projet de vérification utilise PostgreSQL 16 Alpine. Le fichier secret `.env.local` est généré automatiquement et ignoré par Git. Les données restent dans le volume `tp-deploiement-local_postgres_data`.
