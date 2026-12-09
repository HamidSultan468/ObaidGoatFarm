import PDFDocument from 'pdfkit';
import { tr, type ExportLang } from '../../../common/i18n/export-i18n.js';
import { drawText, registerUrduFonts, type Dir } from '../../../common/pdf/pdf-text.js';
import { formatCell, type ReportDocument } from '../report-table.js';

const MARGIN = 40;
const ROW_HEIGHT = 16;

/**
 * A4 PDF with each section as a simple table (landscape when a section has
 * many columns). English documents use Helvetica; Urdu documents mirror the
 * layout (columns and text run right to left) and draw Arabic-script text with
 * the bundled Noto Naskh Arabic font — see common/pdf/pdf-text.ts. Urdu names
 * inside an English document are drawn correctly too.
 */
export function toPdf(doc: ReportDocument): Promise<Buffer> {
  const lang: ExportLang = doc.lang ?? 'en';
  const base: Dir = lang === 'ur' ? 'rtl' : 'ltr';
  const wide = doc.sections.some((s) => s.columns.length > 5);
  const pdf = new PDFDocument({ size: 'A4', layout: wide ? 'landscape' : 'portrait', margin: MARGIN, bufferPages: true, info: { Title: doc.title, Producer: 'Tangent Smart Manager' } });
  registerUrduFonts(pdf);
  const chunks: Buffer[] = [];
  pdf.on('data', (chunk: Buffer) => chunks.push(chunk));
  const done = new Promise<Buffer>((resolve, reject) => {
    pdf.on('end', () => resolve(Buffer.concat(chunks)));
    pdf.on('error', reject);
  });

  const width = pdf.page.width - MARGIN * 2;
  const lead = base === 'rtl' ? 'right' : 'left';
  const line = (text: string, y: number, size: number, extra: { bold?: boolean; italic?: boolean; color?: string; fit?: boolean } = {}) => {
    pdf.fillColor(extra.color ?? '#000000');
    drawText(pdf, text, y, { size, bold: extra.bold, italic: extra.italic, base, x: MARGIN, width, align: lead, fit: extra.fit });
    pdf.fillColor('#000000');
  };

  line(doc.title, pdf.y, 16, { bold: true });
  pdf.y += 24;
  line(doc.workspaceName, pdf.y, 10, { color: '#555555' });
  pdf.y += 14;
  line(doc.period, pdf.y, 10, { color: '#555555' });
  pdf.y += 14;
  const stamp = doc.generatedAt.toISOString().replace('T', ' ').slice(0, 16);
  line(`${tr(lang, 'Generated')} ${stamp} ${tr(lang, 'UTC')}`, pdf.y, 10, { color: '#555555' });
  pdf.y += 14;

  for (const section of doc.sections) {
    pdf.y += 14;
    if (pdf.y > pdf.page.height - MARGIN - ROW_HEIGHT * 4) pdf.addPage();
    line(section.title, pdf.y, 12, { bold: true });
    pdf.y += 22;

    const textCols = section.columns.filter((c) => c.type === 'text').length;
    const numericWidth = Math.min(90, width / Math.max(section.columns.length, 1));
    const textWidth = textCols > 0 ? (width - numericWidth * (section.columns.length - textCols)) / textCols : 0;
    const colWidths = section.columns.map((c) => (c.type === 'text' ? textWidth : numericWidth));
    // Urdu tables read right to left: the first column sits on the right
    const order = section.columns.map((_, i) => i);
    if (base === 'rtl') order.reverse();

    const headerCells = section.columns.map((c) => c.label);
    const drawRow = (cells: string[], bold: boolean, header = false): void => {
      if (pdf.y > pdf.page.height - MARGIN - ROW_HEIGHT) {
        pdf.addPage();
        // A table that continues on a new page repeats its column headers.
        if (!header) drawRow(headerCells, true, true);
      }
      const y = pdf.y;
      if (header) pdf.rect(MARGIN, y - 2, width, ROW_HEIGHT + 4).fill('#EEF2F8').fillColor('#000000');
      let x = MARGIN;
      for (const i of order) {
        const column = section.columns[i];
        const numeric = column.type !== 'text' && column.type !== 'date' && column.type !== 'datetime';
        const align = base === 'rtl' ? (numeric ? 'left' : 'right') : numeric ? 'right' : 'left';
        drawText(pdf, cells[i] ?? '', y + 1, { size: 8.5, bold, base, x: x + 2, width: colWidths[i] - 4, align, fit: true });
        x += colWidths[i];
      }
      pdf.x = MARGIN;
      pdf.y = y + ROW_HEIGHT + (header ? 4 : 0);
    };

    drawRow(headerCells, true, true);
    if (section.rows.length === 0) {
      line(tr(lang, 'No data for this period.'), pdf.y + 2, 9, { italic: true });
      pdf.y += 18;
    }
    for (const row of section.rows) drawRow(section.columns.map((c) => cellText(row[c.key] ?? null, c.type)), false);
    if (section.totals) drawRow(section.columns.map((c) => cellText(section.totals![c.key] ?? null, c.type)), true);
  }

  const range = pdf.bufferedPageRange();
  for (let i = range.start; i < range.start + range.count; i++) {
    pdf.switchToPage(i);
    // The footer sits inside the bottom margin; without lifting the margin
    // pdfkit treats it as overflow and appends a blank page.
    const bottom = pdf.page.margins.bottom;
    pdf.page.margins.bottom = 0;
    const footer = lang === 'ur' ? `${tr(lang, 'Page')} ${i + 1} ${tr(lang, 'of')} ${range.count}` : `Page ${i + 1} of ${range.count}`;
    pdf.fillColor('#888888');
    drawText(pdf, footer, pdf.page.height - MARGIN + 10, { size: 8, base, x: MARGIN, width, align: base === 'rtl' ? 'left' : 'right' });
    pdf.page.margins.bottom = bottom;
  }
  pdf.end();
  return done;
}

function cellText(value: string | number | null, type: string): string {
  const text = formatMoneyForPdf(formatCell(value, type as never), type);
  return type === 'money' && text !== '' ? `Rs. ${text}` : text;
}

/** Thousands separators for money in the PDF (the string is already exactly rounded). */
function formatMoneyForPdf(text: string, type: string): string {
  if (type !== 'money' || !/^-?\d+\.\d{2}$/.test(text)) return text;
  const negative = text.startsWith('-');
  const [whole, frac] = text.replace('-', '').split('.');
  return `${negative ? '-' : ''}${whole.replace(/\B(?=(\d{3})+(?!\d))/g, ',')}.${frac}`;
}
