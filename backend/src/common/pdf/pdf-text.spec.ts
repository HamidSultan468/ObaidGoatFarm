import { describe, expect, it } from 'vitest';
import { segmentText, visualOrder } from './pdf-text.js';

describe('segmentText / visualOrder', () => {
  it('keeps pure Latin text as one left-to-right run', () => {
    const runs = segmentText('Total income', 'ltr');
    expect(runs).toHaveLength(1);
    expect(runs[0]).toMatchObject({ arabic: false, dir: 'ltr' });
  });

  it('draws Urdu words with the Urdu font and keeps their spaces inside the run', () => {
    const runs = segmentText('کل آمدنی', 'rtl');
    expect(runs).toHaveLength(1);
    expect(runs[0]).toMatchObject({ arabic: true, dir: 'rtl', text: 'کل آمدنی' });
  });

  it('splits "Rs. 1,200.00" from Urdu text and puts the amount on the left in an RTL line', () => {
    const runs = segmentText('کل: Rs. 1,200.00', 'rtl');
    expect(runs.filter((r) => r.arabic).map((r) => r.text)).toEqual(['کل']);
    const visual = visualOrder(runs, 'rtl');
    expect(visual[0].text).toContain('Rs. 1,200.00'); // the logical end of the line is at the left
    expect(visual[visual.length - 1].arabic).toBe(true); // the logical start (Urdu) is at the right
  });

  it('lets an Urdu name inside an English line keep the left-to-right flow around it', () => {
    const runs = segmentText('Bill to بکری ghar', 'ltr');
    const visual = visualOrder(runs, 'ltr');
    expect(visual.map((r) => r.text).join('')).toContain('Bill to');
    expect(visual.some((r) => r.arabic)).toBe(true);
  });
});
