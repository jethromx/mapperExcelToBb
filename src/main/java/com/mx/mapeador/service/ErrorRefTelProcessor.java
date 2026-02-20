package com.mx.mapeador.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.FileInputStream;
import java.io.IOException;
import java.util.*;

/**
 * Procesador especializado para el archivo ERROR_REF_TEL.xlsx
 * Maneja la estructura JSON compleja del campo Response que contiene un array de objetos de Afore.
 */
@Service
public class ErrorRefTelProcessor {

    private final ObjectMapper objectMapper;

    public ErrorRefTelProcessor() {
        this.objectMapper = new ObjectMapper();
    }

    /**
     * Procesa el archivo ERROR_REF_TEL.xlsx y genera múltiples tablas relacionales.
     */
    public Map<String, List<String>> processErrorRefTel(String excelFilePath) throws IOException {
        Map<String, List<String>> allInserts = new HashMap<>();

        allInserts.put("participantes", new ArrayList<>());
        allInserts.put("afores", new ArrayList<>());
        allInserts.put("domicilios", new ArrayList<>());
        allInserts.put("marcas", new ArrayList<>());
        allInserts.put("telefonos", new ArrayList<>());

        try (FileInputStream fis = new FileInputStream(excelFilePath);
             Workbook workbook = new XSSFWorkbook(fis)) {

            Sheet sheet = workbook.getSheet("360 7-2");
            if (sheet == null) {
                throw new IllegalArgumentException("La hoja '360 7-2' no existe en el archivo");
            }

            Row headerRow = sheet.getRow(0);
            if (headerRow == null) {
                throw new IllegalArgumentException("El archivo no tiene fila de encabezados");
            }

            int columnIndex = findColumnIndex(headerRow, "Response");
            if (columnIndex == -1) {
                throw new IllegalArgumentException("La columna 'Response' no existe en la hoja");
            }

            System.out.println("Procesando " + sheet.getLastRowNum() + " filas...\n");

            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                Cell cell = row.getCell(columnIndex);
                if (cell == null || cell.getCellType() == CellType.BLANK) continue;

                String jsonData = getCellValueAsString(cell);
                if (jsonData != null && !jsonData.trim().isEmpty()) {
                    processJsonRecord(jsonData, i, allInserts);
                }
            }
        }

        return allInserts;
    }

    /**
     * Procesa un registro JSON y genera INSERTs para múltiples tablas.
     */
    private void processJsonRecord(String jsonData, int rowNum, Map<String, List<String>> allInserts) {
        try {
            // El JSON es un array, así que parseamos como JsonNode primero
            JsonNode rootNode = objectMapper.readTree(jsonData);

            if (!rootNode.isArray() || rootNode.size() == 0) {
                System.out.println("Advertencia: JSON vacío o no es array en fila " + rowNum);
                return;
            }

            // Procesar cada elemento del array (generalmente solo 1)
            for (JsonNode node : rootNode) {
                String nss = getTextValue(node, "Nss");
                String curp = getTextValue(node, "Curp");

                // 1. INSERT para tabla principal de participantes
                String participanteInsert = generateParticipanteInsert(node, nss, curp);
                if (participanteInsert != null) {
                    allInserts.get("participantes").add(participanteInsert);
                }

                // 2. INSERT para Afore
                JsonNode afore = node.get("Afore");
                if (afore != null) {
                    String aforeInsert = generateAforeInsert(afore, nss);
                    if (aforeInsert != null) {
                        allInserts.get("afores").add(aforeInsert);
                    }
                }

                // 3. INSERT para TelefonoAfore
                if (afore != null && afore.has("TelefonoAfore")) {
                    String telAfore = getTextValue(afore, "TelefonoAfore");
                    if (telAfore != null && !telAfore.isEmpty()) {
                        String telInsert = String.format(
                            "INSERT INTO telefonos (nss, tipo_telefono, telefono) VALUES (%s, 'AFORE', %s);",
                            formatValue(nss), formatValue(telAfore)
                        );
                        allInserts.get("telefonos").add(telInsert);
                    }
                }

                // 4. INSERT para Domicilios
                JsonNode domicilios = node.get("DomicilioList");
                if (domicilios != null && domicilios.isArray()) {
                    for (JsonNode domicilio : domicilios) {
                        String domicilioInsert = generateDomicilioInsert(domicilio, nss);
                        if (domicilioInsert != null) {
                            allInserts.get("domicilios").add(domicilioInsert);
                        }
                    }
                }

                // 5. INSERT para Marcas
                JsonNode marcas = node.get("Marcas");
                if (marcas != null && marcas.isArray()) {
                    for (JsonNode marca : marcas) {
                        String marcaInsert = generateMarcaInsert(marca, nss);
                        if (marcaInsert != null) {
                            allInserts.get("marcas").add(marcaInsert);
                        }
                    }
                }
            }

        } catch (Exception e) {
            System.err.println("Error procesando JSON en fila " + rowNum + ": " + e.getMessage());
        }
    }

    /**
     * Genera INSERT para la tabla principal de participantes.
     */
    private String generateParticipanteInsert(JsonNode node, String nss, String curp) {
        StringBuilder insert = new StringBuilder("INSERT INTO participantes (");
        StringBuilder values = new StringBuilder("VALUES (");

        addField(insert, values, "nss", nss);
        addField(insert, values, "curp", getTextValue(node, "Curp"));
        addField(insert, values, "apellido_paterno", getTextValue(node, "ApellidoPaterno"));
        addField(insert, values, "apellido_materno", getTextValue(node, "ApellidoMaterno"));
        addField(insert, values, "nombre", getTextValue(node, "Nombre"));
        addField(insert, values, "tipo_afiliacion", getTextValue(node, "TipoAfiliacion"));
        addField(insert, values, "fecha_aut_traspaso", getTextValue(node, "FechaAutTraspaso"));
        addField(insert, values, "fecha_inicio_afore", getTextValue(node, "FechaInicioAfore"));
        addField(insert, values, "fecha_nacimiento", getTextValue(node, "FechaNacimiento"));
        addField(insert, values, "sexo", getTextValue(node.path("Sexo"), "ClaveGenero"));
        addField(insert, values, "documento_probatorio", getTextValue(node, "DocumentoProbatorio"));
        addField(insert, values, "folio_doc_probatorio", getTextValue(node, "FolioDocProbatorio"));
        addField(insert, values, "curp_raiz", getTextValue(node, "CurpRaiz"));
        addField(insert, values, "clave_giro", getTextValue(node, "ClaveGiro"));
        addField(insert, values, "grado_estudios", getTextValue(node, "GradoEstudios"));
        addField(insert, values, "ocupacion", getTextValue(node, "Ocupacion"));
        addField(insert, values, "tipo_admin", getTextValue(node, "TipoAdmin"));
        addField(insert, values, "fecha_primera_afiliacion", getTextValue(node, "FechaPrimeraAfiliacion"));
        addField(insert, values, "nacionalidad", getTextValue(node, "Nacionalidad"));
        addField(insert, values, "entidad_nacimiento", getTextValue(node.path("EntidadNacimiento"), "ChCvEntidadFederativa"));

        // Kardex
        JsonNode kardex = node.get("Kardex");
        if (kardex != null) {
            addField(insert, values, "salario_diario_integrado", getTextValue(kardex, "SalarioDiarioIntegrado"));
            addField(insert, values, "periodo_pago", getTextValue(kardex, "PeriodoPago"));
        }

        // Remover la última coma
        insert.setLength(insert.length() - 2);
        values.setLength(values.length() - 2);

        insert.append(") ");
        values.append(");");

        return insert.toString() + values.toString();
    }

    /**
     * Genera INSERT para la tabla de afores.
     */
    private String generateAforeInsert(JsonNode afore, String nss) {
        return String.format(
            "INSERT INTO afores (nss, activo, clave_afore, descripcion_afore, telefono_afore, tipo_administracion) " +
            "VALUES (%s, %s, %s, %s, %s, %s);",
            formatValue(nss),
            formatValue(getTextValue(afore, "Activo")),
            formatValue(getTextValue(afore, "ClaveAfore")),
            formatValue(getTextValue(afore, "DescripcionAfore")),
            formatValue(getTextValue(afore, "TelefonoAfore")),
            formatValue(getTextValue(afore, "TipoAdministracion"))
        );
    }

    /**
     * Genera INSERT para la tabla de domicilios.
     */
    private String generateDomicilioInsert(JsonNode domicilio, String nss) {
        StringBuilder insert = new StringBuilder("INSERT INTO domicilios (");
        StringBuilder values = new StringBuilder("VALUES (");

        addField(insert, values, "nss", nss);
        addField(insert, values, "calle", getTextValue(domicilio, "Calle"));
        addField(insert, values, "ciudad", getTextValue(domicilio, "Ciudad"));
        addField(insert, values, "codigo_postal", getTextValue(domicilio, "CodigoPostal"));
        addField(insert, values, "colonia", getTextValue(domicilio, "Colonia"));
        addField(insert, values, "numero_exterior", getTextValue(domicilio, "numeroExterior"));
        addField(insert, values, "numero_interior", getTextValue(domicilio, "NumeroInterior"));
        addField(insert, values, "fecha_actualiza", getTextValue(domicilio, "FechaActualizaTrabajador"));
        addField(insert, values, "municipio", getTextValue(domicilio.path("NsarMunicipio"), "Descripcion"));
        addField(insert, values, "clave_municipio", getTextValue(domicilio.path("NsarMunicipio"), "ClaveMunicipio"));
        addField(insert, values, "tipo_domicilio", getTextValue(domicilio, "IdTipoDomicilio"));

        insert.setLength(insert.length() - 2);
        values.setLength(values.length() - 2);

        insert.append(") ");
        values.append(");");

        return insert.toString() + values.toString();
    }

    /**
     * Genera INSERT para la tabla de marcas.
     */
    private String generateMarcaInsert(JsonNode marca, String nss) {
        return String.format(
            "INSERT INTO marcas (nss, clave_proceso, descripcion_proceso) VALUES (%s, %s, %s);",
            formatValue(nss),
            formatValue(getTextValue(marca, "ClaveProceso")),
            formatValue(getTextValue(marca, "DescripcionProceso"))
        );
    }

    /**
     * Agrega un campo al INSERT.
     */
    private void addField(StringBuilder insert, StringBuilder values, String fieldName, String value) {
        insert.append(fieldName).append(", ");
        values.append(formatValue(value)).append(", ");
    }

    /**
     * Obtiene un valor de texto de un nodo JSON.
     */
    private String getTextValue(JsonNode node, String fieldName) {
        if (node == null || !node.has(fieldName)) {
            return null;
        }
        JsonNode fieldNode = node.get(fieldName);
        if (fieldNode == null || fieldNode.isNull()) {
            return null;
        }
        String value = fieldNode.asText().trim();
        return value.isEmpty() ? null : value;
    }

    /**
     * Formatea un valor para SQL.
     */
    private String formatValue(Object value) {
        if (value == null) {
            return "NULL";
        }

        if (value instanceof String) {
            String strValue = (String) value;
            strValue = strValue.replace("'", "''");
            return "'" + strValue + "'";
        }

        return "'" + value.toString().replace("'", "''") + "'";
    }

    private int findColumnIndex(Row headerRow, String columnName) {
        for (Cell cell : headerRow) {
            String cellValue = getCellValueAsString(cell);
            if (cellValue != null && cellValue.trim().equalsIgnoreCase(columnName.trim())) {
                return cell.getColumnIndex();
            }
        }
        return -1;
    }

    private String getCellValueAsString(Cell cell) {
        if (cell == null) return null;

        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield cell.getDateCellValue().toString();
                } else {
                    double value = cell.getNumericCellValue();
                    if (value == (long) value) {
                        yield String.valueOf((long) value);
                    } else {
                        yield String.valueOf(value);
                    }
                }
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> cell.getCellFormula();
            default -> null;
        };
    }

    /**
     * Guarda todos los INSERT en archivos separados por tabla.
     */
    public void saveToFiles(String excelFilePath, String outputDir) throws IOException {
        Map<String, List<String>> allInserts = processErrorRefTel(excelFilePath);

        java.nio.file.Path dirPath = java.nio.file.Paths.get(outputDir);
        if (!java.nio.file.Files.exists(dirPath)) {
            java.nio.file.Files.createDirectories(dirPath);
        }

        for (Map.Entry<String, List<String>> entry : allInserts.entrySet()) {
            String tableName = entry.getKey();
            List<String> inserts = entry.getValue();

            String fileName = outputDir + "/" + tableName + "_inserts.sql";
            java.nio.file.Files.write(
                java.nio.file.Paths.get(fileName),
                inserts,
                java.nio.charset.StandardCharsets.UTF_8
            );

            System.out.println("✓ " + tableName + ": " + inserts.size() + " INSERTs generados -> " + fileName);
        }
    }
}
