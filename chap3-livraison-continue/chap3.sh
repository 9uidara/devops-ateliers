#!/usr/bin/env bash
# Atelier Chap 3 - Livraison continue : questions 4 à 15 (après install-docker.sh + reconnexion)
# Usage : bash chap3.sh
set -euo pipefail

IMAGE=guidaramohamedhedi-4ssa6-alpine          # Q11 : nomprenom-classe-alpine (minuscules obligatoires)
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "== Q4 : docker ps (sans sudo) =="
docker ps

echo "== Q5 : image de démonstration hello-world =="
docker run hello-world

echo "== Q6 : l'image hello-world a bien été téléchargée =="
docker images hello-world

echo "== Q7 : dossier ~/chap3 =="
mkdir -p ~/chap3
cd ~/chap3

echo "== Q8-Q10 : Dockerfile basé sur alpine =="
cp "$SRC_DIR/Dockerfile" ~/chap3/Dockerfile
cat Dockerfile

echo "== Q11 : construction de l'image $IMAGE (le '.' = emplacement du Dockerfile) =="
docker build -t "$IMAGE" -f ~/chap3/Dockerfile ~/chap3

echo "== Q12 : l'image existe localement =="
docker images "$IMAGE"

echo "== Q13 : exécution d'un conteneur =="
docker run --name chap3-container "$IMAGE" || docker start -a chap3-container

echo "== Q14 : le conteneur n'est plus exécuté (liste vide) =="
docker ps --filter name=chap3-container

echo "== Q15 : il existe encore (statut Exited (0)) =="
docker ps -a --filter name=chap3-container
