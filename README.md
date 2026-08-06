# MasterLin

Jeu de quiz multijoueur en Bash sur les commandes Linux — modes solo, assistance et duel.

## Installation

Le paquet `masterlin.deb` déclare des dépendances (`tmux`, `netcat-openbsd`, `pulseaudio-utils`) qui doivent être résolues automatiquement lors de l'installation.

**⚠️ Important : utilisez `apt install`, pas `dpkg -i`**

```bash
sudo apt install ./masterlin.deb
```

Le `./` devant le nom du fichier est nécessaire pour qu'apt comprenne qu'il s'agit d'un chemin local et non d'un nom de paquet à chercher dans les dépôts.

Cette commande va :
1. Lire les dépendances du paquet.
2. Télécharger et installer automatiquement celles qui manquent sur votre système.
3. Installer MasterLin.

### Pourquoi pas `sudo dpkg -i masterlin-pkg.deb` ?

`dpkg -i` installe le paquet mais **ne résout pas les dépendances manquantes**. Si `tmux`, `netcat-openbsd` ou `pulseaudio-utils` ne sont pas déjà installés, l'installation échouera avec une erreur du type :

```
dpkg: erreur de traitement du paquet masterlin (--install) :
 masterlin dépend de tmux ; cependant :
  Le paquet tmux n'est pas installé.
```

**Si cela vous arrive**, corrigez avec :

```bash
sudo apt-get install -f
```

Cette commande installe les dépendances manquantes et termine la configuration du paquet.

## Vérifier l'installation

```bash
dpkg -l | grep masterlin
```

Vous devriez voir `ii  masterlin  1.0.0  amd64` (le `ii` confirme une installation réussie).

## Lancer le jeu

```bash
masterlin
```

## Désinstallation

```bash
sudo apt purge masterlin
```
