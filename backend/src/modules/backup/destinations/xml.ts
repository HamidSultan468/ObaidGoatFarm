/** Minimal, namespace-tolerant XML reading for S3 and WebDAV listings (no dependency). */

const ENTITIES: Record<string, string> = { '&amp;': '&', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&apos;': "'" };

export function decodeXml(text: string): string {
  return text
    .replace(/&(amp|lt|gt|quot|apos);/g, (m) => ENTITIES[m] ?? m)
    .replace(/&#(\d+);/g, (_, n: string) => String.fromCodePoint(Number(n)))
    .replace(/&#x([0-9a-fA-F]+);/g, (_, n: string) => String.fromCodePoint(parseInt(n, 16)));
}

/** Every `<tag>…</tag>` block (any namespace prefix), without the tags. */
export function blocks(xml: string, tag: string): string[] {
  const pattern = new RegExp(`<(?:[\\w-]+:)?${tag}(?:\\s[^>]*)?>([\\s\\S]*?)</(?:[\\w-]+:)?${tag}>`, 'g');
  return [...xml.matchAll(pattern)].map((m) => m[1] ?? '');
}

/** Text of the first `<tag>` inside [xml], decoded; null when absent. */
export function text(xml: string, tag: string): string | null {
  const found = blocks(xml, tag)[0];
  return found === undefined ? null : decodeXml(found.trim());
}

/** True when `<tag/>` or `<tag>` exists. */
export function has(xml: string, tag: string): boolean {
  return new RegExp(`<(?:[\\w-]+:)?${tag}(?:\\s[^>]*)?/?>`).test(xml);
}
