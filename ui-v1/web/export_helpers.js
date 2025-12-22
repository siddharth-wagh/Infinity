(function () {
  function parseJsonSafe(json) {
    try {
      return JSON.parse(json);
    } catch (err) {
      console.error('export_helpers: Failed to parse JSON payload', err);
      return [];
    }
  }

  function formatDate(date) {
    const pad = (value) => value.toString().padStart(2, '0');
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
  }

  function normaliseRows(rows) {
    return rows.map((row) => row.map((cell) => (cell === null || cell === undefined ? '' : String(cell))));
  }

  window.exportToPdf = function (sectionName, headersJson, rowsJson) {
    try {
      const headers = parseJsonSafe(headersJson);
      const rawRows = parseJsonSafe(rowsJson);
      const rows = normaliseRows(rawRows);

      if (!window.jspdf || !window.jspdf.jsPDF) {
        throw new Error('jsPDF library not loaded.');
      }

      const doc = new window.jspdf.jsPDF({ orientation: 'landscape' });
      const title = `${sectionName} Export`;
      const timestamp = new Date().toLocaleString();

      doc.setFontSize(18);
      doc.text(title, 14, 20);
      doc.setFontSize(11);
      doc.setTextColor(100);
      doc.text(`Generated on: ${timestamp}`, 14, 28);

      if (doc.autoTable) {
        doc.autoTable({
          styles: { fontSize: 10, cellPadding: 3 },
          headStyles: { fillColor: [30, 58, 138], textColor: 255 },
          startY: 36,
          head: [headers],
          body: rows,
        });
      } else {
        console.warn('jsPDF AutoTable plugin missing. Table will not be rendered.');
      }

      const filename = `${sectionName}_${formatDate(new Date())}.pdf`;
      doc.save(filename);
    } catch (error) {
      console.error('export_helpers: exportToPdf error', error);
      alert(`Unable to export PDF: ${error}`);
    }
  };

  window.printDataSet = function (sectionName, headersJson, rowsJson) {
    try {
      const headers = parseJsonSafe(headersJson);
      const rows = normaliseRows(parseJsonSafe(rowsJson));

      const printWindow = window.open('', '_blank');
      if (!printWindow) {
        throw new Error('Pop-up blocked. Please allow pop-ups for this site.');
      }

      const timestamp = new Date().toLocaleString();
      const tableRows = rows
        .map((row) => `<tr>${row.map((cell) => `<td style="padding:8px;border:1px solid #d1d5db;font-size:12px;">${cell}</td>`).join('')}</tr>`)
        .join('');

      printWindow.document.write(`
        <html>
          <head>
            <title>${sectionName} Export</title>
            <style>
              body { font-family: Arial, sans-serif; margin: 24px; }
              h2 { color: #1E3A8A; }
              table { border-collapse: collapse; width: 100%; margin-top: 16px; }
              th { background-color: #1E3A8A; color: white; padding: 8px; border: 1px solid #d1d5db; }
              td { padding: 8px; border: 1px solid #d1d5db; font-size: 12px; }
            </style>
          </head>
          <body>
            <h2>${sectionName} Export</h2>
            <div>Generated on: ${timestamp}</div>
            <table>
              <thead><tr>${headers.map((h) => `<th>${h}</th>`).join('')}</tr></thead>
              <tbody>${tableRows}</tbody>
            </table>
          </body>
        </html>
      `);
      printWindow.document.close();
      printWindow.focus();
      setTimeout(() => {
        printWindow.print();
        printWindow.close();
      }, 300);
    } catch (error) {
      console.error('export_helpers: printDataSet error', error);
      alert(`Unable to print: ${error}`);
    }
  };

  window.exportToExcel = function (sectionName, headersJson, rowsJson) {
    try {
      if (!window.XLSX || !window.XLSX.utils) {
        throw new Error('SheetJS (XLSX) library not loaded.');
      }

      const headers = parseJsonSafe(headersJson);
      const rows = normaliseRows(parseJsonSafe(rowsJson));
      const worksheetData = [headers, ...rows];

      const worksheet = window.XLSX.utils.aoa_to_sheet(worksheetData);
      const workbook = window.XLSX.utils.book_new();
      const sheetName = sectionName.substring(0, 31) || 'Export';
      window.XLSX.utils.book_append_sheet(workbook, worksheet, sheetName);

      const filename = `${sectionName}_${formatDate(new Date())}.xlsx`;
      window.XLSX.writeFile(workbook, filename);
    } catch (error) {
      console.error('export_helpers: exportToExcel error', error);
      alert(`Unable to export Excel: ${error}`);
    }
  };
})();






















