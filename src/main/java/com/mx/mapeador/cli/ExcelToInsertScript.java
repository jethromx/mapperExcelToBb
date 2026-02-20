package com.mx.mapeador.cli;

import com.mx.mapeador.service.ExcelToInsertProcessor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;

import java.util.List;
import java.util.Scanner;

/**
 * Script CLI para procesar archivos Excel y generar sentencias INSERT.
 *
 * Uso:
 * 1. Ejecutar el script
 * 2. Ingresar el nombre del archivo Excel
 * 3. Ingresar el nombre de la hoja
 * 4. Ingresar el nombre de la columna con JSON
 * 5. Ingresar el nombre de la tabla destino
 * 6. El script generará un archivo con las sentencias INSERT
 */
@SpringBootApplication
@ComponentScan(basePackages = "com.mx.mapeador")
public class ExcelToInsertScript {

    public static void main(String[] args) {
        SpringApplication.run(ExcelToInsertScript.class, args);
    }

    @Bean
    public CommandLineRunner run(ExcelToInsertProcessor processor) {
        return args -> {
            Scanner scanner = new Scanner(System.in);

            try {
                System.out.println("=================================================");
                System.out.println("  GENERADOR DE INSERTS DESDE EXCEL CON JSON");
                System.out.println("=================================================\n");

                // 1. Solicitar nombre del archivo Excel
                System.out.print("1. Ingrese la ruta completa del archivo Excel: ");
                String excelFilePath = scanner.nextLine().trim();

                // 2. Solicitar nombre de la hoja
                System.out.print("2. Ingrese el nombre de la hoja (worksheet): ");
                String worksheetName = scanner.nextLine().trim();

                // 3. Solicitar nombre de la columna
                System.out.print("3. Ingrese el nombre de la columna que contiene JSON: ");
                String columnName = scanner.nextLine().trim();

                // 4. Solicitar nombre de la tabla
                System.out.print("4. Ingrese el nombre de la tabla para los INSERT: ");
                String tableName = scanner.nextLine().trim();

                // 5. Solicitar archivo de salida (opcional)
                System.out.print("5. Ingrese la ruta del archivo de salida (Enter para 'inserts.sql'): ");
                String outputPath = scanner.nextLine().trim();
                if (outputPath.isEmpty()) {
                    outputPath = "inserts.sql";
                }

                System.out.println("\n-------------------------------------------------");
                System.out.println("Procesando archivo...");
                System.out.println("-------------------------------------------------\n");

                // Procesar el archivo
                List<String> inserts = processor.processExcelToInserts(
                    excelFilePath,
                    worksheetName,
                    columnName,
                    tableName
                );

                // Guardar en archivo
                java.nio.file.Files.write(
                    java.nio.file.Paths.get(outputPath),
                    inserts,
                    java.nio.charset.StandardCharsets.UTF_8
                );

                System.out.println("✓ Proceso completado exitosamente!");
                System.out.println("✓ Se generaron " + inserts.size() + " sentencias INSERT");
                System.out.println("✓ Guardadas en: " + outputPath);
                System.out.println("\nPrimeras 3 sentencias generadas:");
                System.out.println("-------------------------------------------------");

                for (int i = 0; i < Math.min(3, inserts.size()); i++) {
                    System.out.println(inserts.get(i));
                }

                if (inserts.size() > 3) {
                    System.out.println("... y " + (inserts.size() - 3) + " más.");
                }

            } catch (Exception e) {
                System.err.println("\n❌ ERROR: " + e.getMessage());
                e.printStackTrace();
            } finally {
                scanner.close();
            }
        };
    }
}
