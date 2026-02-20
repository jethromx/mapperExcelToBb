#!/usr/bin/env bash

# ========================================
# Script para gestionar bases de datos Docker
# ========================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "=========================================="
echo "  Gestor de Bases de Datos Docker"
echo "  ERROR_REF_TEL"
echo "=========================================="
echo ""

# Función para mostrar el menú
mostrar_menu() {
    echo "Selecciona una opción:"
    echo ""
    echo "  1) Iniciar TODAS las bases de datos"
    echo "  2) Iniciar solo MySQL"
    echo "  3) Iniciar solo PostgreSQL"
    echo "  4) Iniciar solo SQL Server"
    echo "  5) Detener todas las bases de datos"
    echo "  6) Ver estado de los contenedores"
    echo "  7) Ver logs"
    echo "  8) Cargar datos en MySQL"
    echo "  9) Cargar datos en PostgreSQL"
    echo "  10) Cargar datos en SQL Server"
    echo "  11) Acceder a MySQL CLI"
    echo "  12) Acceder a PostgreSQL CLI"
    echo "  13) Acceder a SQL Server CLI"
    echo "  14) Limpiar todo (CUIDADO: borra datos)"
    echo "  0) Salir"
    echo ""
}

# Función para iniciar todas las BD
iniciar_todas() {
    echo -e "${GREEN}Iniciando todas las bases de datos...${NC}"
    docker-compose up -d
    echo ""
    echo -e "${GREEN}✓ Bases de datos iniciadas${NC}"
    echo ""
    echo "Acceso:"
    echo "  MySQL:        localhost:3306 (usuario: usuario, password: password123)"
    echo "  PostgreSQL:   localhost:5432 (usuario: usuario, password: password123)"
    echo "  SQL Server:   localhost:1433 (usuario: sa, password: Password123!)"
    echo ""
    echo "Interfaces web:"
    echo "  phpMyAdmin:   http://localhost:8080"
    echo "  pgAdmin:      http://localhost:8081 (admin@admin.com / admin123)"
    echo ""
}

# Función para iniciar MySQL
iniciar_mysql() {
    echo -e "${GREEN}Iniciando MySQL...${NC}"
    docker-compose up -d mysql phpmyadmin
    echo ""
    echo -e "${GREEN}✓ MySQL iniciado${NC}"
    echo ""
    echo "Acceso:"
    echo "  MySQL:        localhost:3306 (usuario: usuario, password: password123)"
    echo "  phpMyAdmin:   http://localhost:8080"
    echo ""
}

# Función para iniciar PostgreSQL
iniciar_postgres() {
    echo -e "${GREEN}Iniciando PostgreSQL...${NC}"
    docker-compose up -d postgres pgadmin
    echo ""
    echo -e "${GREEN}✓ PostgreSQL iniciado${NC}"
    echo ""
    echo "Acceso:"
    echo "  PostgreSQL:   localhost:5432 (usuario: usuario, password: password123)"
    echo "  pgAdmin:      http://localhost:8081 (admin@admin.com / admin123)"
    echo ""
}

# Función para iniciar SQL Server
iniciar_sqlserver() {
    echo -e "${GREEN}Iniciando SQL Server...${NC}"
    docker-compose up -d sqlserver
    echo ""
    echo -e "${GREEN}✓ SQL Server iniciado${NC}"
    echo ""
    echo "Acceso:"
    echo "  SQL Server:   localhost:1433 (usuario: sa, password: Password123!)"
    echo ""
    echo -e "${YELLOW}Nota: SQL Server tarda ~30 segundos en estar listo${NC}"
    echo ""
}

# Función para detener
detener_todas() {
    echo -e "${YELLOW}Deteniendo todas las bases de datos...${NC}"
    docker-compose down
    echo ""
    echo -e "${GREEN}✓ Bases de datos detenidas${NC}"
    echo ""
}

# Función para ver estado
ver_estado() {
    echo -e "${BLUE}Estado de los contenedores:${NC}"
    echo ""
    docker-compose ps
    echo ""
}

# Función para ver logs
ver_logs() {
    echo "Selecciona qué logs ver:"
    echo "  1) MySQL"
    echo "  2) PostgreSQL"
    echo "  3) SQL Server"
    echo "  4) Todos"
    echo ""
    read -p "Opción: " log_opt

    case $log_opt in
        1)
            docker-compose logs -f mysql
            ;;
        2)
            docker-compose logs -f postgres
            ;;
        3)
            docker-compose logs -f sqlserver
            ;;
        4)
            docker-compose logs -f
            ;;
        *)
            echo -e "${RED}Opción inválida${NC}"
            ;;
    esac
}

# Función para cargar datos en MySQL
cargar_datos_mysql() {
    echo -e "${GREEN}Cargando datos en MySQL...${NC}"
    echo ""

    if [ ! -d "error_ref_tel_output" ]; then
        echo -e "${RED}Error: La carpeta error_ref_tel_output no existe${NC}"
        echo "Ejecuta primero: ./procesar-error-ref-tel.sh"
        return 1
    fi

    echo "Cargando participantes..."
    docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output/participantes_inserts.sql

    echo "Cargando afores..."
    docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output/afores_inserts.sql

    echo "Cargando domicilios..."
    docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output/domicilios_inserts.sql

    echo "Cargando marcas..."
    docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output/marcas_inserts.sql

    echo "Cargando teléfonos..."
    docker exec -i error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel < error_ref_tel_output/telefonos_inserts.sql

    echo ""
    echo -e "${GREEN}✓ Datos cargados exitosamente en MySQL${NC}"
    echo ""
}

# Función para cargar datos en PostgreSQL
cargar_datos_postgres() {
    echo -e "${GREEN}Cargando datos en PostgreSQL...${NC}"
    echo ""

    if [ ! -d "error_ref_tel_output" ]; then
        echo -e "${RED}Error: La carpeta error_ref_tel_output no existe${NC}"
        echo "Ejecuta primero: ./procesar-error-ref-tel.sh"
        return 1
    fi

    echo "Cargando participantes..."
    docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output/participantes_inserts.sql

    echo "Cargando afores..."
    docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output/afores_inserts.sql

    echo "Cargando domicilios..."
    docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output/domicilios_inserts.sql

    echo "Cargando marcas..."
    docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output/marcas_inserts.sql

    echo "Cargando teléfonos..."
    docker exec -i error_ref_tel_postgres psql -U usuario -d error_ref_tel < error_ref_tel_output/telefonos_inserts.sql

    echo ""
    echo -e "${GREEN}✓ Datos cargados exitosamente en PostgreSQL${NC}"
    echo ""
}

# Función para cargar datos en SQL Server
cargar_datos_sqlserver() {
    echo -e "${GREEN}Cargando datos en SQL Server...${NC}"
    echo ""

    if [ ! -d "error_ref_tel_output" ]; then
        echo -e "${RED}Error: La carpeta error_ref_tel_output no existe${NC}"
        echo "Ejecuta primero: ./procesar-error-ref-tel.sh"
        return 1
    fi

    echo "Cargando participantes..."
    docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel -i /data/participantes_inserts.sql

    echo "Cargando afores..."
    docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel -i /data/afores_inserts.sql

    echo "Cargando domicilios..."
    docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel -i /data/domicilios_inserts.sql

    echo "Cargando marcas..."
    docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel -i /data/marcas_inserts.sql

    echo "Cargando teléfonos..."
    docker exec -i error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel -i /data/telefonos_inserts.sql

    echo ""
    echo -e "${GREEN}✓ Datos cargados exitosamente en SQL Server${NC}"
    echo ""
}

# Función para acceder a MySQL CLI
acceder_mysql() {
    echo -e "${BLUE}Conectando a MySQL...${NC}"
    docker exec -it error_ref_tel_mysql mysql -uusuario -ppassword123 error_ref_tel
}

# Función para acceder a PostgreSQL CLI
acceder_postgres() {
    echo -e "${BLUE}Conectando a PostgreSQL...${NC}"
    docker exec -it error_ref_tel_postgres psql -U usuario -d error_ref_tel
}

# Función para acceder a SQL Server CLI
acceder_sqlserver() {
    echo -e "${BLUE}Conectando a SQL Server...${NC}"
    docker exec -it error_ref_tel_sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'Password123!' -d ErrorRefTel
}

# Función para limpiar todo
limpiar_todo() {
    echo -e "${RED}ADVERTENCIA: Esto eliminará todos los contenedores y datos${NC}"
    read -p "¿Estás seguro? (escribe 'SI' para confirmar): " confirmacion

    if [ "$confirmacion" == "SI" ]; then
        echo -e "${YELLOW}Eliminando contenedores y volúmenes...${NC}"
        docker-compose down -v
        echo ""
        echo -e "${GREEN}✓ Todo limpio${NC}"
        echo ""
    else
        echo -e "${YELLOW}Operación cancelada${NC}"
    fi
}

# Menú principal
while true; do
    mostrar_menu
    read -p "Selecciona una opción: " opcion
    echo ""

    case $opcion in
        1)
            iniciar_todas
            ;;
        2)
            iniciar_mysql
            ;;
        3)
            iniciar_postgres
            ;;
        4)
            iniciar_sqlserver
            ;;
        5)
            detener_todas
            ;;
        6)
            ver_estado
            ;;
        7)
            ver_logs
            ;;
        8)
            cargar_datos_mysql
            ;;
        9)
            cargar_datos_postgres
            ;;
        10)
            cargar_datos_sqlserver
            ;;
        11)
            acceder_mysql
            ;;
        12)
            acceder_postgres
            ;;
        13)
            acceder_sqlserver
            ;;
        14)
            limpiar_todo
            ;;
        0)
            echo "¡Hasta luego!"
            exit 0
            ;;
        *)
            echo -e "${RED}Opción inválida${NC}"
            echo ""
            ;;
    esac

    read -p "Presiona Enter para continuar..."
    clear
done
