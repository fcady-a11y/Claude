#!/bin/bash
# Script d'exécution des tests de connexion SauceDemo

set -e

echo "=== Installation des dépendances ==="
pip install -r requirements.txt -q

echo "=== Initialisation du navigateur Playwright ==="
rfbrowser init chromium

echo "=== Exécution des tests de connexion ==="
mkdir -p results screenshots

robot \
  --outputdir results \
  --loglevel INFO \
  --report report.html \
  --log log.html \
  --output output.xml \
  tests/login_tests.robot

echo "=== Tests terminés - résultats dans le dossier results/ ==="
