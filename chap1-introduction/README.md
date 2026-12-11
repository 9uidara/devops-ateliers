# Atelier Chapitre 1 : Introduction (corrigé)

Guidara Mohamed Hedi, 4SSA6. Utilisateur Linux : **guidaramohamedhedi**

## I. Installation de Linux

**1. Ubuntu 24.04 via WSL.** Dans un **PowerShell lancé en administrateur** :
```powershell
wsl --install -d Ubuntu-24.04
```
Redémarrez le PC quand Windows le demande. Au premier lancement d'Ubuntu (menu Démarrer → « Ubuntu 24.04 »), il demande un utilisateur et un mot de passe.

**2. Utilisateur par défaut = nomprenom** : tapez `guidaramohamedhedi` comme nom d'utilisateur.
Vérification : `whoami`

**3.** `sudo pwd` (demande votre mot de passe Linux, affiche le dossier courant, ex. `/home/guidaramohamedhedi`).

## II. Création d'un pont

**4.** Dossier sur l'hôte Windows : `C:\Users\DELL\devops_bridge` (déjà créé).

**5.** WSL monte automatiquement le disque C: sur `/mnt/c`, donc le dossier est accessible à `/mnt/c/Users/DELL/devops_bridge`.

**6. Lien symbolique `devops`** (en minuscules) :
```bash
cd ~
ln -s /mnt/c/Users/DELL/devops_bridge devops
```

**7. Vérification :**
```bash
ls -l ~          # doit montrer : devops -> /mnt/c/Users/DELL/devops_bridge
ls ~/devops/
```

## III. Édition d'un fichier

**8-9.**
```bash
mkdir ~/chap1
cd ~/chap1
nano
```

**10.** Dans nano, tapez :
```bash
#!/bin/bash
echo "Guidara Mohamed Hedi 4SSA6"
```

**11.** Enregistrez avec `Ctrl+O`, tapez le nom `p3`, `Entrée`, puis quittez avec `Ctrl+X`.

**12.** `tail p3`

**13.** `chmod u+x p3`, puis vérifiez avec `ls -l p3` (on doit voir `-rwx`).

**14.** `./p3` affiche `Guidara Mohamed Hedi 4SSA6`.

**15.** `nano p3`, ajoutez une ligne `pwd` à la fin, puis `Ctrl+O`, `Entrée`, `Ctrl+X`.

**16.** `./p3` affiche le nom, puis `/home/guidaramohamedhedi/chap1`.

---
Raccourci : `chap1.sh` exécute les questions 3 à 16 automatiquement (sauf l'édition interactive avec nano) :
```bash
bash "/mnt/c/Users/DELL/Desktop/prj 4eme/devops/chap1-introduction/chap1.sh"
```
