package com.mx.mapeador.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.FileInputStream;
import java.io.IOException;
import java.util.*;

/**
 * Servicio para procesar archivos Excel y generar sentencias INSERT de base de datos
 * a partir de columnas que contienen datos en formato JSON.
 */
@Service
public class ExcelToInsertProcessor {

    private final ObjectMapper objectMapper;

    public ExcelToInsertProcessor() {
        this.objectMapper = new ObjectMapper();
    }

    /**
     * Procesa un archivo Excel y genera sentencias INSERT basadas en datos JSON.
     *
     * @param excelFilePath  Ruta completa del archivo Excel
     * @param worksheetName  Nombre de la hoja a procesar
     * @param columnName     Nombre de la columna que contiene JSON
     * @param tableName      Nombre de la tabla para los INSERT
     * @return Lista de sentencias INSERT generadas
     * @throws IOException Si hay error al leer el archivo
     */
    public List<String> processExcelToInserts(String excelFilePath, String worksheetName,
                                              String columnName, String tableName) throws IOException {

        List<String> insertStatements = new ArrayList<>();

        try (FileInputStream fis = new FileInputStream(excelFilePath);
             Workbook workbook = new XSSFWorkbook(fis)) {

            // 1. Leer la hoja especificada
            Sheet sheet = workbook.getSheet(worksheetName);
            if (sheet == null) {
                throw new IllegalArgumentException("La hoja '" + worksheetName + "' no existe en el archivo");
            }

            // 2. Encontrar el índice de la columna
            Row headerRow = sheet.getRow(0);
            if (headerRow == null) {
                throw new IllegalArgumentException("El archivo no tiene fila de encabezados");
            }

            int columnIndex = findColumnIndex(headerRow, columnName);
            if (columnIndex == -1) {
                throw new IllegalArgumentException("La columna '" + columnName + "' no existe en la hoja");
            }

            // 3. Leer los datos de la columna y procesar JSON
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) {
                    continue;
                }

                Cell cell = row.getCell(columnIndex);
                if (cell == null || cell.getCellType() == CellType.BLANK) {
                    continue;
                }

                String jsonData = getCellValueAsString(cell);
                if (jsonData != null && !jsonData.trim().isEmpty()) {
                    // 4. Generar INSERT desde JSON
                    String insertStatement = generateInsertFromJson(jsonData, tableName, i);
                    if (insertStatement != null) {
                        insertStatements.add(insertStatement);
                    }
                }
            }
        }

        return insertStatements;
    }

    /**
     * Encuentra el índice de una columna por su nombre.
     */
    private int findColumnIndex(Row headerRow, String columnName) {
        for (Cell cell : headerRow) {
            String cellValue = getCellValueAsString(cell);
            if (cellValue != null && cellValue.trim().equalsIgnoreCase(columnName.trim())) {
                return cell.getColumnIndex();
            }
        }
        return -1;
    }

    /**
     * Obtiene el valor de una celda como String.
     */
    private String getCellValueAsString(Cell cell) {
        if (cell == null) {
            return null;
        }

        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield cell.getDateCellValue().toString();
                } else {
                    yield String.valueOf(cell.getNumericCellValue());
                }
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> cell.getCellFormula();
            default -> null;
        };
    }

    /**
     * Genera una sentencia INSERT a partir de una cadena JSON.
     *
     * @param jsonData  Cadena JSON con los datos
     * @param tableName Nombre de la tabla
     * @param rowNumber Número de fila (para logging/debug)
     * @return Sentencia INSERT generada o null si hay error
     */
    private String generateInsertFromJson(String jsonData, String tableName, int rowNumber) {
        try {
            // Parsear JSON a un Map
            @SuppressWarnings("unchecked")
            Map<String, Object> data = objectMapper.readValue(jsonData, Map.class);

            if (data.isEmpty()) {
                System.out.println("Advertencia: JSON vacío en fila " + rowNumber);
                return null;
            }

            // Construir la sentencia INSERT
            StringBuilder insert = new StringBuilder();
            insert.append("INSERT INTO ").append(tableName).append(" (");

            List<String> columns = new ArrayList<>(data.keySet());
            insert.append(String.join(", ", columns));
            insert.append(") VALUES (");

            List<String> values = new ArrayList<>();
            for (String column : columns) {
                Object value = data.get(column);
                values.add(formatValue(value));
            }

            insert.append(String.join(", ", values));
            insert.append(");");

            return insert.toString();

        } catch (Exception e) {
            System.err.println("Error procesando JSON en fila " + rowNumber + ": " + e.getMessage());
            System.err.println("JSON: " + jsonData);
            return null;
        }
    }

    /**
     * Formatea un valor para incluirlo en una sentencia SQL.
     */
    private String formatValue(Object value) {
        if (value == null) {
            return "NULL";
        }

        if (value instanceof String) {
            // Escapar comillas simples
            String strValue = (String) value;
            strValue = strValue.replace("'", "''");
            return "'" + strValue + "'";
        }

        if (value instanceof Number || value instanceof Boolean) {
            return value.toString();
        }

        // Para objetos complejos, convertir a JSON string
        try {
            String jsonStr = objectMapper.writeValueAsString(value);
            jsonStr = jsonStr.replace("'", "''");
            return "'" + jsonStr + "'";
        } catch (Exception e) {
            return "'" + value.toString().replace("'", "''") + "'";
        }
    }

    /**
     * Procesa un archivo Excel y escribe los INSERT en un archivo de salida.
     *
     * @param excelFilePath    Ruta del archivo Excel
     * @param worksheetName    Nombre de la hoja
     * @param columnName       Nombre de la columna con JSON
     * @param tableName        Nombre de la tabla
     * @param outputFilePath   Ruta del archivo de salida
     * @throws IOException Si hay error al leer/escribir archivos
     */
    public void processAndSaveToFile(String excelFilePath, String worksheetName,
                                     String columnName, String tableName,
                                     String outputFilePath) throws IOException {
        List<String> inserts = processExcelToInserts(excelFilePath, worksheetName, columnName, tableName);

        // Guardar en archivo
        java.nio.file.Files.write(
            java.nio.file.Paths.get(outputFilePath),
            inserts,
            java.nio.charset.StandardCharsets.UTF_8
        );

        System.out.println("Se generaron " + inserts.size() + " sentencias INSERT");
        System.out.println("Guardadas en: " + outputFilePath);
    }
}
