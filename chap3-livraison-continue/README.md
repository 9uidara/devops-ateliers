# Atelier Chapitre 3 : Livraison continue (corrigé)

Guidara Mohamed Hedi, 4SSA6. Tout se fait dans **Ubuntu (WSL ou VM)**.
Les noms d'images Docker doivent être en **minuscules** : `guidaramohamedhedi-4ssa6-alpine`.

Raccourcis :
```bash
cd "/mnt/c/Users/DELL/Desktop/prj 4eme/devops/chap3-livraison-continue"
bash install-docker.sh          # Q1-Q3, puis se déconnecter / reconnecter (Q4)
bash chap3.sh                   # Q4-Q15
DOCKERHUB_USER=monlogin bash dockerhub.sh   # Q18-Q20
```

---

## I. Installation de Docker

**1. Installer Docker** (doc : https://docs.docker.com/engine/install/ubuntu/, méthode « apt repository ») :
```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```
> « Attention aux commandes sur plusieurs lignes » : les lignes qui finissent par `\` doivent être copiées **ensemble**.

**2. État du service**
```bash
sudo systemctl status docker      # "active (running)"
```

**3. `docker ps`** → erreur `permission denied while trying to connect to the Docker daemon socket`.
L'utilisateur n'est pas dans le groupe `docker` :
```bash
sudo usermod -a -G docker $USER
```

**4.** Se déconnecter puis se reconnecter (sous WSL : `exit`, puis `wsl --shutdown` dans PowerShell et relancer Ubuntu ; ou `newgrp docker`).
`docker ps` affiche maintenant l'en-tête `CONTAINER ID IMAGE COMMAND ...` sans erreur.

**5.** `docker run hello-world` → message « Hello from Docker! ».

**6.** `docker images` → l'image `hello-world` est listée.

## II. Création d'une image

**7.** `mkdir ~/chap3 && cd ~/chap3`

**8.** `nano Dockerfile` (D majuscule, pas d'extension).

**9-10.** Contenu (fichier [Dockerfile](Dockerfile)) :
```dockerfile
FROM alpine:latest
CMD ["echo", "Guidara Mohamed Hedi 4SSA6"]
```

**11. Construire l'image** (le `.` final = emplacement du Dockerfile) :
```bash
docker build -t guidaramohamedhedi-4ssa6-alpine .
```
Avertissements à résoudre :
| Avertissement | Solution |
|---|---|
| `DEPRECATED: The legacy builder is deprecated` | installer `docker-buildx-plugin` (déjà dans la commande Q1) |
| `JSONArgsRecommended: JSON arguments recommended for CMD` | écrire `CMD ["echo", "..."]` (forme JSON) au lieu de `CMD echo ...` |
| `invalid reference format: repository name must be lowercase` (erreur) | nom d'image tout en minuscules |

**12.** `docker images` → `guidaramohamedhedi-4ssa6-alpine   latest`.

**13.** `docker run --name chap3-container guidaramohamedhedi-4ssa6-alpine` → affiche `Guidara Mohamed Hedi 4SSA6`.

**14.** `docker ps` → le conteneur n'apparaît pas (il s'arrête dès que `echo` est terminé).

**15.** `docker ps -a` → `chap3-container ... Exited (0)`.

## III. Dépôt DockerHub

**16.** Créer un compte / se connecter sur https://hub.docker.com.

**17.** *Account settings → Personal access tokens → Generate new token*, permissions **Read & Write**. Copier le jeton (il n'est affiché qu'une fois).

**18. Renommer l'image** (« même nom » préfixé par votre login, version 1.0) :
```bash
docker tag guidaramohamedhedi-4ssa6-alpine <login>/guidaramohamedhedi-4ssa6-alpine:1.0
```

**19. Connexion avec le jeton puis push** (doc : https://docs.docker.com/reference/cli/docker/login/) :
```bash
docker login -u <login>          # Password : coller le jeton
docker push <login>/guidaramohamedhedi-4ssa6-alpine:1.0
```

**20.** Sur DockerHub, *Repositories* → `guidaramohamedhedi-4ssa6-alpine`, tag `1.0` présent.
Test : `docker rmi <login>/guidaramohamedhedi-4ssa6-alpine:1.0 && docker run <login>/guidaramohamedhedi-4ssa6-alpine:1.0` (l'image est retéléchargée depuis DockerHub).
