package com.mx.mapeador.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Tests para el procesador especializado de ERROR_REF_TEL
 */
class ErrorRefTelProcessorTest {

    private ErrorRefTelProcessor processor;

    @BeforeEach
    void setUp() {
        processor = new ErrorRefTelProcessor();
    }

    @Test
    void testProcessorInstantiation() {
        assertNotNull(processor);
    }

    /**
     * Test para procesar el archivo ERROR_REF_TEL.xlsx real
     */
    @Test
    void testProcessErrorRefTelFile() {
        String excelFile = System.getenv("ERROR_REF_TEL_PATH");

        if (excelFile == null || excelFile.isEmpty()) {
            excelFile = "ERROR_REF_TEL.xlsx";
        }

        java.io.File file = new java.io.File(excelFile);
        if (!file.exists()) {
            System.out.println("⚠️  SKIP: Archivo no encontrado en: " + excelFile);
            System.out.println("    Coloca el archivo en la ubicación correcta o");
            System.out.println("    configura la variable de entorno ERROR_REF_TEL_PATH");
            return;
        }

        System.out.println("========================================");
        System.out.println("  Test ERROR_REF_TEL Procesador");
        System.out.println("========================================");
        System.out.println("Archivo: " + excelFile);
        System.out.println("----------------------------------------");

        try {
            Map<String, List<String>> result = processor.processErrorRefTel(excelFile);

            assertNotNull(result, "El resultado no debe ser null");

            // Verificar que se generaron inserts para cada tabla
            assertTrue(result.containsKey("participantes"), "Debe contener participantes");
            assertTrue(result.containsKey("afores"), "Debe contener afores");
            assertTrue(result.containsKey("domicilios"), "Debe contener domicilios");
            assertTrue(result.containsKey("marcas"), "Debe contener marcas");
            assertTrue(result.containsKey("telefonos"), "Debe contener telefonos");

            // Mostrar estadísticas
            System.out.println("\n✅ Procesamiento exitoso!");
            System.out.println("\n📊 Estadísticas:");
            for (Map.Entry<String, List<String>> entry : result.entrySet()) {
                System.out.println("   " + entry.getKey() + ": " + entry.getValue().size() + " INSERTs");
            }

            // Mostrar muestra de participantes
            List<String> participantes = result.get("participantes");
            if (!participantes.isEmpty()) {
                System.out.println("\n📝 Primer INSERT de participantes:");
                System.out.println("-----------------------------------");
                System.out.println(participantes.get(0).substring(0, Math.min(200, participantes.get(0).length())) + "...");
            }

            // Validar que al menos hay datos
            assertFalse(result.get("participantes").isEmpty(), "Debe haber al menos un participante");

            System.out.println("\n========================================\n");

        } catch (IOException e) {
            fail("Error procesando archivo: " + e.getMessage());
        }
    }
}
