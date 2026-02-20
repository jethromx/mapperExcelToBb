# Mapeador - Generador de INSERT desde Excel con JSON

Este proyecto procesa archivos Excel con columnas JSON complejas y genera sentencias INSERT SQL para bases de datos relacionales.

## 📋 Caso de Uso Principal: ERROR_REF_TEL.xlsx

El proyecto está optimizado para procesar el archivo **ERROR_REF_TEL.xlsx** que contiene:
- **Hoja**: "360 7-2"
- **Columna**: "Response" (JSON complejo con datos de AFORE)
- **Resultado**: 5 tablas relacionales normalizadas

## ✅ Características

- ✅ Procesa JSON complejo con arrays y objetos anidados
- ✅ Genera tablas relacionales normalizadas
- ✅ Soporte para múltiples bases de datos (MySQL, PostgreSQL, SQL Server)
- ✅ Scripts multiplataforma (Windows/Mac/Linux)
- ✅ **Docker integrado** para bases de datos instantáneas
- ✅ Interfaces web (phpMyAdmin, pgAdmin)

## 🔧 Requisitos

- Java 21
- Gradle (incluido con wrapper)
- Docker Desktop (opcional, para usar bases de datos Docker)

## 🚀 Inicio Rápido

### 1️⃣ Procesar el archivo Excel

**Windows:**
```cmd
procesar-error-ref-tel.bat C:\ruta\ERROR_REF_TEL.xlsx
```

**Mac/Linux:**
```bash
./procesar-error-ref-tel.sh /ruta/ERROR_REF_TEL.xlsx
```

### 2️⃣ Levantar base de datos con Docker 🐳

**Windows:**
```cmd
docker-db.bat
```

**Mac/Linux:**
```bash
./docker-db.sh
```

Esto abre un menú interactivo donde puedes:
- ✅ Iniciar MySQL, PostgreSQL o SQL Server
- ✅ Cargar datos automáticamente
- ✅ Acceder a interfaces web (phpMyAdmin en :8080, pgAdmin en :8081)

**O usa comandos directos:**
```bash
# Iniciar todas las bases de datos
docker-compose up -d

# Solo MySQL
docker-compose up -d mysql phpmyadmin

# Solo PostgreSQL
docker-compose up -d postgres pgadmin

# Solo SQL Server
docker-compose up -d sqlserver
```

### 3️⃣ Acceso a Bases de Datos

| Base de Datos | Puerto | Usuario | Password | Interfaz Web |
|---------------|--------|---------|----------|--------------|
| MySQL | 3306 | usuario | password123 | http://localhost:8080 |
| PostgreSQL | 5432 | usuario | password123 | http://localhost:8081 |
| SQL Server | 1433 | sa | Password123! | - |

📖 **Guía completa Docker**: Ver [DOCKER_README.md](DOCKER_README.md)

---

## 🗄️ Crear Base de Datos (Sin Docker)

Si prefieres instalar localmente:

### MySQL
```bash
mysql -u usuario -p database < schema_error_ref_tel.sql
```

### PostgreSQL
```bash
psql -U usuario -d database -f schema_error_ref_tel_postgresql.sql
```

### SQL Server
Ejecutar en SSMS: `schema_error_ref_tel_sqlserver.sql`

## Estructura del Proyecto

```
src/main/java/com/mx/mapeador/
├── MapeadorApplication.java                 # Aplicación principal Spring Boot
├── service/
│   └── ExcelToInsertProcessor.java         # Servicio para procesar Excel
├── cli/
│   └── ExcelToInsertScript.java            # Script interactivo CLI
└── util/
    └── ExcelToInsertStandalone.java        # Script standalone sin Spring
```

## Notas Importantes

- El archivo Excel debe tener encabezados en la primera fila
- La columna JSON debe contener datos JSON válidos
- Los valores de tipo String se escapan automáticamente para SQL
- Los valores NULL en JSON se convierten a NULL en SQL
- Se soportan tipos: String, Number, Boolean, y objetos JSON complejos

## Manejo de Errores

El script maneja automáticamente:
- Archivos Excel no encontrados
- Hojas que no existen
- Columnas que no existen
- JSON inválido (se omite la fila con error)
- Caracteres especiales en valores de texto

## Desarrollo

Para compilar el proyecto:

```bash
./gradlew clean build
```

Para ejecutar tests:

```bash
./gradlew test
```

## Licencia

Este proyecto es de uso interno.
