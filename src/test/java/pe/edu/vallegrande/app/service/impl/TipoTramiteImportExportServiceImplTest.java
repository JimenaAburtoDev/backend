package pe.edu.vallegrande.app.service.impl;

import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import pe.edu.vallegrande.app.dto.ImportResult;
import pe.edu.vallegrande.app.service.TipoTramiteService;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.Mockito.*;

class TipoTramiteImportExportServiceImplTest {

    @Test
    void importsDataFromGeneratedTemplateAndSkipsItsInstructionsRow() throws Exception {
        TipoTramiteService service = mock(TipoTramiteService.class);
        TipoTramiteImportExportServiceImpl importer = new TipoTramiteImportExportServiceImpl(service);
        byte[] filledTemplate;

        try (XSSFWorkbook workbook = new XSSFWorkbook(
                new ByteArrayInputStream(importer.generateTemplateExcel()));
             ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var dataRow = workbook.getSheetAt(0).getRow(6);
            dataRow.getCell(0).setCellValue("TEST-001");
            dataRow.getCell(1).setCellValue("TEST PROCEDURE");
            dataRow.getCell(2).setCellValue("TEST");
            dataRow.getCell(3).setCellValue("Description");
            dataRow.getCell(4).setCellValue("Requirements");
            dataRow.getCell(5).setCellValue(5);
            dataRow.getCell(6).setCellValue(true);
            dataRow.getCell(7).setCellValue("2026-01-15");
            workbook.write(output);
            filledTemplate = output.toByteArray();
        }

        MockMultipartFile file = new MockMultipartFile(
                "file",
                "plantilla-tipos-tramite.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                filledTemplate);
        ImportResult result = importer.importFromExcel(file);

        assertEquals(1, result.getTotalProcessed());
        assertEquals(1, result.getTotalImported());
        assertEquals(0, result.getTotalRejected());
        verify(service).save(argThat(tipo -> "TEST-001".equals(tipo.getCodigo())
                && "TEST PROCEDURE".equals(tipo.getNombre())));
    }
}
