import { spawnSync } from "node:child_process";
import { mkdirSync, statSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
mkdirSync(resolve(root, "dist"), { recursive: true });

function Run(label, args) {
	console.log(`[build] ${label}`);
	const result = spawnSync("darklua", args, {
		cwd: root,
		stdio: "inherit",
		shell: process.platform === "win32",
	});
	if (result.error) {
		console.error(`[build] failed to start darklua: ${result.error.message}`);
		process.exit(1);
	}
	if (result.status !== 0) {
		process.exit(result.status ?? 1);
	}
}

Run("readable bundle", ["process", "--config", ".darklua.json", "src/init.luau", "dist/FlintUI.luau"]);
Run("minified bundle", [
	"process",
	"--config",
	".darklua.min.json",
	"--format",
	"dense",
	"src/init.luau",
	"dist/FlintUI.min.luau",
]);

for (const file of ["dist/FlintUI.luau", "dist/FlintUI.min.luau"]) {
	const size = statSync(resolve(root, file)).size;
	console.log(`[build] ${file}: ${(size / 1024).toFixed(1)} KB`);
}
