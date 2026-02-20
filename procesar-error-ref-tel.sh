#!/usr/bin/env bash

# ========================================
# Script Universal para Mac/Linux
# Procesador ERROR_REF_TEL.xlsx
# ========================================
# Hoja: "360 7-2"
# Columna: "Response" (contiene JSON complejo con datos de AFORE)
# Genera múltiples archivos SQL (uno por tabla) con datos normalizados

set -e  # Exit on error

echo "=========================================="
echo "  Procesador ERROR_REF_TEL.xlsx"
echo "  (Generador Multi-Tabla)"
echo "=========================================="
echo ""

# Configuración
OUTPUT_DIR="error_ref_tel_output"

# Solicitar la ruta del archivo si no se proporciona
if [ -z "$1" ]; then
    echo "Por favor, indica la ubicación del archivo ERROR_REF_TEL.xlsx"
    echo ""
    read -p "Ruta del archivo: " EXCEL_FILE
else
    EXCEL_FILE="$1"
fi

# Verificar que el archivo existe
if [ ! -f "$EXCEL_FILE" ]; then
    echo ""
    echo "❌ Error: El archivo '$EXCEL_FILE' no existe"
    echo ""
    echo "Uso: $0 <ruta_completa_del_archivo>"
    echo "Ejemplo: $0 /Users/tu_usuario/Downloads/ERROR_REF_TEL.xlsx"
    echo ""
    exit 1
fi

echo ""
echo "Configuración:"
echo "  Archivo Excel: $EXCEL_FILE"
echo "  Hoja:          360 7-2"
echo "  Columna:       Response"
echo "  Dir. Salida:   $OUTPUT_DIR"
echo ""
echo "------------------------------------------"
echo "Compilando proyecto..."
echo "------------------------------------------"

# Compilar el proyecto
./gradlew build -q --console=plain > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "❌ Error al compilar el proyecto"
    ./gradlew build
    exit 1
fi

echo "✓ Proyecto compilado"
echo ""
echo "------------------------------------------"
echo "Procesando archivo Excel..."
echo "------------------------------------------"
echo ""

# Ejecutar el procesador especializado usando Gradle
./gradlew -q --console=plain javaexec \
    -Pmain=com.mx.mapeador.util.ProcessErrorRefTel \
    --args="\"$EXCEL_FILE\" \"$OUTPUT_DIR\""

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "  ✅ Proceso completado exitosamente"
    echo "=========================================="
    echo ""

    # Mostrar estadísticas de cada archivo generado
    if [ -d "$OUTPUT_DIR" ]; then
        echo "📊 Archivos generados en '$OUTPUT_DIR':"
        echo ""

        for file in "$OUTPUT_DIR"/*.sql; do
            if [ -f "$file" ]; then
                TOTAL_LINES=$(wc -l < "$file")
                FILE_SIZE=$(ls -lh "$file" | awk '{print $5}')
                BASENAME=$(basename "$file")
                echo "  📄 $BASENAME"
                echo "     - $TOTAL_LINES sentencias INSERT"
                echo "     - Tamaño: $FILE_SIZE"
                echo ""
            fi
        done

        # Preguntar si quiere ver una muestra
        read -p "¿Deseas ver las primeras 3 sentencias de participantes_inserts.sql? (s/n): " MOSTRAR
        if [ "$MOSTRAR" = "s" ] || [ "$MOSTRAR" = "S" ]; then
            echo ""
            echo "=========================================="
            echo "  Muestra de INSERTs generados"
            echo "=========================================="
            if [ -f "$OUTPUT_DIR/participantes_inserts.sql" ]; then
                head -3 "$OUTPUT_DIR/participantes_inserts.sql"
                TOTAL=$(wc -l < "$OUTPUT_DIR/participantes_inserts.sql")
                if [ $TOTAL -gt 3 ]; then
                    echo "..."
                    echo "(Mostrando 3 de $TOTAL líneas)"
                fi
            fi
            echo "=========================================="
        fi
    fi

    echo ""
    echo "💡 Ejecuta los SQL en tu base de datos en este orden:"
    echo "   1. mysql -u usuario -p database < $OUTPUT_DIR/participantes_inserts.sql"
    echo "   2. mysql -u usuario -p database < $OUTPUT_DIR/afores_inserts.sql"
    echo "   3. mysql -u usuario -p database < $OUTPUT_DIR/domicilios_inserts.sql"
    echo "   4. mysql -u usuario -p database < $OUTPUT_DIR/marcas_inserts.sql"
    echo "   5. mysql -u usuario -p database < $OUTPUT_DIR/telefonos_inserts.sql"
    echo ""
else
    echo ""
    echo "=========================================="
    echo "  ❌ Error durante el procesamiento"
    echo "=========================================="
    echo ""
    echo "Código de error: $EXIT_CODE"
    echo ""
    exit 1
fi
