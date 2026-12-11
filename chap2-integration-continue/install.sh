#!/usr/bin/env bash
# Atelier Chap 2 - Intégration continue
# Installe JDK 17, Maven, Git et Jenkins sur Ubuntu/Debian (VM de TP).
# Usage : bash install.sh
set -euo pipefail

echo "===== I. Installation du JDK (questions 1-3) ====="
sudo apt update
sudo apt install -y openjdk-17-jdk fontconfig wget curl gnupg

# Q2 : vérifier que le dossier existe
if [ -d /usr/lib/jvm/java-17-openjdk-amd64/ ]; then
  echo "OK : /usr/lib/jvm/java-17-openjdk-amd64/ existe"
else
  echo "ERREUR : /usr/lib/jvm/java-17-openjdk-amd64/ introuvable" >&2
  exit 1
fi

# Q3 : variables d'environnement dans ~/.bashrc
if ! grep -q "JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64" ~/.bashrc; then
  cat >> ~/.bashrc <<'EOF'

# --- JDK 17 ---
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH
EOF
fi

echo "===== II. Installation de Maven (questions 4-5) ====="
sudo apt install -y maven
MVN_HOME=$(dirname "$(dirname "$(readlink -f "$(which mvn)")")")   # ex. /usr/share/maven
echo "Maven home détecté : $MVN_HOME"
if ! grep -q "M2_HOME=" ~/.bashrc; then
  cat >> ~/.bashrc <<EOF

# --- Maven ---
export M2_HOME=$MVN_HOME
export MAVEN_HOME=$MVN_HOME
export PATH=\$M2_HOME/bin:\$PATH
EOF
fi

echo "===== III. Installation de Git (questions 6-7) ====="
if git --version >/dev/null 2>&1; then
  echo "Git déjà installé : $(git --version)"
else
  sudo apt install -y git
fi

echo "===== IV. Installation de Jenkins (questions 8-9) ====="
# Dépôt officiel (https://www.jenkins.io/doc/book/installing/linux/#debianubuntu)
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null
sudo apt update
sudo apt install -y jenkins

sudo systemctl enable --now jenkins
sudo systemctl status jenkins --no-pager | head -n 5

echo
echo "===== Vérifications ====="
# shellcheck disable=SC1090
source ~/.bashrc || true
java -version
mvn -version
git --version
echo
echo "Interface Jenkins : http://$(hostname -I | awk '{print $1}'):8080"
echo "Mot de passe admin initial :"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
