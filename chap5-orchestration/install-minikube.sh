#!/usr/bin/env bash
# Atelier Chap 5 - Section 1, partie II (questions 7 à 14) : Minikube + kubectl (Linux x86-64)
# Usage : bash install-minikube.sh
set -euo pipefail
cd /tmp

echo "== Q7 : Minikube (https://minikube.sigs.k8s.io/docs/start/ : Linux, x86-64, Stable, Binary download) =="
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
rm -f minikube-linux-amd64

echo "== Q8 =="
minikube version

echo "== Q9 : kubectl (https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/) =="
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

echo "== Q10 : nettoyage + vérification =="
rm -f kubectl
kubectl version --client

echo "== Démarrage du cluster (driver docker) =="
minikube start --driver=docker

echo "== Q11 =="
kubectl get nodes
echo "== Q12 =="
kubectl get namespaces
echo "== Q13 : espace de noms système de minikube = kube-system =="
kubectl get pods -n kube-system
echo "== Q14 : pod api-server =="
kubectl describe pod kube-apiserver-minikube -n kube-system | grep -E "^Name:|^Status:|PodScheduled"
