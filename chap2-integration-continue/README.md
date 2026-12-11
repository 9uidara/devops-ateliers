# Atelier Chapitre 2 : Intégration continue (corrigé)

> L'atelier se fait sur une **VM Ubuntu** (le chemin `/usr/lib/jvm/java-17-openjdk-amd64/` est un chemin Linux).
> Remplacez partout `NomPrenom`, `Nom Prenom` et `Classe` par vos vraies valeurs.

Raccourci : `install.sh` fait les parties I à IV (questions 1 à 9) d'un seul coup :

```bash
bash install.sh
```

---

## I. Installation du JDK

**1. Installer OpenJDK 17**
```bash
sudo apt update
sudo apt install -y openjdk-17-jdk
java -version
```

**2. Vérifier le dossier**
```bash
ls -d /usr/lib/jvm/java-17-openjdk-amd64/
```

**3. Variable d'environnement dans `~/.bashrc`**
```bash
echo 'export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64' >> ~/.bashrc
echo 'export PATH=$JAVA_HOME/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
echo $JAVA_HOME
```

## II. Installation de Maven

**4. Installer Maven**
```bash
sudo apt install -y maven
mvn -version
```

**5. Variable d'environnement.** Avec apt, Maven est installé dans `/usr/share/maven`
(`mvn -version` affiche la ligne `Maven home:`). Si vous avez installé une version
téléchargée (ex. `/opt/apache-maven-3.9.x`), mettez ce chemin à la place : c'est le « attention à la version ».
```bash
echo 'export M2_HOME=/usr/share/maven' >> ~/.bashrc
echo 'export MAVEN_HOME=$M2_HOME' >> ~/.bashrc
echo 'export PATH=$M2_HOME/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
echo $M2_HOME
```

## III. Installation de Git

**6.** `git --version`
**7.** Si la commande n'existe pas : `sudo apt install -y git`

## IV. Installation de Jenkins

**8. Installer Jenkins** (doc : https://www.jenkins.io/doc/book/installing/linux/, section Debian/Ubuntu, LTS)
```bash
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update
sudo apt install -y fontconfig jenkins
```
> Si `apt update` signale une erreur de clé GPG, la clé a changé : reprenez la commande `wget` exacte depuis la page de la doc.

**9. Vérifier que Jenkins tourne**
```bash
sudo systemctl enable --now jenkins
sudo systemctl status jenkins      # doit afficher "active (running)"
```

**10. Accéder à l'interface** : navigateur → `http://<IP_de_la_VM>:8080`
(IP : `hostname -I`). Si la VM est en NAT sous VirtualBox, ajoutez une redirection de port 8080 → 8080 et ouvrez `http://localhost:8080`.

**11. Configurer Jenkins**
1. Récupérer le mot de passe initial : `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`
2. Le coller dans « Unlock Jenkins ».
3. Choisir **Install suggested plugins**.
4. Créer le premier compte administrateur, puis valider l'URL Jenkins.

**12. Plugins de la chaîne CI** : *Manage Jenkins → Plugins → Available plugins*, installer s'ils manquent :
- Git, GitHub (récupération du code)
- Maven Integration (jobs Maven)
- Pipeline, Pipeline: Stage View (jobs pipeline Groovy)
- JUnit (rapports de tests)

Puis redémarrer : `http://<IP>:8080/restart`.

**13. Configurer les outils** : *Manage Jenkins → Tools*
- **JDK installations** → Add JDK : Name `JAVA_HOME`, décocher « Install automatically », JAVA_HOME = `/usr/lib/jvm/java-17-openjdk-amd64`
- **Git installations** : Path to Git executable = `git` (ou `/usr/bin/git`)
- **Maven installations** → Add Maven : Name `M2_HOME`, décocher « Install automatically », MAVEN_HOME = `/usr/share/maven`
- **Save**

## V. Jobs Jenkins

**14. Job Free Style** : *New Item* → nom `Chap2-FreeStyle-NomPrenom-Classe` → **Freestyle project** → OK.
*Build Steps → Add build step → Execute shell*, coller (fichier `jenkins/freestyle-build-step.sh`) :
```bash
echo "Free style Job Of Nom Prenom Classe"
mvn -version
```
Save.

**15. Lancer** : **Build Now** → cliquer sur le build `#1` → **Console Output**. On doit voir le message, la sortie `Apache Maven 3.x.x ...`, puis `Finished: SUCCESS`.

**16. Job Pipeline** : *New Item* → `Chap2-Pipeline-NomPrenom-Classe` → **Pipeline** → OK.
Section *Pipeline* → Definition : **Pipeline script**, coller (fichier `jenkins/Jenkinsfile`) :
```groovy
pipeline {
    agent any
    tools {
        maven 'M2_HOME'   // nom défini à la question 13
    }
    stages {
        stage('Message') {
            steps {
                echo 'Free style Job Of Nom Prenom Classe'
            }
        }
        stage('Maven') {
            steps {
                sh 'mvn -version'
            }
        }
    }
}
```
Save.

**17. Lancer** : **Build Now**. La *Stage View* affiche deux stages verts **Message** et **Maven**, et la Console Output se termine par `Finished: SUCCESS`.

---

### Dépannage rapide
| Symptôme | Cause / solution |
|---|---|
| `mvn: not found` dans le job | Jenkins ne lit pas `~/.bashrc`. Utiliser `tools { maven 'M2_HOME' }` ou le chemin complet `/usr/share/maven/bin/mvn` |
| `Tool type "maven" does not have an install of "M2_HOME"` | Le nom dans le Jenkinsfile doit être identique à celui de *Manage Jenkins → Tools* |
| Page 8080 inaccessible | `sudo systemctl status jenkins`, pare-feu (`sudo ufw allow 8080`), redirection de port de la VM |
| Jenkins ne démarre pas (« older than the minimum required version ») | Le Jenkins LTS actuel exige **Java 21** (ou 25) : `sudo apt install openjdk-21-jdk`. Le JDK 17 reste utilisé pour les projets Maven |
