/** Normalize common Indonesian and Malaysian WhatsApp formats to E.164. */
export function normalizeWhatsAppNumber(input: string | null | undefined): string | null {
  if (!input) return null;

  const compact = input.trim().replace(/[\s().-]/g, "");
  if (!/^\+?\d+$/.test(compact)) return null;

  let digits = compact.startsWith("+") ? compact.slice(1) : compact;
  if (digits.startsWith("00")) digits = digits.slice(2);
  else if (!compact.startsWith("+")) {
    if (digits.startsWith("08")) digits = `62${digits.slice(1)}`;
    else if (digits.startsWith("01")) digits = `60${digits.slice(1)}`;
    else if (digits.startsWith("8")) digits = `62${digits}`;
    else if (digits.startsWith("1")) digits = `60${digits}`;
  }

  if (!/^[1-9]\d{7,14}$/.test(digits)) return null;
  return `+${digits}`;
}