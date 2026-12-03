#!/usr/bin/env bash
set -euo pipefail
TARGET=${1:?storage or sql}
MODE=${2:-preview}
case "$TARGET" in storage|sql) ;; *) exit 2;; esac
case "$MODE" in validate|preview|deploy) ;; *) exit 2;; esac
RG=femi-$TARGET-rg
ARGS=(-g "$RG" -n "$TARGET-poc" -f "$TARGET/azuredeploy.json" -p "@$TARGET/azuredeploy.parameters.json")
if [[ "$TARGET" == sql ]]; then
 : "${SQL_ADMIN_PASSWORD:?Set SQL_ADMIN_PASSWORD securely}"
 ARGS+=("adminPassword=$SQL_ADMIN_PASSWORD")
fi
az deployment group validate "${ARGS[@]}" -o none
if [[ "$MODE" != validate ]]; then az deployment group what-if "${ARGS[@]}" --mode Incremental; fi
if [[ "$MODE" == deploy ]]; then
 az deployment group create "${ARGS[@]}" --mode Incremental --query properties.outputs
 bash scripts/verify.sh "$TARGET"
fi
