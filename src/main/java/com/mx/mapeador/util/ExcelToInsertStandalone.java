package com.mx.mapeador.util;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.FileInputStream;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * Script independiente para convertir Excel con columnas JSON a sentencias INSERT.
 * No requiere Spring Boot, puede ejecutarse directamente.
 *
 * Uso desde línea de comandos:
 * java com.mx.mapeador.util.ExcelToInsertStandalone <archivo.xlsx> <hoja> <columna> <tabla> [salida.sql]
 */
public class ExcelToInsertStandalone {

    private static final ObjectMapper objectMapper = new ObjectMapper();

    public static void main(String[] args) {
        if (args.length < 4) {
            System.out.println("Uso: java ExcelToInsertStandalone <archivo.xlsx> <hoja> <columna> <tabla> [salida.sql]");
            System.out.println();
            System.out.println("Parámetros:");
            System.out.println("  archivo.xlsx - Ruta del archivo Excel");
            System.out.println("  hoja        - Nombre de la hoja a procesar");
            System.out.println("  columna     - Nombre de la columna con datos JSON");
            System.out.println("  tabla       - Nombre de la tabla para los INSERT");
            System.out.println("  salida.sql  - Archivo de salida (opcional, por defecto 'inserts.sql')");
            System.exit(1);
        }

        String excelFile = args[0];
        String sheetName = args[1];
        String columnName = args[2];
        String tableName = args[3];
        String outputFile = args.length > 4 ? args[4] : "inserts.sql";

        try {
            System.out.println("=================================================");
            System.out.println("  GENERADOR DE INSERTS DESDE EXCEL CON JSON");
            System.out.println("=================================================");
            System.out.println("Archivo Excel: " + excelFile);
            System.out.println("Hoja:          " + sheetName);
            System.out.println("Columna:       " + columnName);
            System.out.println("Tabla:         " + tableName);
            System.out.println("Salida:        " + outputFile);
            System.out.println("-------------------------------------------------\n");

            List<String> inserts = processExcel(excelFile, sheetName, columnName, tableName);

            // Guardar en archivo
            try (PrintWriter writer = new PrintWriter(new FileWriter(outputFile))) {
                for (String insert : inserts) {
                    writer.println(insert);
                }
            }

            System.out.println("✓ Proceso completado exitosamente!");
            System.out.println("✓ Se generaron " + inserts.size() + " sentencias INSERT");
            System.out.println("✓ Guardadas en: " + outputFile);

            if (!inserts.isEmpty()) {
                System.out.println("\nPrimera sentencia generada:");
                System.out.println("-------------------------------------------------");
                System.out.println(inserts.get(0));
            }

        } catch (Exception e) {
            System.err.println("❌ ERROR: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }

    private static List<String> processExcel(String excelFile, String sheetName,
                                             String columnName, String tableName) throws Exception {
        List<String> inserts = new ArrayList<>();

        try (FileInputStream fis = new FileInputStream(excelFile);
             Workbook workbook = new XSSFWorkbook(fis)) {

            // Obtener la hoja
            Sheet sheet = workbook.getSheet(sheetName);
            if (sheet == null) {
                throw new IllegalArgumentException("La hoja '" + sheetName + "' no existe");
            }

            // Obtener índice de la columna
            Row headerRow = sheet.getRow(0);
            if (headerRow == null) {
                throw new IllegalArgumentException("No hay fila de encabezados");
            }

            int columnIndex = findColumnIndex(headerRow, columnName);
            if (columnIndex == -1) {
                throw new IllegalArgumentException("La columna '" + columnName + "' no existe");
            }

            System.out.println("Procesando " + sheet.getLastRowNum() + " filas...\n");

            // Procesar cada fila
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                Cell cell = row.getCell(columnIndex);
                if (cell == null || cell.getCellType() == CellType.BLANK) continue;

                String jsonData = getCellValue(cell);
                if (jsonData != null && !jsonData.trim().isEmpty()) {
                    String insert = generateInsert(jsonData, tableName, i);
                    if (insert != null) {
                        inserts.add(insert);
                    }
                }
            }
        }

        return inserts;
    }

    private static int findColumnIndex(Row headerRow, String columnName) {
        for (Cell cell : headerRow) {
            String value = getCellValue(cell);
            if (value != null && value.trim().equalsIgnoreCase(columnName.trim())) {
                return cell.getColumnIndex();
            }
        }
        return -1;
    }

    private static String getCellValue(Cell cell) {
        if (cell == null) return null;

        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield cell.getDateCellValue().toString();
                } else {
                    double value = cell.getNumericCellValue();
                    // Si es un número entero, no mostrar decimales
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

    private static String generateInsert(String jsonData, String tableName, int rowNum) {
        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> data = objectMapper.readValue(jsonData, Map.class);

            if (data.isEmpty()) {
                System.out.println("Advertencia: JSON vacío en fila " + rowNum);
                return null;
            }

            StringBuilder insert = new StringBuilder("INSERT INTO ");
            insert.append(tableName).append(" (");

            List<String> columns = new ArrayList<>(data.keySet());
            insert.append(String.join(", ", columns));
            insert.append(") VALUES (");

            List<String> values = new ArrayList<>();
            for (String column : columns) {
                values.add(formatValue(data.get(column)));
            }

            insert.append(String.join(", ", values));
            insert.append(");");

            return insert.toString();

        } catch (Exception e) {
            System.err.println("Error en fila " + rowNum + ": " + e.getMessage());
            return null;
        }
    }

    private static String formatValue(Object value) {
        if (value == null) {
            return "NULL";
        }

        if (value instanceof String) {
            String str = (String) value;
            str = str.replace("'", "''"); // Escapar comillas
            return "'" + str + "'";
        }

        if (value instanceof Number || value instanceof Boolean) {
            return value.toString();
        }

        // Para objetos complejos, convertir a JSON
        try {
            String json = objectMapper.writeValueAsString(value);
            json = json.replace("'", "''");
            return "'" + json + "'";
        } catch (Exception e) {
            return "'" + value.toString().replace("'", "''") + "'";
        }
    }
}
