package pe.edu.vallegrande.app.service.impl;

import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import pe.edu.vallegrande.app.repository.TipoTramiteRepository;

import java.io.ByteArrayOutputStream;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@SpringBootTest
@ActiveProfiles("test")
class TipoTramiteImportTransactionTest {

    @Autowired
    private TipoTramiteImportExportServiceImpl importer;

    @Autowired
    private TipoTramiteRepository repository;

    @Test
    void excelImportKeepsValidRowsWhenAnotherRowIsRejected() throws Exception {
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        String firstName = "FIRST IMPORT " + suffix;
        String secondName = "SECOND IMPORT " + suffix;
        byte[] workbookBytes;

        try (XSSFWorkbook workbook = new XSSFWorkbook();
             ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet("Tipos");
            var header = sheet.createRow(0);
            String[] headers = {
                    "codigo", "nombre", "categoria", "descripcion",
                    "requisitos", "plazoEstimadoDias", "requiereDocumentos", "vigentDesde"
            };
            for (int i = 0; i < headers.length; i++) {
                header.createCell(i).setCellValue(headers[i]);
            }

            createRow(sheet, 1, "IMPORT-1-" + suffix, firstName);
            createRow(sheet, 2, "IMPORT-2-" + suffix, firstName);
            createRow(sheet, 3, "IMPORT-3-" + suffix, secondName);

            workbook.write(output);
            workbookBytes = output.toByteArray();
        }

        MockMultipartFile file = new MockMultipartFile(
                "file",
                "procedures.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                workbookBytes);

        var result = importer.importFromExcel(file);

        assertEquals(3, result.getTotalProcessed());
        assertEquals(2, result.getTotalImported(),
                result.getErrors().stream()
                        .map(error -> error.getRow() + ": " + error.getReason())
                        .toList()
                        .toString());
        assertEquals(1, result.getTotalRejected());
        assertTrue(repository.existsByNombreIgnoreCase(firstName));
        assertTrue(repository.existsByNombreIgnoreCase(secondName));
    }

    private void createRow(org.apache.poi.ss.usermodel.Sheet sheet, int rowIndex,
                           String code, String name) {
        var row = sheet.createRow(rowIndex);
        row.createCell(0).setCellValue(code);
        row.createCell(1).setCellValue(name);
        row.createCell(2).setCellValue("TEST");
        row.createCell(3).setCellValue("Test description");
        row.createCell(4).setCellValue("Test requirements");
        row.createCell(5).setCellValue(5);
        row.createCell(6).setCellValue(true);
        row.createCell(7).setCellValue("2026-01-15");
    }
}
