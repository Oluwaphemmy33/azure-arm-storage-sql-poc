#!/usr/bin/env bash
set -euo pipefail
: "${1:?Usage: bash scripts/setup-azure.sh SUBSCRIPTION_ID}"
az account set --subscription "$1"
SUB=$(az account show --query id -o tsv)
for p in Microsoft.Storage Microsoft.Sql; do az provider register -n "$p" --wait; done
for t in storage sql; do
 az group create -n femi-$t-rg -l swedencentral --tags Owner=Femi CostCenter=Lab Environment=Development -o none
done
umask 077
CRED=$(mktemp)
az ad sp create-for-rbac --name femi-storage-sql-poc --role Contributor --scopes "/subscriptions/$SUB/resourceGroups/femi-storage-rg" "/subscriptions/$SUB/resourceGroups/femi-sql-rg" --json-auth > "$CRED"
echo "Credentials saved outside repository: $CRED. Copy into AZURE_CREDENTIALS securely, then delete file. Run setup only once."
