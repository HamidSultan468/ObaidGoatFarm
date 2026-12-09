import { existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import type PDFDocument from 'pdfkit';

/**
 * Text drawing for PDFs that may contain Urdu. The built-in PDF fonts only
 * cover Latin-1, so Arabic-script text is drawn with the bundled Noto Naskh
 * Arabic (SIL OFL, `assets/fonts`), shaped by pdfkit's font engine. Latin
 * text and digits keep using Helvetica. pdfkit does not reorder mixed
 * left-to-right / right-to-left text, so [segmentText] splits a string into
 * script runs and [drawText] places them in visual order itself.
 */

const ARABIC = /[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]/;
const LTR = /[A-Za-z0-9À-ɏ]/;

export type Dir = 'ltr' | 'rtl';
export interface Run {
  text: string;
  /** true -> drawn with the Urdu font (Arabic script) */
  arabic: boolean;
  dir: Dir;
}

/** Typographic characters Helvetica/Noto cannot both draw are folded to ASCII first. */
export function normalizePunctuation(raw: string): string {
  return raw.replace(/[–—]/g, '-').replace(/[‘’]/g, "'").replace(/[“”]/g, '"').replace(/…/g, '...').replace(/•/g, '*').replace(/‎|‏/g, '');
}

/** Splits [text] into runs by script and resolves neutrals (spaces, punctuation) like UAX #9 does for a [base] paragraph. */
export function segmentText(text: string, base: Dir): Run[] {
  type Cls = 'A' | 'L' | 'N';
  const cls = (ch: string): Cls => (ARABIC.test(ch) ? 'A' : LTR.test(ch) ? 'L' : 'N');
  const chars = [...text];
  const classes = chars.map(cls);
  // resolve neutrals: between two strong characters of the same direction they join it, otherwise the paragraph direction
  const strongDir = (c: Cls): Dir | null => (c === 'A' ? 'rtl' : c === 'L' ? 'ltr' : null);
  const dirs: Dir[] = classes.map((c, i) => {
    const own = strongDir(c);
    if (own) return own;
    let before: Dir | null = null;
    for (let j = i - 1; j >= 0 && !before; j--) before = strongDir(classes[j]);
    let after: Dir | null = null;
    for (let j = i + 1; j < chars.length && !after; j++) after = strongDir(classes[j]);
    return before && before === after ? before : base;
  });
  const runs: Run[] = [];
  chars.forEach((original, i) => {
    // brackets inside right-to-left text are mirrored, as in UAX #9
    const ch = dirs[i] === 'rtl' && MIRROR[original] ? MIRROR[original] : original;
    const arabic = classes[i] === 'A' || (classes[i] === 'N' && dirs[i] === 'rtl' && isArabicNeighbour(classes, i, original));
    const last = runs[runs.length - 1];
    if (last && last.dir === dirs[i] && last.arabic === arabic) last.text += ch;
    else runs.push({ text: ch, arabic, dir: dirs[i] });
  });
  return runs;
}

/**
 * Only a space between two Arabic words stays in the Urdu font run; every other
 * neutral (digits' separators, brackets, colons) is drawn with Helvetica because
 * Noto Naskh Arabic has no ASCII punctuation glyphs.
 */
function isArabicNeighbour(classes: Array<'A' | 'L' | 'N'>, i: number, ch: string): boolean {
  return /\s/.test(ch) && classes[i - 1] === 'A' && classes[i + 1] === 'A';
}

const MIRROR: Record<string, string> = { '(': ')', ')': '(', '[': ']', ']': '[', '<': '>', '>': '<' };

/** Visual (left-to-right on the page) order of [runs] for a [base] paragraph. */
export function visualOrder(runs: Run[], base: Dir): Run[] {
  if (base === 'ltr') {
    // inside an LTR paragraph only consecutive RTL runs flip among themselves
    const out: Run[] = [];
    let i = 0;
    while (i < runs.length) {
      if (runs[i].dir === 'rtl') {
        let j = i;
        while (j < runs.length && runs[j].dir === 'rtl') j++;
        out.push(...runs.slice(i, j).reverse());
        i = j;
      } else {
        out.push(runs[i++]);
      }
    }
    return out;
  }
  // RTL paragraph: runs run right to left, but each LTR run (digits, Latin) keeps its own order
  return [...runs].reverse();
}

function findFontsDir(): string {
  let dir = dirname(fileURLToPath(import.meta.url));
  for (let i = 0; i < 8; i++) {
    const candidate = join(dir, 'assets', 'fonts');
    if (existsSync(join(candidate, 'NotoNaskhArabic-Regular.ttf'))) return candidate;
    dir = dirname(dir);
  }
  throw new Error('assets/fonts/NotoNaskhArabic-Regular.ttf not found');
}

let fontsDir: string | undefined;

/** Registers the Urdu font faces on [pdf] ("Urdu", "Urdu-Bold"). */
export function registerUrduFonts(pdf: InstanceType<typeof PDFDocument>): void {
  fontsDir ??= findFontsDir();
  pdf.registerFont('Urdu', join(fontsDir, 'NotoNaskhArabic-Regular.ttf'));
  pdf.registerFont('Urdu-Bold', join(fontsDir, 'NotoNaskhArabic-Bold.ttf'));
}

export interface DrawOptions {
  size: number;
  bold?: boolean;
  italic?: boolean;
  /** paragraph direction: rtl for Urdu documents */
  base: Dir;
  /** the box the text sits in */
  x: number;
  width: number;
  align: 'left' | 'right';
  /** keep the text on one line, shortening it with "..." when it does not fit */
  fit?: boolean;
}

const RTL_FEATURES = ['rtla'] as unknown as PDFKit.Mixins.OpenTypeFeatures[];

function latinFont(opts: { bold?: boolean; italic?: boolean }): string {
  if (opts.bold) return 'Helvetica-Bold';
  return opts.italic ? 'Helvetica-Oblique' : 'Helvetica';
}

function measure(pdf: InstanceType<typeof PDFDocument>, run: Run, opts: DrawOptions): number {
  if (run.arabic) {
    pdf.font(opts.bold ? 'Urdu-Bold' : 'Urdu').fontSize(opts.size);
    return pdf.widthOfString(run.text, { features: RTL_FEATURES });
  }
  pdf.font(latinFont(opts)).fontSize(opts.size);
  return pdf.widthOfString(run.text);
}

/** Draws one line of (possibly mixed-script) text at vertical position [y]; returns the width used. */
export function drawText(pdf: InstanceType<typeof PDFDocument>, raw: string, y: number, opts: DrawOptions): number {
  let text = normalizePunctuation(raw);
  let runs = visualOrder(segmentText(text, opts.base), opts.base);
  let total = runs.reduce((sum, r) => sum + measure(pdf, r, opts), 0);
  if (opts.fit && total > opts.width) {
    // shorten the logical string until it fits
    const chars = [...text];
    while (chars.length > 1 && total > opts.width) {
      chars.pop();
      text = `${chars.join('').trimEnd()}...`;
      runs = visualOrder(segmentText(text, opts.base), opts.base);
      total = runs.reduce((sum, r) => sum + measure(pdf, r, opts), 0);
    }
  }
  let x = opts.align === 'right' ? opts.x + opts.width - total : opts.x;
  for (const run of runs) {
    const w = measure(pdf, run, opts);
    if (run.arabic) {
      pdf.font(opts.bold ? 'Urdu-Bold' : 'Urdu').fontSize(opts.size);
      pdf.text(run.text, x, y, { lineBreak: false, features: RTL_FEATURES });
    } else {
      pdf.font(latinFont(opts)).fontSize(opts.size);
      pdf.text(run.text, x, y, { lineBreak: false });
    }
    x += w;
  }
  return total;
}
