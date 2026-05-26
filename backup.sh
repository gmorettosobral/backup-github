#!/bin/bash
echo "========================"
echo "AUTOMATIC GITHUB BACKUP"
echo "========================"
echo ""
if ! command -v git &> /dev/null; then
echo "Git not found. Downloading..."
sudo apt-get install git -y
echo "Git downloaded"
fi

configurar_ssh() {
echo ""
echo "--- Setting up SSH with GitHub ---"
echo ""

if [ -f ~/.ssh/id_rsa.pub ]; then
echo "SSH key already exist, using it..."
else
echo "Generating SSH key"
ssh-keygen -t rsa -b 4096 -C "$EMAIL" -N "" -f ~/.ssh/id_rsa
echo "Key generated"
fi
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_rsa
chmod 644 ~/.ssh/id_rsa.pub
ssh-keyscan -t rsa github.com >> ~/.ssh/known_hosts 2>/dev/null

echo ""
echo "================================="
echo "Copy this key and add in GitHub"
echo "================================="
echo ""
cat ~/.ssh/id_rsa.pub
echo ""
echo "============================================"
echo ""
echo "Now do this on GitHub"
echo "1. Go to Github.com"
echo "2. Click your profile photo - Settings"
echo "3. SSH and GPG keys - New ssh key"
echo "4. Paste the key above and save"
echo ""
read -p "When done press enter to continue"

echo ""
echo "Testing Github connection..."
  SSH_OUTPUT=$(ssh -T git@github.com 2>&1)
  echo "$SSH_OUTPUT"
 
  if echo "$SSH_OUTPUT" | grep -q "successfully authenticated"; then
echo "SSH configured successfully"
else 
echo ""
echo "SSH connection failed"
echo "Make sure you pasted the correct key on Github"
read -p "Press ENTER to try again or Ctrl+C to exit..."
configurar_ssh
fi
}

echo "Setting up GitHub --"
echo ""
read -p "Your full name:" NOME
read -p "Your Github email adress:" EMAIL
read -p "Your repository name:" REPO
read -p "Which folder do you want to backup?" ORIGEM
echo ""
echo "Setting up Git..."
git config --global user.name "$NOME"
git config --global user.email "$EMAIL"
configurar_ssh

echo "Git configured"
DESTINO=~/backup-github
mkdir -p $DESTINO
echo ""
echo "Copying files..."
cp -r $ORIGEM/* $DESTINO/
echo "Files copied"
cat > $DESTINO/README.md << EOF
# Backup - $(date '+%Y-%m-%s')

Automated backup created by backup.sh

## Contents
Backup of: $ORIGEM
Created at: $(date '+%Y-%m-%d %H:%M:%S')
Created by: $NOME
EOF
echo ""
echo "Starting Github repo"
cd $DESTINO
git init
git add .
git commit -m "backup: $(date '+%Y-%m-%d %H:%M:%S')"
git branch -M main
git remote add origin git@github.com:$NOME/$REPO.git
git push -u origin main
if [ $? -eq 0 ]; then
echo ""
echo "====================================="
echo "Backup sent successfully"
echo "Access: https://github.com/$NOME/$REPO"
echo "====================================="
else
echo "Error sending to Github"
fi
echo ""
echo "Saving schedule settings"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$DIR/backup-config.txt"
cat > $CONFIG << EOF
NOME=$NOME
EMAIL=$EMAIL
REPO=$REPO
ORIGEM=$ORIGEM
EOF
echo ""
echo "To schedule the weekly backup, add it to crontab:"
echo "0 2 * * 0 $DIR/backup-semanal.sh"
