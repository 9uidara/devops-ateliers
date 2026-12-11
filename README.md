# Ateliers DevOps – ESPRIT DEVOPS 4SSA6 (chapitres 1 à 5)

| Dossier | Contenu |
|---|---|
| `chap1-introduction/` | Linux : commandes de base |
| `chap2-integration-continue/` | JDK 17, Maven, Git, Jenkins, jobs FreeStyle et Pipeline |
| `chap3-livraison-continue/` | Docker, image alpine, DockerHub |
| `chap4-qualite-code/` | Maven, Git/GitHub, SonarQube, jobs Jenkins, corrections (`correction/`) |
| `chap5-orchestration/` | docker compose, Minikube, fichiers Kubernetes (`k8s/`), job Jenkins |
| `timesheet-project/` | Projet Spring Boot du cours (+ `Dockerfile`) |

Chaque chapitre a un `README.md` (réponses aux questions) et un script `chapN.sh`.

Remarques pour une nouvelle machine (VM Ubuntu) :
- Les fichiers `Jenkinsfile.*-local` utilisent le chemin `/mnt/c/Users/DELL/Desktop/prj 4eme/devops/timesheet-project` (WSL) : à adapter.
- Jenkins 2.580+ demande Java 21 pour le service ; les jobs utilisent l'outil JDK 17 `JAVA_HOME` et Maven `M2_HOME`.
- Analyse SonarQube avec Maven 3.8 : `mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar` (le préfixe `sonar:` n'est pas résolu).
- `docker-compose.yml` : healthcheck mysql + `depends_on: condition: service_healthy`.
