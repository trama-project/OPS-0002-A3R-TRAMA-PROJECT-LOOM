import { test } from "node:test";
import assert from "node:assert/strict";
import { saludar } from "../src/hola.ts";

test("saluda por nombre", () => {
  assert.equal(saludar("Ana"), "Hola, Ana");
});
