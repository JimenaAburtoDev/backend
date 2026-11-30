package pe.edu.vallegrande.app.rest;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import pe.edu.vallegrande.app.dto.ImportResult;
import pe.edu.vallegrande.app.service.TipoTramiteService;
import pe.edu.vallegrande.app.service.impl.TipoTramiteImportExportServiceImpl;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertSame;
import static org.mockito.Mockito.*;

class TipoTramiteRestTest {

    @Test
    void csvRouteUsesExcelImporterForXlsxFile() throws Exception {
        TipoTramiteService service = mock(TipoTramiteService.class);
        TipoTramiteImportExportServiceImpl importer = mock(TipoTramiteImportExportServiceImpl.class);
        TipoTramiteRest controller = new TipoTramiteRest(service, importer);
        MockMultipartFile file = new MockMultipartFile(
                "file",
                "plantilla-tipos-tramite.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                new byte[] {1});
        ImportResult expected = new ImportResult(1, 1, 0, List.of());
        when(importer.importFromExcel(file)).thenReturn(expected);

        assertSame(expected, controller.importFromCsv(file).getBody());

        verify(importer).importFromExcel(file);
        verify(importer, never()).importFromCsv(any());
    }

    @Test
    void csvRouteKeepsUsingCsvImporterForCsvFile() throws Exception {
        TipoTramiteService service = mock(TipoTramiteService.class);
        TipoTramiteImportExportServiceImpl importer = mock(TipoTramiteImportExportServiceImpl.class);
        TipoTramiteRest controller = new TipoTramiteRest(service, importer);
        MockMultipartFile file = new MockMultipartFile(
                "file", "tipos-tramite.csv", "text/csv", new byte[] {'c', 'o', 'd', 'i', 'g', 'o'});
        ImportResult expected = new ImportResult(1, 1, 0, List.of());
        when(importer.importFromCsv(file)).thenReturn(expected);

        assertSame(expected, controller.importFromCsv(file).getBody());

        verify(importer).importFromCsv(file);
        verify(importer, never()).importFromExcel(any());
    }

    @Test
    void excelRouteUsesCsvImporterWhenCsvFileIsUploaded() throws Exception {
        TipoTramiteService service = mock(TipoTramiteService.class);
        TipoTramiteImportExportServiceImpl importer = mock(TipoTramiteImportExportServiceImpl.class);
        TipoTramiteRest controller = new TipoTramiteRest(service, importer);
        MockMultipartFile file = new MockMultipartFile(
                "file", "plantilla-tipos-tramite.csv", "text/csv", new byte[] {'c', 'o', 'd', 'i', 'g', 'o'});
        ImportResult expected = new ImportResult(1, 1, 0, List.of());
        when(importer.importFromCsv(file)).thenReturn(expected);

        assertSame(expected, controller.importFromExcel(file).getBody());

        verify(importer).importFromCsv(file);
        verify(importer, never()).importFromExcel(any());
    }
}
