# Atelier Chapitre 4 : Vérification de la qualité du code (corrigé)

Guidara Mohamed Hedi, 4SSA6. Dans **Ubuntu (WSL ou VM)** avec Docker (chap 3) et Jenkins (chap 2).
Le projet `timesheet-project.zip` (ressources du chapitre) est décompressé dans
[`../timesheet-project`](../timesheet-project) : Spring Boot 2.5.4, Java 8, port **8082**, contexte `/timesheet-devops`.

Raccourci : [`chap4.sh`](chap4.sh) exécute les parties en ligne de commande (`bash chap4.sh` affiche l'aide).

```bash
cd "/mnt/c/Users/DELL/Desktop/prj 4eme/devops/chap4-qualite-code"
```

---

## I. Compilation d'un projet

**1.** Le projet est décompressé dans le dossier pont : `/mnt/c/Users/DELL/Desktop/prj 4eme/devops/timesheet-project`.

**2. Lien symbolique**
```bash
cd ~
ln -s "/mnt/c/Users/DELL/Desktop/prj 4eme/devops/timesheet-project" timesheet-project
ls -l ~          # timesheet-project -> /mnt/c/...
```

**3. Nettoyer + compiler en une commande**
```bash
cd ~/timesheet-project
mvn clean compile        # BUILD SUCCESS (vérifié : compile sans erreur)
```

**4. Job `Chap4-Maven-guidaramohamedhedi-4ssa6`** : *New Item → Pipeline*, script [`jenkins/Jenkinsfile.maven`](jenkins/Jenkinsfile.maven) :
```groovy
pipeline {
    agent any
    tools { maven 'M2_HOME' }
    stages {
        stage('Maven') {
            steps { sh 'mvn clean compile' }
        }
    }
}
```

**5. Build Now** → **échec** : `The goal you specified requires a project to execute but there is no POM in this directory (/var/lib/jenkins/workspace/Chap4-Maven-guidaramohamedhedi-4ssa6)`. Le workspace du job est vide.

**6.** Le log indique `Running on Jenkins in /var/lib/jenkins/workspace/Chap4-Maven-guidaramohamedhedi-4ssa6` :
```bash
sudo ls -ld /var/lib/jenkins/workspace/Chap4-Maven-guidaramohamedhedi-4ssa6
```

**7. Copier le projet**
```bash
sudo cp -r ~/timesheet-project/. /var/lib/jenkins/workspace/Chap4-Maven-guidaramohamedhedi-4ssa6/
```

**8. Changer le propriétaire**
```bash
sudo chown -R jenkins:jenkins /var/lib/jenkins/workspace/Chap4-Maven-guidaramohamedhedi-4ssa6
```

**9.** Relancer le job → `BUILD SUCCESS` / `Finished: SUCCESS`.

## II. Dépôt GitHub

```bash
cd ~/timesheet-project                                   # 10
git init && git branch -M master                         # 11
ls -a | grep .git                                        # 12
git config user.name "guidara mohamed hedi"              # 13 (forme "nom prenom")
git config user.email "prenom.nom@esprit.tn"             # 13 (votre e-mail Esprit)
git status                                               # 14 : tout est "Untracked"
git add pom.xml src && git status                        # 15 : fichiers "to be committed"
git commit -m "Init"                                     # 16
```

**17.** Se connecter / créer un compte sur https://github.com.

**18.** *Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token*, cocher **repo** (contrôle complet des dépôts privés). Sauvegarder le jeton.

**19.** *New repository* → nom `timesheet-project` (Private), **sans** README (dépôt vide).

**20-21.**
```bash
git remote add origin https://github.com/9uidara/timesheet-project.git
git push -u origin master          # Username = login GitHub, Password = le jeton
```

**22.** Sur GitHub : `pom.xml` et `src/` sont présents, 1 commit « Init ».

**23. Job `Chap4-GitHub-guidaramohamedhedi-4ssa6`** (2 stages) : script [`jenkins/Jenkinsfile.github`](jenkins/Jenkinsfile.github).
Avant : *Manage Jenkins → Credentials → System → Global → Add Credentials* : **Username with password**, login GitHub + jeton, ID `github-token`.
```groovy
stage('GIT') {
    steps { git branch: 'master', url: 'https://github.com/9uidara/timesheet-project.git', credentialsId: 'github-token' }
}
stage('COMPILATION') {
    steps { sh 'mvn clean compile' }
}
```

## III. Installation de SonarQube

**24.** (script fourni dans les ressources : « Script installation SonarQube »)
```bash
sudo sysctl -w vm.max_map_count=524288       # requis par Elasticsearch embarqué
docker pull sonarqube:latest
docker run -d --name sonarqube -p 9000:9000 -p 9092:9092 sonarqube:latest
```

**25.** Scripts dans `~` ([sonarqube-up](sonarqube-up), [sonarqube-down](sonarqube-down)) :
```bash
cp sonarqube-up sonarqube-down ~/ && chmod +x ~/sonarqube-up ~/sonarqube-down
```
`sonarqube-up` = `docker start sonarqube`, `sonarqube-down` = `docker stop sonarqube`.

**26.**
```bash
~/sonarqube-up
docker logs -f sonarqube       # attendre "SonarQube is operational", puis Ctrl+C
```

**27.** http://localhost:9000 → `admin` / `admin` → nouveau mot de passe imposé. La page *Projects* est vide.

**28.** *My Account (avatar) → Security → Generate Tokens* : Name `jenkins`, Type **Global Analysis Token** → Generate, copier le jeton (`sqa_...`).

**29. Analyse**
```bash
cd ~/timesheet-project
mvn clean compile org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
  -Dsonar.projectKey=timesheet \
  -Dsonar.projectName=timesheet \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.token=<jeton>
```
> Sur SonarQube < 10, utilisez `-Dsonar.login=<jeton>` à la place de `-Dsonar.token`.

Le projet **timesheet** apparaît dans *Projects* avec ses problèmes (Issues).

## IV. Amélioration de la qualité

**30.** Problèmes de maintenabilité détectés dans le projet d'origine (et corrigés dans [`correction/`](correction/src/main/java/tn/esprit/spring)) :

| Fichier | Problème SonarQube | Correction |
|---|---|---|
| `UserRestControl.java` | *Remove this unused import 'java.util.Date'* | import supprimé |
| `UserRestControl.java` | *Remove this field injection and use constructor injection instead* | constructeur |
| `UserServiceImpl.java` | *Remove this unused "u_saved" local variable* | variable supprimée |
| `UserServiceImpl.java` | *Return an empty collection instead of null* (`retrieveAllUsers`) | `return userRepository.findAll();` |
| `UserServiceImpl.java` | *Either log or rethrow this exception* (catch vides) | `l.error(...)` |
| `UserRepository.java` | *Remove this unused import* (`CrudRepository`, `PagingAndSortingRepository`) | imports supprimés |

Un seul suffit pour l'atelier (ex. l'import inutilisé `java.util.Date`). Pour tout appliquer : `bash chap4.sh fix`.

**31.** Relancer la commande de la Q29 → le problème choisi n'apparaît plus dans *Issues*.

**32.** Onglet **Activity** → deux analyses, le nombre de problèmes (Maintainability) diminue.

**33-34.**
```bash
git add src
git commit -m "Chap4"
git push origin master
```

## V. Intégration avec Jenkins

**35. Job `Chap4-SonarQube-guidaramohamedhedi-4ssa6`** : script [`jenkins/Jenkinsfile.sonar`](jenkins/Jenkinsfile.sonar), stages **GIT**, **COMPILATION**, **ANALYSIS**.
> Sans compte GitHub : [`jenkins/Jenkinsfile.sonar-local`](jenkins/Jenkinsfile.sonar-local) (clone du dépôt git local). Le plugin est appelé par ses coordonnées complètes `org.sonarsource.scanner.maven:sonar-maven-plugin:sonar` : avec Maven 3.8 le préfixe `sonar:` n'est pas résolu (« No plugin found for prefix 'sonar' »).
Avant : credential **Secret text**, ID `sonar-token`, valeur = jeton de la Q28.
```groovy
stage('ANALYSIS') {
    steps {
        withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
            sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=timesheet -Dsonar.host.url=http://localhost:9000 -Dsonar.token=$SONAR_TOKEN'
        }
    }
}
```
> Variante « Intégrer SonarQube avec Jenkins » (ressource du chapitre) : plugin **SonarQube Scanner**, *Manage Jenkins → System → SonarQube servers* (nom `sonarqube`, URL `http://localhost:9000`, jeton), puis `withSonarQubeEnv('sonarqube') { sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar' }`.

**36.** SonarQube → projet *timesheet* → *Activity* : une analyse datée de maintenant.

---

### Dépannage
| Symptôme | Solution |
|---|---|
| Conteneur sonarqube s'arrête, log `max virtual memory areas vm.max_map_count [65530] is too low` | `sudo sysctl -w vm.max_map_count=524288` puis `~/sonarqube-up` |
| Job Jenkins : `Permission denied` dans le workspace | `sudo chown -R jenkins:jenkins /var/lib/jenkins/workspace/<job>` |
| `git push` : `Authentication failed` | GitHub n'accepte plus le mot de passe : utiliser le **jeton** |
| `Not authorized. Analyzing this project requires authentication` | jeton absent ou faux (`-Dsonar.token`) |
