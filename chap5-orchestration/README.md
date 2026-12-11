# Atelier Chapitre 5 : Orchestration des conteneurs (corrigé)

Guidara Mohamed Hedi, 4SSA6. Dans **Ubuntu (WSL ou VM)** avec Docker (chap 3), Jenkins (chap 2)
et le projet `timesheet` cloné / lié dans `~/timesheet-project` (chap 4).

Fichiers :
| Fichier | Question |
|---|---|
| [`../timesheet-project/Dockerfile`](../timesheet-project/Dockerfile) | S1 Q2 |
| [`docker-compose.yml`](docker-compose.yml) | S1 Q3 (fichier du cours, adapté) |
| [`install-minikube.sh`](install-minikube.sh) | S1 Q7-Q14 |
| [`k8s/`](k8s) : `mysql-pvc.yml`, `mysql-deployment.yml`, `mysql-service.yml`, `timesheet-config.yml`, `timesheet-secret.yml`, `timesheet-deployment.yml`, `timesheet-service.yml` | S2 Q5-Q19 |
| [`jenkins/Jenkinsfile.k8s`](jenkins/Jenkinsfile.k8s) | S2 Q29 |
| [`jenkins/Jenkinsfile.k8s-dockerhub`](jenkins/Jenkinsfile.k8s-dockerhub) | S2 Q29, GitHub + DockerHub sans credential Jenkins (exécuté : build SUCCESS, image `9uidara/...:1.1`) |
| [`jenkins/Jenkinsfile.k8s-local`](jenkins/Jenkinsfile.k8s-local) | S2 Q29, variante sans GitHub/DockerHub (dépôt git local + `minikube image load`) |
| [`chap5.sh`](chap5.sh) | raccourcis (`bash chap5.sh` affiche l'aide) |

Mot de passe mysql choisi : `devops4ssa6` (base64 : `ZGV2b3BzNHNzYTY=`).

```bash
cd "/mnt/c/Users/DELL/Desktop/prj 4eme/devops/chap5-orchestration"
```

---

# Section 1

## I. Démarrage de l'application

**1.** `docker pull mysql:latest`

**2. Image du projet.** `application.properties` → `server.port=8082`, `server.servlet.context-path=/timesheet-devops`.
Le `pom.xml` cible **Java 8** → image de base JRE 8. Fichier `Dockerfile` à la racine du projet :
```dockerfile
FROM eclipse-temurin:8-jre-alpine
EXPOSE 8082
COPY target/timesheet-devops-1.0.jar /timesheet-devops.jar
ENTRYPOINT ["java", "-jar", "/timesheet-devops.jar"]
```
```bash
cd ~/timesheet-project
mvn clean package -DskipTests              # crée target/timesheet-devops-1.0.jar
docker build -t timesheet-guidaramohamedhedi-4ssa6 .
```

**3. Docker compose** (fichier fourni, adapté : image ci-dessus, mot de passe, volume `timesheetvol`) :
```bash
cd ".../chap5-orchestration"
docker compose up -d
```
> Dans le fichier d'origine, `restart: no` sans guillemets est lu comme le booléen `false` par YAML :
> on écrit `restart: "no"`.

**4.** `docker compose ps` (2 services Up) et `docker compose logs timesheet` → `Started TimesheetDevopsApplication`.

**5. DBeaver / HeidiSQL** : connexion MySQL `localhost:3306`, utilisateur `root`, mot de passe `devops4ssa6`,
base `timesheetdb` (driver : *allowPublicKeyRetrieval = true*). Table `t_user` créée par Hibernate.
Ajouter deux utilisateurs :
```sql
INSERT INTO t_user (first_name, last_name, date_naissance, role) VALUES
 ('Mohamed Hedi', 'Guidara', '2002-01-01', 'ADMINISTRATEUR'),
 ('Ali', 'Ben Salah', '2001-05-12', 'INGENIEUR');
```
> Les valeurs possibles de `role` sont celles de l'enum `Role.java`.

**6. Postman** : `GET http://localhost:8082/timesheet-devops/user/retrieve-user/1` → JSON de l'utilisateur 1.
(API exposées par `UserRestControl` : `/user/retrieve-all-users`, `/user/retrieve-user/{id}`, `/user/add-user`, `/user/modify-user`, `/user/remove-user/{id}`.)

## II. Installation de Minikube

Raccourci : `bash install-minikube.sh`.

**7.**
```bash
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube && rm minikube-linux-amd64
```
**8.** `minikube version`

**9.**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```
**10.** `rm kubectl` puis `kubectl version --client`

Démarrer le cluster : `minikube start --driver=docker`

**11.** `kubectl get nodes` → `minikube   Ready   control-plane`.

**12.** `kubectl get namespaces` → `default`, `kube-node-lease`, `kube-public`, `kube-system`.

**13.** Espace de noms système : **kube-system** → `kubectl get pods -n kube-system`.

**14.** `kubectl describe pod kube-apiserver-minikube -n kube-system` → `Status: Running`, condition `PodScheduled True`.

---

# Section 2

## I. Déploiement de MySql

```bash
docker compose down && docker ps            # 1 : aucun conteneur
minikube start && kubectl get nodes         # 2 : seul le nœud maître (control-plane)
kubectl create namespace chap5              # 3
mkdir ~/chap5 && cp k8s/*.yml ~/chap5/ && cd ~/chap5   # 4
```

**5.** [`mysql-pvc.yml`](k8s/mysql-pvc.yml) : `PersistentVolumeClaim` `mysql-pvc`, `ReadWriteOnce`, `storage: 1Gi`.

**6.** `kubectl apply -f mysql-pvc.yml -n chap5` puis `kubectl get pv` (volume `pvc-...` 1Gi `Bound` à `chap5/mysql-pvc`).

**7.** [`mysql-deployment.yml`](k8s/mysql-deployment.yml) : `Deployment` `mysql-dep`, image `mysql:latest`,
`MYSQL_ROOT_PASSWORD` / `MYSQL_DATABASE` en clair (repris du compose), volume `mysql-pvc` monté sur `/var/lib/mysql`.

**8.** `kubectl apply -f mysql-deployment.yml -n chap5` puis `kubectl get deployments -n chap5`.

**9.** [`mysql-service.yml`](k8s/mysql-service.yml) : `Service` `mysql-serv` de type **NodePort** (3306 → 30306).

**10.** `kubectl apply -f mysql-service.yml -n chap5` puis `kubectl get services -n chap5` → `3306:30306/TCP` (les deux ports).

**11.** `kubectl get pods -n chap5` → `mysql-dep-xxxx   1/1   Running`.

**12.** `kubectl logs deployment/mysql-dep -n chap5` → `ready for connections. ... port: 3306`.

## II. Déploiement de l'application

**13.**
```bash
docker tag timesheet-guidaramohamedhedi-4ssa6 9uidara/timesheet-guidaramohamedhedi-4ssa6:1.0
docker login -u 9uidara
docker push 9uidara/timesheet-guidaramohamedhedi-4ssa6:1.0
```

**14.** [`timesheet-config.yml`](k8s/timesheet-config.yml) : `ConfigMap` `timesheet-config`.
Hôte = **nom du service** mysql : `jdbc:mysql://mysql-serv:3306/timesheetdb?...`.

**15.** `kubectl apply -f timesheet-config.yml -n chap5` puis `kubectl get configmaps -n chap5`.

**16.** `echo -n 'devops4ssa6' | base64` → `ZGV2b3BzNHNzYTY=`, dans [`timesheet-secret.yml`](k8s/timesheet-secret.yml) (`Secret` `timesheet-secret`).

**17.** `kubectl apply -f timesheet-secret.yml -n chap5` puis `kubectl get secrets -n chap5`.

**18.** [`timesheet-deployment.yml`](k8s/timesheet-deployment.yml) : `timesheet-dep`, `replicas: 2`, `envFrom` = ConfigMap + Secret
(remplacer `9uidara`). `kubectl apply -f timesheet-deployment.yml -n chap5` puis `kubectl get deployments -n chap5`.

**19.** [`timesheet-service.yml`](k8s/timesheet-service.yml) : `timesheet-serv` (8082). `kubectl apply -f timesheet-service.yml -n chap5` puis `kubectl get svc -n chap5`.

**20.** `kubectl get pods -n chap5` → 2 pods `timesheet-dep-...  1/1 Running` ;
`kubectl logs <pod> -n chap5` → `Started TimesheetDevopsApplication`.
> Si un pod redémarre une ou deux fois au début, c'est que mysql n'était pas encore prêt : c'est normal.

**21.** `minikube service mysql-serv -n chap5 --url` → URL `http://127.0.0.1:<port>` (garder le terminal ouvert).

**22.** DBeaver : hôte `127.0.0.1`, port donné par la Q21, `root` / `devops4ssa6`, base `timesheetdb` → insérer deux utilisateurs (même requête que S1 Q5).

**23.**
```bash
kubectl port-forward service/timesheet-serv 8083:8082 -n chap5
```

**24.** Postman : `GET http://localhost:8083/timesheet-devops/user/retrieve-user/1`.

## III. Intégration avec Jenkins

**25.** `cd ~/timesheet-project && git add Dockerfile`

**26.** `src/main/java/tn/esprit/spring/entities/User.java` :
```java
public String getLastName() {
    return lastName + "-v1";
}
```
puis `mvn clean compile`.

**27.** `git commit -am "Chap5 – Last Name"`

**28.** `git push origin master`, vérifier sur GitHub (Dockerfile + User.java modifié).

**29. Job `Chap5-K8s-guidaramohamedhedi-4ssa6`** : script [`jenkins/Jenkinsfile.k8s`](jenkins/Jenkinsfile.k8s), stages **GIT**, **COMPILATION**, **INSTALLATION**, **DEPLOIEMENT**.
> Sans comptes GitHub/DockerHub : [`jenkins/Jenkinsfile.k8s-local`](jenkins/Jenkinsfile.k8s-local) (exécuté le 11/12/2026 : build #1 SUCCESS, l'API renvoie `"lastName":"Guidara-v1"`).
> Note : `docker-compose.yml` a un `healthcheck` mysql + `depends_on: condition: service_healthy`, sinon timesheet démarre avant mysql (« Communications link failure »).

Préparation (raccourci : `bash chap5.sh jenkins-access`) :
```bash
# droits docker pour l'utilisateur jenkins
sudo usermod -a -G docker jenkins
# accès de jenkins au cluster minikube
sudo mkdir -p /var/lib/jenkins/.kube
sudo cp -r ~/.minikube /var/lib/jenkins/
sudo cp ~/.kube/config /var/lib/jenkins/.kube/config
sudo sed -i "s#$HOME/.minikube#/var/lib/jenkins/.minikube#g" /var/lib/jenkins/.kube/config
sudo chown -R jenkins:jenkins /var/lib/jenkins/.minikube /var/lib/jenkins/.kube
sudo systemctl restart jenkins
```
Credentials Jenkins : `github-token` (login + jeton GitHub) et `dockerhub` (login + jeton DockerHub, *Username with password*).

Stages essentiels :
```groovy
stage('INSTALLATION') {   // image 1.1 envoyée sur DockerHub
    sh 'docker build -t $IMAGE:1.1 . && docker push $IMAGE:1.1'
}
stage('DEPLOIEMENT') {    // nouvelle image sur le déploiement, namespace chap5
    sh 'kubectl set image deployment/timesheet-dep timesheet=$IMAGE:1.1 -n chap5'
}
```

**30.** Build Now → 4 stages verts. Puis :
```bash
kubectl get pods -n chap5                                    # 2 nouveaux pods
kubectl describe deployment timesheet-dep -n chap5 | grep Image   # ...:1.1
kubectl port-forward service/timesheet-serv 8083:8082 -n chap5
```
Postman `GET http://localhost:8083/timesheet-devops/user/retrieve-user/1` → `"lastName": "Guidara-v1"`.

---

### Dépannage
| Symptôme | Solution |
|---|---|
| `ErrImagePull` / `ImagePullBackOff` | nom d'image ou login DockerHub faux dans `timesheet-deployment.yml`, ou image non poussée |
| `Communications link failure` dans les logs timesheet | mauvais hôte dans la ConfigMap (doit être `mysql-serv`) ou mysql pas prêt |
| Jenkins : `permission denied ... docker.sock` | `sudo usermod -a -G docker jenkins` + redémarrer Jenkins |
| Jenkins : `The connection to the server localhost:8080 was refused` (kubectl) | `/var/lib/jenkins/.kube/config` absent ou chemins `.minikube` non corrigés |
| `Public Key Retrieval is not allowed` | ajouter `allowPublicKeyRetrieval=true&useSSL=false` à l'URL JDBC |
