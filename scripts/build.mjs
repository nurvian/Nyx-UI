import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, "..");
const SRC_DIR = path.join(ROOT, "src");
const DIST_DIR = path.join(ROOT, "dist");

const VERSION = "1.0.0";

function collectLuauFiles(dir, baseDir = dir) {
	const entries = fs.readdirSync(dir, { withFileTypes: true });
	const files = [];
	for (const entry of entries) {
		const fullPath = path.join(dir, entry.name);
		if (entry.isDirectory()) {
			files.push(...collectLuauFiles(fullPath, baseDir));
		} else if (entry.isFile() && /\.(luau|lua)$/i.test(entry.name)) {
			const rel = path.relative(baseDir, fullPath).replace(/\\/g, "/");
			const key = rel.replace(/\.(luau|lua)$/i, "");
			files.push({ key, fullPath, rel });
		}
	}
	files.sort((a, b) => {
		if (a.key === "init") return 1;
		if (b.key === "init") return -1;
		return a.key.localeCompare(b.key);
	});
	return files;
}

/**
 * Token-aware Luau safe minifier.
 * Strips comments and redundant whitespace/newlines without touching string literals
 * or long-bracket strings, preserving word boundaries cleanly.
 */
function minifyLuau(source) {
	const out = [];
	const len = source.length;
	let i = 0;

	const isWordChar = (ch) => ch !== "" && /[A-Za-z0-9_]/.test(ch);

	function matchLongBracket(pos) {
		if (source[pos] !== "[") return -1;
		let eq = 0;
		let j = pos + 1;
		while (j < len && source[j] === "=") {
			eq++;
			j++;
		}
		if (j < len && source[j] === "[") {
			return eq;
		}
		return -1;
	}

	function consumeLongBracket(pos, eqCount) {
		const closeTag = "]" + "=".repeat(eqCount) + "]";
		const start = pos + 2 + eqCount;
		const endIdx = source.indexOf(closeTag, start);
		if (endIdx === -1) {
			return len;
		}
		return endIdx + closeTag.length;
	}

	function pushSpaceIfNeeded(nextChar) {
		if (out.length === 0) return;
		const prev = out[out.length - 1];
		const lastChar = prev[prev.length - 1];
		if (!lastChar || /\s/.test(lastChar)) return;
		if (isWordChar(lastChar) && isWordChar(nextChar)) {
			out.push(" ");
		} else if (lastChar === "-" && nextChar === "-") {
			out.push(" ");
		} else if ((lastChar === "[" && nextChar === "[") || (lastChar === "[" && nextChar === "=")) {
			out.push(" ");
		}
	}

	while (i < len) {
		const ch = source[i];

		// Comments: --[[ ... ]] or -- ...
		if (ch === "-" && source[i + 1] === "-") {
			const eq = matchLongBracket(i + 2);
			if (eq >= 0) {
				i = consumeLongBracket(i + 2, eq);
			} else {
				while (i < len && source[i] !== "\n") {
					i++;
				}
			}
			continue;
		}

		// Short string literals: "..." or '...'
		if (ch === '"' || ch === "'") {
			const quote = ch;
			let j = i + 1;
			while (j < len) {
				if (source[j] === "\\") {
					j += 2;
					continue;
				}
				if (source[j] === quote) {
					j++;
					break;
				}
				j++;
			}
			out.push(source.slice(i, j));
			i = j;
			continue;
		}

		// Long bracket strings: [[ ... ]] or [=[ ... ]=]
		if (ch === "[") {
			const eq = matchLongBracket(i);
			if (eq >= 0) {
				const end = consumeLongBracket(i, eq);
				pushSpaceIfNeeded("[");
				out.push(source.slice(i, end));
				i = end;
				continue;
			}
		}

		// Whitespace collapsing
		if (/\s/.test(ch)) {
			let hasNewline = ch === "\n" || ch === "\r";
			let j = i + 1;
			while (j < len && /\s/.test(source[j])) {
				if (source[j] === "\n" || source[j] === "\r") hasNewline = true;
				j++;
			}
			const nextChar = j < len ? source[j] : "";
			if (nextChar && nextChar !== "-") {
				if (hasNewline) {
					const prev = out.length > 0 ? out[out.length - 1] : "";
					const lastChar = prev[prev.length - 1] || "";
					if (lastChar && !/[\n;({\[,]/.test(lastChar) && !/^[)\]}.,;]/.test(nextChar)) {
						out.push("\n");
					} else {
						pushSpaceIfNeeded(nextChar);
					}
				} else {
					pushSpaceIfNeeded(nextChar);
				}
			}
			i = j;
			continue;
		}

		// Numbers / words / operators
		if (isWordChar(ch)) {
			let j = i + 1;
			while (j < len && isWordChar(source[j])) {
				j++;
			}
			const token = source.slice(i, j);
			pushSpaceIfNeeded(token[0]);
			out.push(token);
			i = j;
			continue;
		}

		pushSpaceIfNeeded(ch);
		out.push(ch);
		i++;
	}

	return out.join("").trim();
}

function build() {
	if (!fs.existsSync(SRC_DIR)) {
		console.error("Source directory not found:", SRC_DIR);
		process.exit(1);
	}

	const modules = collectLuauFiles(SRC_DIR);
	if (modules.length === 0) {
		console.error("No .luau files found in src/");
		process.exit(1);
	}

	const header = [
		`--[[`,
		`    Nyx UI v${VERSION} - Modern Lightweight Glass UI Library for Roblox`,
		`    License: MIT`,
		`    Bundled from modular src/ (${modules.length} modules)`,
		``,
		`    Standalone Usage:`,
		`        local Nyx = loadstring(game:HttpGet("https://raw.githubusercontent.com/<user>/NyxUI/main/dist/NyxUI.lua"))()`,
		`]]`,
		``,
	].join("\n");

	const chunks = [];
	chunks.push(header);
	chunks.push(`local __NYX_MODULES = {}`);
	chunks.push(`local __NYX_CACHE = {}`);
	chunks.push(`local function __nyx_require(id)`);
	chunks.push(`\tlocal cached = __NYX_CACHE[id]`);
	chunks.push(`\tif cached ~= nil then`);
	chunks.push(`\t\treturn cached`);
	chunks.push(`\tend`);
	chunks.push(`\tlocal factory = __NYX_MODULES[id]`);
	chunks.push(`\tif not factory then`);
	chunks.push(`\t\terror("[NyxUI] Unknown module: " .. tostring(id))`);
	chunks.push(`\tend`);
	chunks.push(`\tlocal result = factory(__nyx_require)`);
	chunks.push(`\tif result == nil then`);
	chunks.push(`\t\tresult = true`);
	chunks.push(`\tend`);
	chunks.push(`\t__NYX_CACHE[id] = result`);
	chunks.push(`\treturn result`);
	chunks.push(`end`);
	chunks.push(``);

	for (const mod of modules) {
		const raw = fs.readFileSync(mod.fullPath, "utf8").replace(/\r\n/g, "\n").trimEnd();
		chunks.push(`-- Module: ${mod.key}`);
		chunks.push(`__NYX_MODULES[${JSON.stringify(mod.key)}] = function(__require)`);
		chunks.push(raw);
		chunks.push(`end`);
		chunks.push(``);
	}

	chunks.push(`return __nyx_require("init")`);
	chunks.push(``);

	const bundle = chunks.join("\n");
	const minified = `-- Nyx UI v${VERSION} (MIT) | Standalone Minified Build\n` + minifyLuau(bundle) + "\n";

	fs.mkdirSync(DIST_DIR, { recursive: true });
	const outReadable = path.join(DIST_DIR, "NyxUI.lua");
	const outMin = path.join(DIST_DIR, "NyxUI.min.lua");

	fs.writeFileSync(outReadable, bundle, "utf8");
	fs.writeFileSync(outMin, minified, "utf8");

	const readableKB = (Buffer.byteLength(bundle, "utf8") / 1024).toFixed(2);
	const minKB = (Buffer.byteLength(minified, "utf8") / 1024).toFixed(2);
	const readableLines = bundle.split("\n").length;
	const minLines = minified.split("\n").length;

	console.log(`[NyxUI Build] Bundled ${modules.length} modules successfully:`);
	console.log(`  - dist/NyxUI.lua     : ${readableLines} lines (${readableKB} KB)`);
	console.log(`  - dist/NyxUI.min.lua : ${minLines} lines (${minKB} KB)`);
}

build();
