// Ícones "adesivo" dos itens: o modelo visto quase de lado, com contorno grosso por fora e linhas
// finas entre as peças.
//   assets/images/icons/<Item>.png      miniatura do jogo (barra de itens, loadout e avisos), sem fundo;
//   assets/images/passes/art/<Item>.png arte dos ícones de Game Pass (generate_passes.ps1 põe o fundo
//                                       e o nome);
//   src/shared/IconBuild/<Item>.luau    pixels que o Studio usa para publicar cada miniatura
//                                       (temporário, só com --studio);
//   src/shared/ItemIconConfig.luau      config do jogo: imagem e proporção de cada miniatura.

const crypto = require("crypto");
const fs = require("fs");
const path = require("path");

const IDS_PATH = path.join(__dirname, "..", "icon-ids.json");
const INK = [26, 29, 42];

// Vista das armas; os outros itens trazem a sua em meta.icon. O giro na tela (roll) das armas
// fica por conta do jogo, que inclina mais a equipada
const WEAPON_VIEW = { yaw: -7, pitch: 10, roll: 0 };
const PASS_WEAPON_VIEW = { yaw: -16, pitch: 9, roll: 22 };
const GAME_SIDE = { weapon: 512, other: 320 }; // lado maior da miniatura, em pixels
const PASS_BOX = { width: 440, height: 300 };

// Pixels sem cobertura levam a cor do contorno, para o filtro da imagem não escurecer a borda
function bleed(image) {
	for (let i = 0; i < image.data.length; i += 4) {
		if (image.data[i + 3] === 0) image.data.set(INK, i);
	}
	return image;
}

// Sequências de pixels iguais: (quantidade de 1 a 255, r, g, b, a), em base64
function encode(image) {
	const runs = [];
	const { data } = image;
	let start = 0;
	for (let i = 4; i <= data.length; i += 4) {
		const same =
			i < data.length &&
			data[i] === data[start] &&
			data[i + 1] === data[start + 1] &&
			data[i + 2] === data[start + 2] &&
			data[i + 3] === data[start + 3] &&
			(i - start) / 4 < 255;
		if (same) continue;
		runs.push((i - start) / 4, data[start], data[start + 1], data[start + 2], data[start + 3]);
		start = i;
	}
	return Buffer.from(runs).toString("base64");
}

module.exports = (models, { ROOT, OUT, allTriangles, render, trim, sheet, writePng }) => {
	const ids = fs.existsSync(IDS_PATH) ? JSON.parse(fs.readFileSync(IDS_PATH, "utf8")) : {};
	const forStudio = process.argv.includes("--studio");
	const gameDirectory = path.join(ROOT, "assets", "images", "icons");
	const passDirectory = path.join(ROOT, "assets", "images", "passes", "art");
	const buildDirectory = path.join(ROOT, "src", "shared", "IconBuild");
	for (const directory of [gameDirectory, passDirectory]) fs.mkdirSync(directory, { recursive: true });
	if (forStudio) {
		fs.rmSync(buildDirectory, { recursive: true, force: true });
		fs.mkdirSync(buildDirectory, { recursive: true });
	}

	const entries = [];
	for (const model of models) {
		const triangles = allTriangles(model);
		const own = model.meta.icon;
		const view = own || WEAPON_VIEW;
		const side = own ? GAME_SIDE.other : GAME_SIDE.weapon;
		const icon = bleed(trim(render(triangles, { ...view, maxSide: side, outline: side / 52, ink: 1.3, padding: 2 }), 1));
		writePng(path.join(gameDirectory, `${model.id}.png`), icon);

		const passView = own || PASS_WEAPON_VIEW;
		const art = trim(render(triangles, { ...passView, ...PASS_BOX, outline: 12, ink: 1.6, padding: 2 }), 1);
		writePng(path.join(passDirectory, `${model.id}.png`), art);

		const data = encode(icon);
		const hash = crypto.createHash("sha1").update(`${icon.width}x${icon.height}:${data}`).digest("hex").slice(0, 12);
		const known = ids[model.id];
		const isCurrent = known && known.hash === hash;
		entries.push({ id: model.id, icon, art, image: isCurrent ? known.id : "" });
		if (!isCurrent) console.log(`a publicar: ${model.id} (${icon.width}x${icon.height}, ${Math.round(data.length / 1024)} KB)`);
		if (forStudio && !isCurrent) {
			fs.writeFileSync(
				path.join(buildDirectory, `${model.id}.luau`),
				`return { Width = ${icon.width}, Height = ${icon.height}, Hash = "${hash}", Data = "${data}" }\n`
			);
		}
	}

	// Folhas de conferência
	fs.mkdirSync(OUT, { recursive: true });
	writePng(path.join(OUT, "_icons.png"), sheet(entries.map((entry) => entry.icon), 5));
	writePng(path.join(OUT, "_pass-art.png"), sheet(entries.map((entry) => entry.art), 5));

	const lines = entries.map(
		({ id, icon, image }) => `\t["${id}"] = { Image = "${image}", AspectRatio = ${(icon.width / icon.height).toFixed(3)} },`
	);
	const config = [
		"--!strict",
		"-- GERADO por tools/models/build.js icons: não edite à mão.",
		"-- Miniaturas dos itens (ver docs/refs/3d/modelos-low-poly.md): a imagem publicada de cada uma e a",
		"-- proporção dela (largura sobre altura). Os PNG de origem ficam em assets/images/icons/.",
		"",
		"export type Icon = { Image: string, AspectRatio: number }",
		"",
		"local ICONS: { [string]: Icon } = {",
		...lines,
		"}",
		"",
		"return table.freeze(ICONS)",
		"",
	].join("\n");
	const total = fs.readdirSync(path.join(__dirname, "..", "models")).filter((file) => file.endsWith(".js")).length;
	const isFull = total === models.length;
	if (isFull) fs.writeFileSync(path.join(ROOT, "src", "shared", "ItemIconConfig.luau"), config);
	console.log(`${entries.length} ícones${isFull ? "; ItemIconConfig.luau gravado" : ""}`);
};
