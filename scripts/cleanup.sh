#!/usr/bin/env bash
set -euo pipefail
az account show -o table
read -rp 'Type DELETE to remove femi-storage-rg and femi-sql-rg (including ALL contents): ' answer
[[ "$answer" == DELETE ]] || exit 1
for t in storage sql; do az group delete -n femi-$t-rg --yes; done
