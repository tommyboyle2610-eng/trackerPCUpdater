// Builds the Windows app and its installer into dist/. Usage: node build.js
// The version comes from PAGE_APP_VERSION in index.html.
const fs = require('fs'), z = require('zlib'), assert = require('assert');
const { execFileSync } = require('child_process');
process.chdir(__dirname);

const html = fs.readFileSync('index.html');
const version = html.toString().match(/PAGE_APP_VERSION = "([^"]+)"/)?.[1] || '';
// Written over "1.0.1" inside the program, so it has to stay five characters long
const [, major, minor, patch] = version.match(/^(\d)\.(\d)\.(\d)$/) || [];
assert(patch, 'PAGE_APP_VERSION must be one digit in each place, such as 1.0.6');

// Where the compressed page and its length sit inside the original 1.0.1 program
const PAGE = 3673884, SLOT = 214476, LEN = 3939872;
const exe = fs.readFileSync('base/second-life-uk-tracker-1.0.1.exe');
assert.equal(Number(exe.readBigUInt64LE(LEN)), SLOT, 'base/ does not hold the original 1.0.1 program');
const c = z.constants;
const br = z.brotliCompressSync(html, { params: { [c.BROTLI_PARAM_QUALITY]: 11, [c.BROTLI_PARAM_LGWIN]: 24, [c.BROTLI_PARAM_SIZE_HINT]: html.length } });
assert(br.length <= SLOT, `index.html is too big: ${br.length} of ${SLOT} bytes once compressed`);
br.copy(exe, PAGE);
exe.fill(0, PAGE + br.length, PAGE + SLOT);
exe.writeBigUInt64LE(BigInt(br.length), LEN);

// Version shown in the program's Windows properties
const was = Buffer.from('1.0.1', 'utf16le'), now = Buffer.from(version, 'utf16le');
for (let i = exe.indexOf(was, 4600000); i >= 0; i = exe.indexOf(was, i + 1)) now.copy(exe, i);
const sig = exe.indexOf(Buffer.from([0xbd, 4, 0xef, 0xfe]), 4600000);
for (const o of [8, 16]) {
  exe.writeUInt32LE((major << 16 | minor) >>> 0, sig + o);
  exe.writeUInt32LE((patch << 16) >>> 0, sig + o + 4);
}

assert(z.brotliDecompressSync(exe.subarray(PAGE, PAGE + br.length)).equals(html), 'The page did not survive packing');
fs.mkdirSync('dist', { recursive: true });
fs.writeFileSync('dist/second-life-uk-tracker.exe', exe);
execFileSync(process.env.MAKENSIS || 'C:/Program Files (x86)/NSIS/makensis.exe', ['-V2', `-DVERSION=${version}`, 'installer.nsi'], { stdio: 'inherit' });
console.log(`Built dist/Second.Life.UK.Tracker.Setup.v${version}.exe (page uses ${br.length} of ${SLOT} bytes)`);
