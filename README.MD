# Automated GitHub Backup

A bash script that automates file backups to GitHub with SSH authentication.

## Features
- Interactive setup — guides the user through GitHub SSH configuration
- Automatic SSH key generation
- Weekly automated backups via crontab
- Backup logs for tracking

## Scripts
- `backup.sh` — first time setup, configures SSH and sends first backup
- `backup-semanal.sh` — runs automatically every week via crontab

## Requirements
- Git
- SSH access to GitHub
- Ubuntu/Debian Linux

## Technologies
- Bash scripting
- Git
- SSH
- Crontab
