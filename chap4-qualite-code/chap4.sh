#!/usr/bin/env bash
# Atelier Chap 4 - Qualité du code : étapes en ligne de commande (à lancer dans Ubuntu)
#   bash chap4.sh compile      -> Q2-Q3   (lien symbolique + mvn clean compile)
#   bash chap4.sh workspace    -> Q7-Q8   (copie dans le workspace Jenkins + chown)
#   bash chap4.sh git          -> Q10-Q16 (dépôt git local + commit "Init")
#   bash chap4.sh github URL   -> Q20-Q21 (origin + push master)
#   bash chap4.sh sonarqube    -> Q24-Q26 (conteneur + scripts up/down + logs)
#   bash chap4.sh analyse TOKEN-> Q29/Q31 (analyse Maven -> SonarQube)
#   bash chap4.sh fix          -> Q30, Q33-Q34 (correction + commit "Chap4" + push)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PROJECT_SRC="$(cd "$HERE/../timesheet-project" && pwd)"   # projet décompressé dans le dossier pont
LINK=~/timesheet-project
JOB_MAVEN=Chap4-Maven-guidaramohamedhedi-4ssa6
GIT_NAME="guidara mohamed hedi"                            # Q13 : forme "nom prenom"
GIT_EMAIL="${GIT_EMAIL:-prenom.nom@esprit.tn}"             # Q13 : remplacez par votre e-mail Esprit

case "${1:-}" in
  compile)
    echo "== Q2 : lien symbolique ~/timesheet-project =="
    ln -sfn "$PROJECT_SRC" "$LINK"
    ls -l ~ | grep timesheet-project
    echo "== Q3 : nettoyage + compilation en une commande =="
    cd "$LINK" && mvn clean compile
    ;;

  workspace)
    WS=/var/lib/jenkins/workspace/$JOB_MAVEN
    echo "== Q6 : workspace du job : $WS =="
    sudo ls -ld "$WS"
    echo "== Q7 : copie du projet =="
    sudo cp -r "$LINK"/. "$WS"/
    echo "== Q8 : propriétaire root -> jenkins:jenkins =="
    sudo chown -R jenkins:jenkins "$WS"
    sudo ls -l "$WS"
    echo ">>> Q9 : relancez le job $JOB_MAVEN dans Jenkins (Build Now)."
    ;;

  git)
    cd "$LINK"
    echo "== Q11 : git init =="
    git init
    git branch -M master
    echo "== Q12 : dossier .git =="
    ls -d .git
    echo "== Q13 : identité =="
    git config user.name "$GIT_NAME"
    git config user.email "$GIT_EMAIL"
    git config --list --local | grep user
    echo "== Q14 : état =="
    git status
    echo "== Q15 : pom.xml + src suivis =="
    git add pom.xml src
    git status
    echo "== Q16 : commit Init =="
    git commit -m "Init"
    git log --oneline
    ;;

  github)
    URL="${2:?Usage : bash chap4.sh github https://github.com/<login>/timesheet-project.git}"
    cd "$LINK"
    echo "== Q20 : origin =="
    git remote remove origin 2>/dev/null || true
    git remote add origin "$URL"
    git remote -v
    echo "== Q21 : push (Username = login GitHub, Password = jeton GitHub) =="
    git push -u origin master
    ;;

  sonarqube)
    echo "== Q24 : dernière image SonarQube + conteneur 'sonarqube' =="
    # Elasticsearch (embarqué dans SonarQube) exige vm.max_map_count >= 262144
    sudo sysctl -w vm.max_map_count=524288
    docker pull sonarqube:latest
    docker run -d --name sonarqube -p 9000:9000 -p 9092:9092 sonarqube:latest
    echo "== Q25 : scripts ~/sonarqube-up et ~/sonarqube-down =="
    cp "$HERE/sonarqube-up" "$HERE/sonarqube-down" ~/
    chmod +x ~/sonarqube-up ~/sonarqube-down
    ~/sonarqube-down && ~/sonarqube-up
    echo "== Q26 : logs (Ctrl+C quand 'SonarQube is operational' apparaît) =="
    docker logs -f sonarqube
    ;;

  analyse)
    TOKEN="${2:?Usage : bash chap4.sh analyse <jeton_sonar>}"
    cd "$LINK"
    mvn clean compile org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
      -Dsonar.projectKey=timesheet \
      -Dsonar.projectName=timesheet \
      -Dsonar.host.url=http://localhost:9000 \
      -Dsonar.token="$TOKEN"
    echo ">>> Résultat : http://localhost:9000/dashboard?id=timesheet"
    ;;

  fix)
    cd "$LINK"
    echo "== Q30 : correction des problèmes de maintenabilité =="
    cp -r "$HERE/correction/src/." src/
    git diff --stat
    mvn -q clean compile
    echo ">>> Q31-Q32 : relancez 'bash chap4.sh analyse <jeton>' puis regardez l'onglet Activity."
    echo "== Q33 : commit Chap4 =="
    git add src
    git commit -m "Chap4"
    echo "== Q34 : push =="
    git push origin master
    ;;

  *)
    sed -n '2,10p' "$0"
    exit 1
    ;;
esac
