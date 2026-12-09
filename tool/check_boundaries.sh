#!/usr/bin/env bash
# Verifica que el dominio financiero no dependa de la interfaz ni de la base.
# Regla 1 del proyecto: no mezclar lógica financiera con componentes visuales.
set -euo pipefail
cd "$(dirname "$0")/.."

forbidden='package:(flutter|material_ui|drift|sqlite3|flutter_riverpod|go_router|path_provider)'
if grep -rEn "import ['\"]$forbidden" packages/finance_core/lib; then
  echo "ERROR: finance_core importa dependencias de interfaz o persistencia." >&2
  exit 1
fi

# El dinero nunca se representa con double en el dominio.
if grep -rEn '\bdouble\b' packages/finance_core/lib | grep -vE ':[0-9]+:\s*//'; then
  echo "ERROR: finance_core usa double. Usar Money (enteros)." >&2
  exit 1
fi

echo "Límites de arquitectura OK."
