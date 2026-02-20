@echo off
REM ========================================
REM Script para gestionar bases de datos Docker (Windows)
REM ========================================

setlocal enabledelayedexpansion

:menu
cls
echo ==========================================
echo   Gestor de Bases de Datos Docker
echo   ERROR_REF_TEL
echo ==========================================
echo.
echo Selecciona una opcion:
echo.
echo   1) Iniciar TODAS las bases de datos
echo   2) Iniciar solo MySQL
echo   3) Iniciar solo PostgreSQL
echo   4) Iniciar solo SQL Server
echo   5) Detener todas las bases de datos
echo   6) Ver estado de los contenedores
echo   7) Ver logs
echo   8) Cargar datos en MySQL
echo   9) Cargar datos en PostgreSQL
echo   10) Cargar datos en SQL Server
echo   11) Acceder a MySQL CLI
echo   12) Acceder a PostgreSQL CLI
echo   13) Acceder a SQL Server CLI
echo   14) Limpiar todo (CUIDADO: borra datos)
echo   0) Salir
echo.

set /p opcion="Selecciona una opcion: "

if "%opcion%"=="1" goto iniciar_todas
if "%opcion%"=="2" goto iniciar_mysql
if "%opcion%"=="3" goto iniciar_postgres
if "%opcion%"=="4" goto iniciar_sqlserver
if "%opcion%"=="5" goto detener_todas
if "%opcion%"=="6" goto ver_estado
if "%opcion%"=="7" goto ver_logs
if "%opcion%"=="8" goto cargar_mysql
if "%opcion%"=="9" goto cargar_postgres
if "%opcion%"=="10" goto cargar_sqlserver
if "%opcion%"=="11" goto acceder_mysql
if "%opcion%"=="12" goto acceder_postgres
if "%opcion%"=="13" goto acceder_sqlserver
if "%opcion%"=="14" goto limpiar_todo
if "%opcion%"=="0" goto salir

echo Opcion invalida
pause
goto menu

:iniciar_todas
echo.
echo [INFO] Iniciando todas las bases de datos...
docker-compose up -d
echo.
echo [OK] Bases de datos iniciadas
echo.
echo Acceso:
echo   MySQL:        localhost:3306 (usuario: usuario, password: password123)
echo   PostgreSQL:   localhost:5432 (usuario: usuario, password: password123)
echo   SQL Server:   localhost:1433 (usuario: sa, password: Password123!)
echo.
echo Interfaces web:
echo   phpMyAdmin:   http://localhost:8080
echo   pgAdmin:      http://localhost:8081 (admin@admin.com / admin123)
echo.
pause
goto menu

:iniciar_mysql
echo.
echo [INFO] Iniciando MySQL...
docker-compose up -d mysql phpmyadmin
echo.
echo [OK] MySQL iniciado
echo.
echo Acceso:
echo   MySQL:        localhost:3306 (usuario: usuario, password: password123)
echo   phpMyAdmin:   http://localhost:8080
echo.
pause
goto menu

:iniciar_postgres
echo.
echo [INFO] Iniciando PostgreSQL...
docker-compose up -d postgres pgadmin
echo.
echo [OK] PostgreSQL iniciado
echo.
echo Acceso:
echo   PostgreSQL:   localhost:5432 (usuario: usuario, password: password123)
echo   pgAdmin:      http://localhost:8081 (admin@admin.com / admin123)
echo.
pause
goto menu

:iniciar_sqlserver
echo.
echo [INFO] Iniciando SQL Server...
docker-compose up -d sqlserver
echo.
echo [OK] SQL Server iniciado
echo.
echo Acceso:
echo   SQL Server:   localhost:1433 (usuario: sa, password: Password123!)
echo.
echo [NOTA] SQL Server tarda ~30 segundos en estar listo
echo.
pause
goto menu

:detener_todas
echo.
echo [INFO] Deteniendo todas las bases de datos...
docker-compose down
echo.
echo [OK] Bases de datos detenidas
echo.
pause
goto menu

:ver_estado
echo.
echo Estado de los contenedores:
echo.
docker-compose ps
echo.
pause
goto menu

:ver_logs
echo.
echo Ver logs de:
echo   1) MySQL
echo   2) PostgreSQL
echo   3) SQL Server
echo   4) Todos
echo.
set /p log_opt="Opcion: "

if "%log_opt%"=="1" docker-compose logs mysql
if "%log_opt%"=="2" docker-compose logs postgres
if "%log_opt%"=="3" docker-compose logs sqlserver
if "%log_opt%"=="4" docker-compose logs

pause
goto menu

:cargar_mysql
echo.
echo [INFO] Cargando datos en MySQL...
echo.

if not exist "error_ref_tel_output" (
    echo [ERROR] La carpeta error_ref_tel_output no existe
    echo Ejecuta primero: procesar-error-ref-tel.bat
    pause
    goto menu
)

echo Cargando participantes...
docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output\participantes_inserts.sql

echo Cargando afores...
docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output\afores_inserts.sql

echo Cargando domicilios...
docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output\domicilios_inserts.sql

echo Cargando marcas...
docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output\marcas_inserts.sql

echo Cargando telefonos...
docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output\telefonos_inserts.sql

echo.
echo [OK] Datos cargados exitosamente en MySQL
echo.
pause
goto menu

:cargar_postgres
echo.
echo [INFO] Cargando datos en PostgreSQL...
echo.

if not exist "error_ref_tel_output" (
    echo [ERROR] La carpeta error_ref_tel_output no existe
    echo Ejecuta primero: procesar-error-ref-tel.bat
    pause
    goto menu
)

echo Cargando participantes...
docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output\participantes_inserts.sql

echo Cargando afores...
docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output\afores_inserts.sql

echo Cargando domicilios...
docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output\domicilios_inserts.sql

echo Cargando marcas...
docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output\marcas_inserts.sql

echo Cargando telefonos...
docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output\telefonos_inserts.sql

echo.
echo [OK] Datos cargados exitosamente en PostgreSQL
echo.
pause
goto menu

:cargar_sqlserver
echo.
echo [INFO] Cargando datos en SQL Server...
echo.

if not exist "error_ref_tel_output" (
    echo [ERROR] La carpeta error_ref_tel_output no existe
    echo Ejecuta primero: procesar-error-ref-tel.bat
    pause
    goto menu
)

echo Cargando participantes...
docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel -i /data/participantes_inserts.sql

echo Cargando afores...
docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel -i /data/afores_inserts.sql

echo Cargando domicilios...
docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel -i /data/domicilios_inserts.sql

echo Cargando marcas...
docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel -i /data/marcas_inserts.sql

echo Cargando telefonos...
docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel -i /data/telefonos_inserts.sql

echo.
echo [OK] Datos cargados exitosamente en SQL Server
echo.
pause
goto menu

:acceder_mysql
echo.
echo [INFO] Conectando a MySQL...
docker exec -it error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel
pause
goto menu

:acceder_postgres
echo.
echo [INFO] Conectando a PostgreSQL...
docker exec -it error_ref_tel_postgres psql -U usuario -d error_ref_tel
pause
goto menu

:acceder_sqlserver
echo.
echo [INFO] Conectando a SQL Server...
docker exec -it error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "Password123!" -d ErrorRefTel
pause
goto menu

:limpiar_todo
echo.
echo [ADVERTENCIA] Esto eliminara todos los contenedores y datos
set /p confirmacion="Estas seguro? (escribe SI para confirmar): "

if /i "%confirmacion%"=="SI" (
    echo.
    echo [INFO] Eliminando contenedores y volumenes...
    docker-compose down -v
    echo.
    echo [OK] Todo limpio
    echo.
) else (
    echo [INFO] Operacion cancelada
)

pause
goto menu

:salir
echo.
echo Hasta luego!
exit /b 0
