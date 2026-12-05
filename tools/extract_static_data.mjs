#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const projectRoot = path.resolve(__dirname, '..');
const sourcePath = path.resolve(projectRoot, '..', 'reference_web', 'app.js');
const outDir = path.resolve(projectRoot, 'assets', 'data');

if (!fs.existsSync(sourcePath)) {
  console.error(`Source file not found: ${sourcePath}`);
  process.exit(1);
}

const source = fs.readFileSync(sourcePath, 'utf8');

function extractConstDeclaration(code, constName) {
  const marker = `const ${constName} = `;
  const start = code.indexOf(marker);
  if (start === -1) {
    throw new Error(`Could not find declaration for ${constName}`);
  }
  const valueStart = start + marker.length;
  const openChar = code[valueStart];
  const closeChar = openChar === '[' ? ']' : openChar === '{' ? '}' : null;
  if (!closeChar) {
    throw new Error(`Unsupported literal start '${openChar}' for ${constName}`);
  }

  let depth = 0;
  let inString = false;
  let stringQuote = '';
  let escaped = false;

  for (let i = valueStart; i < code.length; i++) {
    const ch = code[i];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (ch === '\\') {
        escaped = true;
      } else if (ch === stringQuote) {
        inString = false;
      }
      continue;
    }

    if (ch === '"' || ch === "'" || ch === '`') {
      inString = true;
      stringQuote = ch;
      continue;
    }

    if (ch === openChar) {
      depth++;
    } else if (ch === closeChar) {
      depth--;
      if (depth === 0) {
        const literal = code.slice(valueStart, i + 1);
        return vm.runInNewContext(`(${literal})`);
      }
    }
  }
  throw new Error(`Unterminated declaration for ${constName}`);
}

const dailyVerses = extractConstDeclaration(source, 'DAILY_VERSES');
const adhkar = extractConstDeclaration(source, 'adhkar');
const duaCatLabels = extractConstDeclaration(source, 'DUA_CAT_LABELS');
const duaItems = extractConstDeclaration(source, 'duaItems');
const seerahEraLabels = extractConstDeclaration(source, 'SEERAH_ERA_LABELS');
const seerahEvents = extractConstDeclaration(source, 'SEERAH_EVENTS');
const podcasts = extractConstDeclaration(source, 'PODCASTS');

fs.mkdirSync(outDir, { recursive: true });

function writeJson(filename, data) {
  const target = path.join(outDir, filename);
  fs.writeFileSync(target, `${JSON.stringify(data, null, 2)}\n`, 'utf8');
  return target;
}

writeJson('daily_verses.json', dailyVerses);
writeJson('adhkar.json', adhkar);
writeJson('duas.json', {
  categories: duaCatLabels,
  items: duaItems,
});
writeJson('seerah.json', {
  eras: seerahEraLabels,
  events: seerahEvents,
});
writeJson('podcasts.json', podcasts);

const adhkarTotal = Object.values(adhkar).reduce((sum, list) => sum + list.length, 0);
console.log('Extracted static datasets successfully:');
console.log(`- daily_verses.json: ${dailyVerses.length} items`);
console.log(
  `- adhkar.json: ${Object.keys(adhkar).length} categories, ${adhkarTotal} items`
);
console.log(
  `- duas.json: ${Object.keys(duaCatLabels).length} categories, ${duaItems.length} items`
);
console.log(
  `- seerah.json: ${Object.keys(seerahEraLabels).length} eras, ${seerahEvents.length} events`
);
console.log(`- podcasts.json: ${podcasts.length} items`);
