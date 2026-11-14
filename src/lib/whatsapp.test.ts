import { describe, it } from "node:test";
import assert from "node:assert/strict";
import { normalizeWhatsAppNumber } from "./whatsapp";

describe("normalizeWhatsAppNumber", () => {
  it("accepts Indonesian local and international numbers", () => {
    assert.equal(normalizeWhatsAppNumber("0812 3456 7890"), "+6281234567890");
    assert.equal(normalizeWhatsAppNumber("+62 (812) 3456-7890"), "+6281234567890");
  });

  it("accepts Malaysian local and international numbers", () => {
    assert.equal(normalizeWhatsAppNumber("012-345 6789"), "+60123456789");
    assert.equal(normalizeWhatsAppNumber("+60 12-345 6789"), "+60123456789");
  });

  it("accepts international dialing prefix and rejects invalid numbers", () => {
    assert.equal(normalizeWhatsAppNumber("0060 12 345 6789"), "+60123456789");
    assert.equal(normalizeWhatsAppNumber("08abc"), null);
    assert.equal(normalizeWhatsAppNumber("123"), null);
  });
});