package com.mx.mapeador.util;

import com.mx.mapeador.service.ErrorRefTelProcessor;

/**
 * Script standalone para procesar ERROR_REF_TEL.xlsx con estructura JSON compleja.
 * Genera múltiples archivos SQL (uno por tabla) con datos relacionales normalizados.
 */
public class ProcessErrorRefTel {

    public static void main(String[] args) {
        if (args.length < 1) {
            System.out.println("Uso: ProcessErrorRefTel <archivo_ERROR_REF_TEL.xlsx> [directorio_salida]");
            System.out.println();
            System.out.println("Ejemplo:");
            System.out.println("  ProcessErrorRefTel ERROR_REF_TEL.xlsx output");
            System.out.println("  ProcessErrorRefTel ~/Downloads/ERROR_REF_TEL.xlsx .");
            System.exit(1);
        }

        String excelFile = args[0];
        String outputDir = args.length > 1 ? args[1] : ".";

        System.out.println("=======================================================");
        System.out.println("  PROCESADOR ESPECIALIZADO ERROR_REF_TEL.xlsx");
        System.out.println("=======================================================");
        System.out.println("Archivo:       " + excelFile);
        System.out.println("Hoja:          360 7-2");
        System.out.println("Columna:       Response");
        System.out.println("Dir. Salida:   " + outputDir);
        System.out.println("-------------------------------------------------------");
        System.out.println();

        try {
            // Verificar que el archivo existe
            java.io.File file = new java.io.File(excelFile);
            if (!file.exists()) {
                System.err.println("❌ Error: El archivo '" + excelFile + "' no existe");
                System.exit(1);
            }

            ErrorRefTelProcessor processor = new ErrorRefTelProcessor();

            System.out.println("Procesando archivo Excel...");
            System.out.println();

            processor.saveToFiles(excelFile, outputDir);

            System.out.println();
            System.out.println("=======================================================");
            System.out.println("  ✅ PROCESO COMPLETADO EXITOSAMENTE");
            System.out.println("=======================================================");
            System.out.println();
            System.out.println("Se generaron los siguientes archivos SQL:");
            System.out.println("  • " + outputDir + "/participantes_inserts.sql");
            System.out.println("  • " + outputDir + "/afores_inserts.sql");
            System.out.println("  • " + outputDir + "/domicilios_inserts.sql");
            System.out.println("  • " + outputDir + "/marcas_inserts.sql");
            System.out.println("  • " + outputDir + "/telefonos_inserts.sql");
            System.out.println();
            System.out.println("💡 Puedes ejecutarlos en tu base de datos en este orden:");
            System.out.println("   1. participantes_inserts.sql");
            System.out.println("   2. afores_inserts.sql");
            System.out.println("   3. domicilios_inserts.sql");
            System.out.println("   4. marcas_inserts.sql");
            System.out.println("   5. telefonos_inserts.sql");
            System.out.println();

        } catch (Exception e) {
            System.err.println();
            System.err.println("❌ ERROR: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}
