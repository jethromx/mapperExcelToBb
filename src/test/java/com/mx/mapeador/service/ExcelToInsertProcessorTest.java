package com.mx.mapeador.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;

import java.io.IOException;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Tests para el procesador de Excel a INSERT
 */
class ExcelToInsertProcessorTest {

    private ExcelToInsertProcessor processor;

    @BeforeEach
    void setUp() {
        processor = new ExcelToInsertProcessor();
    }

    @Test
    void testProcessorInstantiation() {
        assertNotNull(processor);
    }

    @Test
    void testProcessExcelToInserts_InvalidFile() {
        Exception exception = assertThrows(IOException.class, () -> {
            processor.processExcelToInserts(
                "archivo_no_existe.xlsx",
                "Hoja1",
                "columna",
                "tabla"
            );
        });
        assertNotNull(exception);
    }

    @Test
    void testProcessAndSaveToFile_InvalidFile() {
        Exception exception = assertThrows(IOException.class, () -> {
            processor.processAndSaveToFile(
                "archivo_no_existe.xlsx",
                "Hoja1",
                "columna",
                "tabla",
                "output.sql"
            );
        });
        assertNotNull(exception);
    }

    /**
     * Test específico para el archivo ERROR_REF_TEL.xlsx
     * Hoja: "360 7-2"
     * Columna: "Response"
     *
     * Para ejecutar este test, asegúrate de que el archivo esté en la ubicación correcta.
     * Puedes configurar la ruta como variable de entorno o en application.properties
     */
    @Test
    void testValidarErrorRefTel() {
        // Configurar la ruta del archivo
        // Puedes cambiar esta ruta según donde esté tu archivo
        String excelFile = System.getenv("ERROR_REF_TEL_PATH");

        if (excelFile == null || excelFile.isEmpty()) {
            // Ruta por defecto (cambiar según tu ubicación)
            excelFile = "ERROR_REF_TEL.xlsx";
        }

        String sheetName = "360 7-2";
        String columnName = "Response";
        String tableName = "error_ref_tel";

        System.out.println("========================================");
        System.out.println("  Test de validación ERROR_REF_TEL.xlsx");
        System.out.println("========================================");
        System.out.println("Archivo:  " + excelFile);
        System.out.println("Hoja:     " + sheetName);
        System.out.println("Columna:  " + columnName);
        System.out.println("Tabla:    " + tableName);
        System.out.println("========================================");

        try {
            // Verificar que el archivo existe
            java.io.File file = new java.io.File(excelFile);
            if (!file.exists()) {
                System.out.println("⚠️  SKIP: Archivo no encontrado en: " + excelFile);
                System.out.println("    Coloca el archivo en la ubicación correcta o");
                System.out.println("    configura la variable de entorno ERROR_REF_TEL_PATH");
                return; // Skip el test si el archivo no existe
            }

            // Procesar el archivo
            var inserts = processor.processExcelToInserts(
                excelFile,
                sheetName,
                columnName,
                tableName
            );

            // Validaciones
            assertNotNull(inserts, "La lista de inserts no debe ser null");
            System.out.println("\n✅ Procesamiento exitoso!");
            System.out.println("   Total de INSERTs generados: " + inserts.size());

            if (!inserts.isEmpty()) {
                System.out.println("\n📝 Primeros 3 INSERTs generados:");
                System.out.println("-----------------------------------");
                for (int i = 0; i < Math.min(3, inserts.size()); i++) {
                    System.out.println((i+1) + ". " + inserts.get(i));
                }
                if (inserts.size() > 3) {
                    System.out.println("   ... y " + (inserts.size() - 3) + " más.");
                }
            }

            // Guardar el resultado en un archivo
            String outputFile = "error_ref_tel_inserts.sql";
            processor.processAndSaveToFile(
                excelFile,
                sheetName,
                columnName,
                tableName,
                outputFile
            );

            System.out.println("\n💾 Archivo guardado en: " + outputFile);
            System.out.println("========================================\n");

        } catch (IllegalArgumentException e) {
            System.err.println("❌ Error de configuración: " + e.getMessage());
            fail("Error validando el archivo: " + e.getMessage());
        } catch (IOException e) {
            System.err.println("❌ Error de I/O: " + e.getMessage());
            fail("Error procesando el archivo: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("❌ Error inesperado: " + e.getMessage());
            e.printStackTrace();
            fail("Error inesperado: " + e.getMessage());
        }
    }

    // Nota: Para tests más completos de procesamiento de Excel,
    // se necesitaría crear archivos Excel de prueba o usar mocks.
    // Los tests anteriores verifican el comportamiento básico del procesador.
}
