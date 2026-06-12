#!/bin/bash
source ./Outill.sh
source ./score.sh
source ./assist.sh
source ./Menu.sh

if [ "$EUID" -ne 0 ]; then
    echo "Erreur : Ce script doit impérativement être lancé avec 'sudo'."
    exit 1
fi
 if [ -n "$SUDO_USER" ]; then
    VRAI_HOME=$(echo "/home/$SUDO_USER")
else
    VRAI_HOME=$HOME
fi
#on autorise la récéption des messages dès le lancement du script
mesg y 2>/dev/null

ip_pc2=""
prenom=""
Theme_actuel=""
numero_theme=""
minimum=60
export PORT1=6855
export PORT2=5586

recevoir_msg "$PORT1" &
pid_msg1=$!

if [ ! -d "$VRAI_HOME/.ssh" ];then
mkdir -p "$VRAI_HOME/.ssh" && chmod 700 "$VRAI_HOME/.ssh"
fi
if [ ! -f "$VRAI_HOME/.ssh/authorized_keys" ];then
touch "$VRAI_HOME/.ssh/authorized_keys" && chmod 600 "$VRAI_HOME/.ssh/authorized_keys"
chown "$SUDO_USER:$SUDO_USER" "$VRAI_HOME/.ssh/authorized_keys"
fi
accueil()
{
clear
echo "================================"
echo "      ****MasterLin****      "
echo " "
echo " Quizz et apprentissage amusant "
echo " "
echo "--------------------------------"

if [ ! -d MasterLin ]; then
    mkdir MasterLin
    touch MasterLin/password.txt
    chmod 600 MasterLin/password.txt
fi

echo "Entrer votre prénom:"
read prenom

if grep -q "^$prenom:" MasterLin/password.txt ; then
    echo -n "Joueur existant. Entrer le mot de passe: "
    read -s mot_de_passe	
    echo ""
    
    saisi=$(echo -n "$mot_de_passe" | sha256sum | cut -d' ' -f1)
    stocke=$(grep "^$prenom:" MasterLin/password.txt | cut -d ':' -f2)
    
   while [ "$saisi" != "$stocke" ]; do
        echo "Mot de passe incorrect. Réessayer: "
        read -s mot_de_passe
        echo ""
        saisi=$(echo -n "$mot_de_passe" | sha256sum | cut -d' ' -f1)
    done
    
    echo "Rebonjour $prenom !"
else
    echo "Nouveau joueur. Entrez votre mot de passe:"
    read -s mot_de_passe
    echo ""
    pwd_hash=$(echo -n "$mot_de_passe" | sha256sum | cut -d ' ' -f1)
    echo "$prenom:$pwd_hash" >> MasterLin/password.txt
    echo "Hello $prenom ! Are you ready ?"
fi

init_progression

barre_chargement 
sleep 1
}
quizz()
{
    clear
    notif "Bonne chance !"
    local niveau=$1
    local fichier_question=""
    local score=0
    local total=5
    local numeroquest=1

    if [ "$niveau" = "niveau1" ]; then
        fichier_question="questions/facile${numero_theme}.csv"
    elif [ "$niveau" = "niveau2" ]; then
        fichier_question="questions/moyen${numero_theme}.csv"
    elif [ "$niveau" = "niveau3" ]; then
        fichier_question="questions/difficile${numero_theme}.csv"
    fi

    if [ ! -f "$fichier_question" ]; then
        echo "Fichier questions introuvable : $fichier_question"
        sleep 3
        return
    fi

    echo "+++++++++QUIZZ++++++++"
    echo "Thème: $Theme_actuel"
    echo "Niveau: $niveau"
    echo "______________________"
    sleep 2

    #  IFS='|' sans espace — lecture correcte des champs
    # variable 'ligne' remplacée par les vraies variables lues
    while IFS='|' read -r question C1 C2 C3 C4 bonne; do

        # Ignorer lignes vides ou commentaires (filtre de sécurité)
        [ -z "$question" ] && continue
        [[ "$question" == \#* ]] && continue

        # nettoyage des espaces et \r parasites sur TOUS les champs
        # question=$(echo "$question" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        #C1=$(echo "$C1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        #C2=$(echo "$C2" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        #C3=$(echo "$C3" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        #C4=$(echo "$C4" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        #bonne=$(echo "$bonne" | tr -d '[:space:]\r')

        clear
        echo "=== Question $numeroquest/$total ==="
        echo "Thème : $Theme_actuel"
        echo "Score : $score"
        echo ""
        echo " $question"
        echo ""
        echo "  [1] $C1"
        echo "  [2] $C2"
        echo "  [3] $C3"
        echo "  [4] $C4"
        echo ""
        echo -n "Votre réponse? (1-4) : "
        read reponse </dev/tty

        while [ "$reponse" != '1' -a "$reponse" != '2' -a "$reponse" != '3' -a "$reponse" != '4' -a "$reponse" != 'q' ]; do
            echo "Option invalide"
            sleep 1
            echo -n "Votre réponse? (1-4) : "
            read reponse </dev/tty
        done

        if [ "$reponse" = "$bonne" ]; then
            echo ""
            echo "Bonne réponse ! +1 point"
            notif "Bien joué !"
            score=$((score + 1))
        elif [ "$reponse" = "q" ]; then
             echo "Une autre fois alors"
             return
        else
            local texte_bonne=""
            if [ "$bonne" = "1" ]; then texte_bonne="$C1"
            elif [ "$bonne" = "2" ]; then texte_bonne="$C2"
            elif [ "$bonne" = "3" ]; then texte_bonne="$C3"
            elif [ "$bonne" = "4" ]; then texte_bonne="$C4"
            fi
            echo ""
            echo " Mauvaise réponse."
            echo "La bonne réponse était : $texte_bonne"
            notif "Pas de chance !"
        fi

        numeroquest=$((numeroquest + 1))
        sleep 3

    # pipeline propre — grep filtre, shuf mélange, head limite à $total
    done < <(grep -v '^#' "$fichier_question" | grep -v '^[[:space:]]*$' | shuf | head -n $total)

    resultat "$score" "$total" "$niveau"
}

accueil
    while true; do
        clear
        echo -e "\a" 
        notif "Entrer le numéro correspondant à votre choix"
        echo "================================"
        echo "      ****MasterLin****      "
        echo "================================"
        echo "	[1] Jouer"
        echo "	[2] A propos"	
        echo "	[3] Historique"	
        echo "	[4] Quitter"
        echo "Entrez votre choix:"
        read choix
    
        while [ -z "$choix" ]; do
            echo "Redéfinissez votre choix"
            read choix
        done

        while [ "$choix" != '1' -a "$choix" != '2' -a "$choix" != '3' -a "$choix" != '4' ]; do
            echo "Redéfinissez votre choix"
            read choix
        done

        if [ "$choix" = '1' ]; then
            clear
            Mode
            
        elif [ "$choix" = '2' ];then
            clear
            echo "=======❓A propos❓======"
            echo "	------------------------------------------"
            echo "	|MasterLin — Jeu de quiz Linux           |"
            echo "	|3 modules : fichiers, texte, permissions|"
            echo "	|3 niveaux par module                    |"
            echo "	|Questions aléatoires a chaque partie    |"
            echo "	|#en cours# mode assistance et duel      |"
            echo "	-----------------------------------------"
            echo "Appuyez sur Entree pour revenir..."
            read

        elif [ "$choix" = '3' ]; then
            clear
            echo "====HISTORIQUE===="
            echo ""
            if [ -f MasterLin/historique.txt ]; then
                cat MasterLin/historique.txt
            else
                echo "Pas de scores pour le moment"
            fi
            echo ""
            echo "Appuyer sur Entrer pour revenir"
            read
            
        elif [ "$choix" = '4' ]; then
        echo " "
        echo "See you"
            sleep 2
            clear
            exit 0
        fi
    done

if [ -n "$pid_msg1" ]; then
        kill "$pid_msg1" 2>/dev/null
        wait "$pid_msg1" 2>/dev/null
    fi


