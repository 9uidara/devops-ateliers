#!/usr/bin/env bash
# Atelier Chap 1 - Introduction : questions 3 à 16, à lancer DANS Ubuntu (WSL)
# Usage :  bash /mnt/c/Users/DELL/Desktop/prj\ 4eme/devops/chap1-introduction/chap1.sh
set -e

echo "== Q2 : utilisateur courant =="
whoami

echo "== Q3 : sudo pwd =="
sudo pwd

echo "== Q4-Q5 : dossier hôte accessible depuis Linux (WSL monte C: sur /mnt/c) =="
mkdir -p /mnt/c/Users/DELL/devops_bridge
ls -ld /mnt/c/Users/DELL/devops_bridge

echo "== Q6 : lien symbolique ~/devops =="
ln -sfn /mnt/c/Users/DELL/devops_bridge ~/devops

echo "== Q7 : vérification avec ls =="
ls -l ~ | grep devops
ls -l ~/devops/

echo "== Q8-Q9 : dossier ~/chap1 =="
mkdir -p ~/chap1
cd ~/chap1

echo "== Q10-Q11 : création du fichier p3 (fait avec nano dans le TP, cf. README) =="
cat > p3 <<'EOF'
#!/bin/bash
echo "Guidara Mohamed Hedi 4SSA6"
EOF

echo "== Q12 : tail p3 =="
tail p3

echo "== Q13 : droit d'exécution pour l'utilisateur =="
chmod u+x p3
ls -l p3

echo "== Q14 : exécution =="
./p3

echo "== Q15 : ajout de la commande qui affiche le dossier courant =="
echo "pwd" >> p3
tail p3

echo "== Q16 : ré-exécution =="
./p3
