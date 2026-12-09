import PDFDocument from 'pdfkit';
import { formatDay, tr, trEnum, type ExportLang } from '../../common/i18n/export-i18n.js';
import { drawText, registerUrduFonts, type Dir } from '../../common/pdf/pdf-text.js';

const MARGIN = 50;

export interface InvoicePdfData {
  workspaceName: string;
  invoiceNumber: string;
  status: string;
  issueDate: Date;
  dueDate: Date | null;
  contactName: string | null;
  contactAddress: string | null;
  notes: string | null;
  items: { description: string; quantity: string; unitPrice: string; lineTotal: string }[];
  total: string;
  /** language of the labels and layout direction (default English) */
  lang?: ExportLang;
}

const money = (value: string) => {
  const negative = value.startsWith('-');
  const [whole, frac = '00'] = value.replace('-', '').split('.');
  return `${negative ? '-' : ''}Rs. ${whole.replace(/\B(?=(\d{3})+(?!\d))/g, ',')}.${frac.padEnd(2, '0').slice(0, 2)}`;
};

const quantity = (value: string) => (value.includes('.') ? value.replace(/\.?0+$/, '') : value);

/**
 * A simple, clean A4 invoice — farm/workspace name, bill-to, an itemized table and the total.
 * Urdu invoices read right to left (labels, table columns, alignment) and use the bundled
 * Noto Naskh Arabic font; user text (names, item descriptions) in either script is drawn
 * correctly in both languages. "Rs." and digits stay Latin, as everywhere in the app.
 */
export function renderInvoicePdf(data: InvoicePdfData): Promise<Buffer> {
  const lang: ExportLang = data.lang ?? 'en';
  const base: Dir = lang === 'ur' ? 'rtl' : 'ltr';
  const pdf = new PDFDocument({ size: 'A4', margin: MARGIN, bufferPages: true, info: { Title: `${tr(lang, 'Invoice')} ${data.invoiceNumber}`, Producer: 'Tangent Smart Manager' } });
  registerUrduFonts(pdf);
  const chunks: Buffer[] = [];
  pdf.on('data', (chunk: Buffer) => chunks.push(chunk));
  const done = new Promise<Buffer>((resolve, reject) => {
    pdf.on('end', () => resolve(Buffer.concat(chunks)));
    pdf.on('error', reject);
  });

  const width = pdf.page.width - MARGIN * 2;
  const lead = base === 'rtl' ? 'right' : 'left';
  const trail = base === 'rtl' ? 'left' : 'right';
  const say = (text: string, y: number, size: number, o: { bold?: boolean; italic?: boolean; color?: string; align?: 'left' | 'right' } = {}) => {
    pdf.fillColor(o.color ?? '#000000');
    drawText(pdf, text, y, { size, bold: o.bold, italic: o.italic, base, x: MARGIN, width, align: o.align ?? lead });
    pdf.fillColor('#000000');
  };

  let y = MARGIN;
  say(data.workspaceName, y, 20, { bold: true });
  y += 30;
  say(tr(lang, 'Invoice'), y, 10, { color: '#555555' });
  y += 26;
  say(`${tr(lang, 'Invoice')} ${data.invoiceNumber}`, y, 14, { bold: true });
  y += 22;
  say(`${tr(lang, 'Status')}: ${trEnum(lang, data.status)}`, y, 10);
  y += 15;
  say(`${tr(lang, 'Issue date')}: ${formatDay(data.issueDate, lang)}`, y, 10);
  y += 15;
  if (data.dueDate) {
    say(`${tr(lang, 'Due date')}: ${formatDay(data.dueDate, lang)}`, y, 10);
    y += 15;
  }
  y += 14;

  if (data.contactName) {
    say(tr(lang, 'Bill to'), y, 10, { bold: true });
    y += 15;
    say(data.contactName, y, 10);
    y += 15;
    if (data.contactAddress) {
      say(data.contactAddress, y, 10);
      y += 15;
    }
    y += 12;
  }

  const fractions = [0.46, 0.16, 0.18, 0.2];
  const colWidths = fractions.map((f) => width * f);
  // Urdu mirrors the table: Description is the right-most column
  const order = [0, 1, 2, 3];
  if (base === 'rtl') order.reverse();
  const place = (cells: string[], rowY: number, size: number, bold: boolean) => {
    let x = MARGIN;
    for (const i of order) {
      const textAlign = i === 0 ? lead : trail;
      drawText(pdf, cells[i], rowY, { size, bold, base, x: x + 4, width: colWidths[i] - 8, align: textAlign, fit: true });
      x += colWidths[i];
    }
  };

  pdf.rect(MARGIN, y, width, 22).fill('#EEF2F8').fillColor('#000000');
  place([tr(lang, 'Description'), tr(lang, 'Qty'), tr(lang, 'Unit Price'), tr(lang, 'Line Total')], y + 5, 9, true);
  y += 26;

  for (const item of data.items) {
    if (y > pdf.page.height - MARGIN - 60) {
      pdf.addPage();
      y = MARGIN;
    }
    place([item.description, quantity(item.quantity), money(item.unitPrice), money(item.lineTotal)], y + 4, 9, false);
    pdf.moveTo(MARGIN, y + 20).lineTo(MARGIN + width, y + 20).strokeColor('#E3E8F0').stroke();
    y += 24;
  }

  y += 10;
  say(`${tr(lang, 'Total')}: ${money(data.total)}`, y, 12, { bold: true, align: trail });
  y += 28;

  if (data.notes) {
    say(data.notes, y, 9, { italic: true, color: '#555555' });
  }

  pdf.end();
  return done;
}
