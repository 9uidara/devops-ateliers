#!/usr/bin/env bash
# Atelier Chap 5 - Orchestration des conteneurs (à lancer dans Ubuntu)
#   bash chap5.sh compose            -> S1 Q1-Q4   (image mysql, image timesheet, docker compose up)
#   bash chap5.sh k8s-mysql          -> S2 Q1-Q12  (namespace chap5, PVC, déploiement + service mysql)
#   DOCKERHUB_USER=login bash chap5.sh k8s-app   -> S2 Q13-Q20 (push image 1.0, config, secret, déploiement, service)
#   bash chap5.sh port-forward       -> S2 Q23     (http://localhost:8083/timesheet-devops/...)
#   bash chap5.sh jenkins-access     -> S2 Q29     (droits docker + minikube pour l'utilisateur jenkins)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PROJECT=~/timesheet-project            # lien symbolique créé au chap 4 (Q2)
IMAGE=timesheet-guidaramohamedhedi-4ssa6
NS=chap5

case "${1:-}" in
  compose)
    echo "== S1 Q1 : dernière image mysql =="
    docker pull mysql:latest
    echo "== S1 Q2 : image $IMAGE (port exposé : server.port=8082 dans application.properties) =="
    grep server.port "$PROJECT/src/main/resources/application.properties"
    cd "$PROJECT"
    mvn clean package -DskipTests
    docker build -t "$IMAGE" .
    docker images "$IMAGE"
    echo "== S1 Q3 : docker compose (services mysqldb + timesheet, volume timesheetvol) =="
    cd "$HERE"
    docker compose up -d
    docker volume ls | grep timesheetvol
    echo "== S1 Q4 : démarrage de timesheet (attendre 'Started TimesheetDevopsApplication') =="
    sleep 20
    docker compose ps
    docker compose logs timesheet | tail -n 15
    ;;

  k8s-mysql)
    echo "== S2 Q1 : arrêt des services docker compose =="
    (cd "$HERE" && docker compose down)
    docker ps
    echo "== S2 Q2 : minikube =="
    minikube status >/dev/null 2>&1 || minikube start --driver=docker
    kubectl get nodes
    echo "== S2 Q3 : namespace chap5 =="
    kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -
    echo "== S2 Q4 : dossier ~/chap5 =="
    mkdir -p ~/chap5
    cp "$HERE"/k8s/*.yml ~/chap5/
    cd ~/chap5
    echo "== S2 Q5-Q6 : PVC 1Go =="
    kubectl apply -f mysql-pvc.yml -n "$NS"
    kubectl get pvc -n "$NS"
    kubectl get pv
    echo "== S2 Q7-Q8 : déploiement mysql-dep =="
    kubectl apply -f mysql-deployment.yml -n "$NS"
    kubectl get deployments -n "$NS"
    echo "== S2 Q9-Q10 : service mysql-serv =="
    kubectl apply -f mysql-service.yml -n "$NS"
    kubectl get services -n "$NS"
    echo "== S2 Q11 : pod mysql (READY 1/1, STATUS Running) =="
    kubectl wait --for=condition=available deployment/mysql-dep -n "$NS" --timeout=300s
    kubectl get pods -n "$NS" -l app=mysql
    echo "== S2 Q12 : logs ('ready for connections') =="
    kubectl logs deployment/mysql-dep -n "$NS" | tail -n 5
    ;;

  k8s-app)
    : "${DOCKERHUB_USER:?Définissez DOCKERHUB_USER=votre_login_dockerhub}"
    echo "== S2 Q13 : envoi de l'image sur DockerHub =="
    docker tag "$IMAGE" "$DOCKERHUB_USER/$IMAGE:1.0"
    docker login -u "$DOCKERHUB_USER"
    docker push "$DOCKERHUB_USER/$IMAGE:1.0"
    cd ~/chap5
    sed -i "s#9uidara#$DOCKERHUB_USER#" timesheet-deployment.yml
    echo "== S2 Q14-Q15 : ConfigMap =="
    kubectl apply -f timesheet-config.yml -n "$NS"
    kubectl get configmaps -n "$NS"
    echo "== S2 Q16-Q17 : Secret (base64) =="
    echo -n 'devops4ssa6' | base64
    kubectl apply -f timesheet-secret.yml -n "$NS"
    kubectl get secrets -n "$NS"
    echo "== S2 Q18 : déploiement timesheet-dep (2 répliques) =="
    kubectl apply -f timesheet-deployment.yml -n "$NS"
    kubectl get deployments -n "$NS"
    echo "== S2 Q19 : service timesheet-serv =="
    kubectl apply -f timesheet-service.yml -n "$NS"
    kubectl get services -n "$NS"
    echo "== S2 Q20 : 2 nouveaux pods =="
    kubectl rollout status deployment/timesheet-dep -n "$NS" --timeout=300s
    kubectl get pods -n "$NS" -l app=timesheet
    kubectl logs "$(kubectl get pods -n "$NS" -l app=timesheet -o name | head -n 1)" -n "$NS" | tail -n 5
    echo ">>> S2 Q21 : minikube service mysql-serv -n $NS --url   (garder le terminal ouvert, puis DBeaver)"
    ;;

  port-forward)
    echo "== S2 Q23 : http://localhost:8083/timesheet-devops/user/retrieve-user/1 (Ctrl+C pour arrêter) =="
    kubectl port-forward service/timesheet-serv 8083:8082 -n "$NS"
    ;;

  jenkins-access)
    echo "== S2 Q29 : droits docker pour jenkins =="
    sudo usermod -a -G docker jenkins
    echo "== S2 Q29 : accès de jenkins au cluster minikube =="
    sudo mkdir -p /var/lib/jenkins/.kube
    sudo cp -r ~/.minikube /var/lib/jenkins/
    sudo cp ~/.kube/config /var/lib/jenkins/.kube/config
    sudo sed -i "s#$HOME/.minikube#/var/lib/jenkins/.minikube#g" /var/lib/jenkins/.kube/config
    sudo chown -R jenkins:jenkins /var/lib/jenkins/.minikube /var/lib/jenkins/.kube
    sudo systemctl restart jenkins
    sudo -u jenkins kubectl get pods -n "$NS"
    ;;

  *)
    sed -n '2,8p' "$0"
    exit 1
    ;;
esac
