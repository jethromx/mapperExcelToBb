@echo off
REM ========================================
REM Script Universal para Windows
REM Procesador ERROR_REF_TEL.xlsx
REM ========================================

setlocal enabledelayedexpansion

echo ==========================================
echo   Procesador ERROR_REF_TEL.xlsx
echo   (Generador Multi-Tabla)
echo ==========================================
echo.

REM Verificar argumentos
if "%~1"=="" (
    echo Por favor, indica la ubicacion del archivo ERROR_REF_TEL.xlsx
    echo.
    set /p EXCEL_FILE="Ruta del archivo: "
) else (
    set EXCEL_FILE=%~1
)

REM Verificar que el archivo existe
if not exist "%EXCEL_FILE%" (
    echo.
    echo ERROR: El archivo '%EXCEL_FILE%' no existe
    echo.
    echo Uso: procesar-error-ref-tel.bat ^<ruta_completa_del_archivo^>
    echo Ejemplo: procesar-error-ref-tel.bat C:\Users\usuario\Downloads\ERROR_REF_TEL.xlsx
    echo.
    pause
    exit /b 1
)

set OUTPUT_DIR=error_ref_tel_output

echo.
echo Configuracion:
echo   Archivo Excel: %EXCEL_FILE%
echo   Hoja:          360 7-2
echo   Columna:       Response
echo   Dir. Salida:   %OUTPUT_DIR%
echo.
echo ------------------------------------------
echo Compilando proyecto...
echo ------------------------------------------

REM Compilar el proyecto
call gradlew.bat build -q --console=plain >nul 2>&1

if errorlevel 1 (
    echo ERROR al compilar el proyecto
    call gradlew.bat build
    pause
    exit /b 1
)

echo [OK] Proyecto compilado
echo.
echo ------------------------------------------
echo Procesando archivo Excel...
echo ------------------------------------------
echo.

REM Ejecutar el procesador
call gradlew.bat -q --console=plain javaexec -Pmain=com.mx.mapeador.util.ProcessErrorRefTel --args="%EXCEL_FILE% %OUTPUT_DIR%"

if errorlevel 1 (
    echo.
    echo ==========================================
    echo   ERROR durante el procesamiento
    echo ==========================================
    echo.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo   Proceso completado exitosamente
echo ==========================================
echo.

REM Mostrar estadisticas
if exist "%OUTPUT_DIR%" (
    echo Archivos generados en '%OUTPUT_DIR%':
    echo.

    for %%f in (%OUTPUT_DIR%\*.sql) do (
        set FILE=%%~nxf
        for /f %%i in ('find /c /v "" ^< "%%f"') do set LINES=%%i
        echo   [*] !FILE! - !LINES! sentencias INSERT
    )

    echo.
    set /p MOSTRAR="Deseas ver las primeras 3 sentencias de participantes_inserts.sql? (s/n): "

    if /i "!MOSTRAR!"=="s" (
        echo.
        echo ==========================================
        echo   Muestra de INSERTs generados
        echo ==========================================
        if exist "%OUTPUT_DIR%\participantes_inserts.sql" (
            powershell -Command "Get-Content '%OUTPUT_DIR%\participantes_inserts.sql' -TotalCount 3"
            echo ...
        )
        echo ==========================================
    )
)

echo.
echo Ejecuta los SQL en tu base de datos en este orden:
echo   1. sqlcmd -S servidor -d database -i %OUTPUT_DIR%\participantes_inserts.sql
echo   2. sqlcmd -S servidor -d database -i %OUTPUT_DIR%\afores_inserts.sql
echo   3. sqlcmd -S servidor -d database -i %OUTPUT_DIR%\domicilios_inserts.sql
echo   4. sqlcmd -S servidor -d database -i %OUTPUT_DIR%\marcas_inserts.sql
echo   5. sqlcmd -S servidor -d database -i %OUTPUT_DIR%\telefonos_inserts.sql
echo.

pause
