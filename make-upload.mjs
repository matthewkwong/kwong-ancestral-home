// Makes the copy of the splat that goes online: every splat and every level of view-dependent colour is kept, but the colour levels are
// rounded to the steps .spz files normally use. The merge stored them much finer than you can see, and that was about half of the file.
// Reads kwong-home-merged.spz (with your erasing applied) and writes upload/kwong-home-merged.spz.
import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const src = process.argv[2] || path.join(HERE, "kwong-home-merged.spz");
const out = process.argv[3] || path.join(HERE, "upload", "kwong-home-merged.spz");

console.log("Reading the splat...");
const b = zlib.gunzipSync(fs.readFileSync(src));
const version = b.readUInt32LE(4), n = b.readUInt32LE(8), deg = b[12];
if (b.readUInt32LE(0) !== 0x5053474e || (version !== 2 && version !== 3) || deg > 3) throw new Error("Not a splat file this tool knows");
const per = [0, 3, 8, 15][deg] * 3, base = 16 + n * (9 + 1 + 3 + 3 + (version === 3 ? 4 : 3));
if (b.length < base + n * per) throw new Error("The splat file looks cut off");
const round = (step) => Uint8Array.from({ length: 256 }, (_, v) => Math.min(255, Math.max(0, Math.round((v - 128) / step) * step + 128)));
const fine = round(8), coarse = round(16);
for (let i = 0, r = base; i < n; i++) for (let k = 0; k < per; k++, r++) b[r] = (k < 9 ? fine : coarse)[b[r]];

console.log("Compressing " + n.toLocaleString("en-US") + " splats...");
const z = zlib.gzipSync(b, { level: 6 });
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out + ".tmp", z);
fs.renameSync(out + ".tmp", out);
const mb = (x) => (x / 1e6).toFixed(0) + " MB";
console.log("Done: " + mb(fs.statSync(src).size) + " -> " + mb(z.length) + ". Upload the file in the upload folder.");
if (z.length > 300e6) console.log("Careful: this is still over the 300 MB limit for uploads in the Cloudflare dashboard.");
