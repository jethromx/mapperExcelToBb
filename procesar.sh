#!/usr/bin/env bash
# ========================================
# Script Launcher Universal
# Detecta el SO y ejecuta el script apropiado
# ========================================

# Detectar el sistema operativo
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
    # Windows
    echo "Detectado: Windows"
    echo "Ejecutando procesar-error-ref-tel.bat..."
    echo ""
    cmd.exe /c procesar-error-ref-tel.bat "$@"
else
    # Mac/Linux
    echo "Detectado: Unix/Linux/Mac"
    echo "Ejecutando procesar-error-ref-tel.sh..."
    echo ""
    bash procesar-error-ref-tel.sh "$@"
fi
