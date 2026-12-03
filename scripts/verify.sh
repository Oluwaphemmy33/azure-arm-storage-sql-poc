#!/usr/bin/env bash
set -euo pipefail
case "${1:?target}" in
storage) az storage account list -g femi-storage-rg --query '[].{name:name,network:publicNetworkAccess,tls:minimumTlsVersion}' -o table ;;
sql) SERVER=$(az deployment group show -g femi-sql-rg -n sql-poc --query properties.outputs.serverName.value -o tsv)
az sql db show -g femi-sql-rg -s "$SERVER" -n femi-sqldb01 --query '{name:name,status:status,useFreeLimit:useFreeLimit,behavior:freeLimitExhaustionBehavior}'
[[ $(az sql db show -g femi-sql-rg -s "$SERVER" -n femi-sqldb01 --query useFreeLimit -o tsv) == true ]]
[[ $(az sql db show -g femi-sql-rg -s "$SERVER" -n femi-sqldb01 --query freeLimitExhaustionBehavior -o tsv) == AutoPause ]] ;;
*) exit 2;; esac
