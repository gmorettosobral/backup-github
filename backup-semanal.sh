#!/bin/bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/backup-config.txt"
DATA=$(date '+Y%-%m-%d %H:%M:%S')
echo "Starting weekly backup - $DATA"
cp -r $ORIGEM/* $HOME/backup-github/
cd $HOME/backup-github
git add .
git commit -m "weekly backup: $DATA"
git push origin main
if [ $? -eq 0 ]; then
echo "[$DATA] Weekly backup sent successfully" >> "$DIR/backup.log"
else
echo "[$DATA] Weekly backup failed" >> "$DIR/backup.log"
fi
