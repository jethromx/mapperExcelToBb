package com.mx.mapeador.example;

import com.mx.mapeador.service.ExcelToInsertProcessor;

import java.io.IOException;
import java.util.List;

/**
 * Ejemplo de uso del procesador de Excel a INSERT.
 * Este es un ejemplo programático de cómo usar el servicio.
 */
public class ExampleUsage {

    public static void main(String[] args) {
        ExcelToInsertProcessor processor = new ExcelToInsertProcessor();

        // Configuración de ejemplo
        String excelFilePath = "ejemplo.xlsx";
        String worksheetName = "Datos";
        String columnName = "json_data";
        String tableName = "usuarios";

        try {
            System.out.println("Procesando archivo Excel...\n");

            // Procesar el archivo y obtener los INSERT
            List<String> insertStatements = processor.processExcelToInserts(
                excelFilePath,
                worksheetName,
                columnName,
                tableName
            );

            // Imprimir los INSERT generados
            System.out.println("Se generaron " + insertStatements.size() + " sentencias INSERT:\n");
            for (String insert : insertStatements) {
                System.out.println(insert);
            }

            // O guardar directamente en un archivo
            String outputFile = "output_inserts.sql";
            processor.processAndSaveToFile(
                excelFilePath,
                worksheetName,
                columnName,
                tableName,
                outputFile
            );

        } catch (IOException e) {
            System.err.println("Error al procesar el archivo: " + e.getMessage());
            e.printStackTrace();
        } catch (IllegalArgumentException e) {
            System.err.println("Error de configuración: " + e.getMessage());
        }
    }

    /**
     * Ejemplo con manejo de múltiples columnas JSON en diferentes tablas
     */
    public static void processMultipleColumns() {
        ExcelToInsertProcessor processor = new ExcelToInsertProcessor();

        String excelFile = "datos_multiples.xlsx";
        String sheet = "Hoja1";

        // Procesar diferentes columnas para diferentes tablas
        String[][] configs = {
            {"usuarios_json", "usuarios"},
            {"direcciones_json", "direcciones"},
            {"contactos_json", "contactos"}
        };

        for (String[] config : configs) {
            String column = config[0];
            String table = config[1];

            try {
                System.out.println("Procesando columna '" + column + "' para tabla '" + table + "'...");
                processor.processAndSaveToFile(
                    excelFile,
                    sheet,
                    column,
                    table,
                    table + "_inserts.sql"
                );
            } catch (IOException e) {
                System.err.println("Error procesando " + column + ": " + e.getMessage());
            }
        }
    }
}
