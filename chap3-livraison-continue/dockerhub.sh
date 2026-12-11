#!/usr/bin/env bash
# Atelier Chap 3 - Partie III (questions 18 à 20) : envoi de l'image sur DockerHub
# Prérequis (Q16-Q17, à faire dans le navigateur) :
#   - compte sur https://hub.docker.com
#   - Account settings > Personal access tokens > Generate new token, droits "Read & Write"
# Usage : DOCKERHUB_USER=monlogin bash dockerhub.sh      (le jeton est demandé, il n'est pas affiché)
set -euo pipefail

: "${DOCKERHUB_USER:?Définissez DOCKERHUB_USER=votre_login_dockerhub}"
LOCAL_IMAGE=guidaramohamedhedi-4ssa6-alpine
REMOTE_IMAGE="$DOCKERHUB_USER/$LOCAL_IMAGE:1.0"   # Q18 : votrelogindockerhub/<même nom>:1.0

echo "== Q18 : renommage (tag) =="
docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE"
docker images | grep -E "guidaramohamedhedi"

echo "== Q19 : connexion avec le jeton puis push =="
read -rsp "Collez votre Personal access token DockerHub : " DOCKERHUB_TOKEN; echo
echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USER" --password-stdin
docker push "$REMOTE_IMAGE"

echo "== Q20 : vérifier sur https://hub.docker.com/r/$DOCKERHUB_USER/$LOCAL_IMAGE/tags =="
