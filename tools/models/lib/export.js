// Exporta as malhas:
//   assets/models/items/<Item>.obj     referência, com as cores do desenho;
//   src/shared/MeshBuild/<Item>.luau   dados que o Studio usa para publicar cada malha, já com as
//                                      cores compensadas para a luz do jogo (ver gamecolor.js);
//                                      temporário, só com --studio;
//   src/shared/ItemMeshConfig.luau     config do jogo: tamanho, centro, cor e MeshId de cada peça.

const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const { hexToRgb } = require("./kit");
const { toGame } = require("./gamecolor");

const UNIT = 1000; // posições em milésimos de stud

const IDS_PATH = path.join(__dirname, "..", "mesh-ids.json");

function pieceData(piece, toRoblox) {
	const triangles = piece.triangles.map((triangle) => ({
		points: triangle.points.map(toRoblox),
		color: triangle.color,
	}));
	const min = [Infinity, Infinity, Infinity];
	const max = [-Infinity, -Infinity, -Infinity];
	for (const triangle of triangles) {
		for (const point of triangle.points) {
			for (let k = 0; k < 3; k++) {
				min[k] = Math.min(min[k], point[k]);
				max[k] = Math.max(max[k], point[k]);
			}
		}
	}
	const round = (value) => Math.round(value * UNIT) / UNIT;
	const center = min.map((value, k) => round((value + max[k]) / 2));
	const size = min.map((value, k) => round(max[k] - value));

	const colors = [];
	const areas = {};
	const vertexIndex = new Map();
	const vertices = [];
	const faces = [];
	for (const triangle of triangles) {
		if (!colors.includes(triangle.color)) colors.push(triangle.color);
		const [a, b, c] = triangle.points;
		const ab = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
		const ac = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
		const area = Math.hypot(ab[1] * ac[2] - ab[2] * ac[1], ab[2] * ac[0] - ab[0] * ac[2], ab[0] * ac[1] - ab[1] * ac[0]);
		areas[triangle.color] = (areas[triangle.color] || 0) + area;
		const indices = triangle.points.map((point) => {
			const local = point.map((value, k) => Math.round((value - center[k]) * UNIT));
			const key = local.join(",");
			if (!vertexIndex.has(key)) {
				vertexIndex.set(key, vertices.length / 3 + 1);
				vertices.push(...local);
			}
			return vertexIndex.get(key);
		});
		if (new Set(indices).size < 3) continue; // degenerou no arredondamento
		faces.push(...indices, colors.indexOf(triangle.color) + 1);
	}
	const dominant = Object.keys(areas).sort((a, b) => areas[b] - areas[a])[0];
	// Na malha vão as cores que o jogo precisa receber para mostrar as do desenho
	const gameColors = colors.map(toGame);
	const hash = crypto.createHash("sha1").update(JSON.stringify([vertices, faces, gameColors])).digest("hex").slice(0, 12);
	return { name: piece.name, center, size, colors: gameColors, vertices, faces, dominant: toGame(dominant), hash, triangles };
}

function writeObj(file, model, pieces) {
	const lines = [`# ${model.id}: gerado por tools/models/build.js (eixos do Roblox, em studs)`];
	let offset = 1;
	for (const piece of pieces) {
		lines.push(`o ${piece.name}`);
		for (const triangle of piece.triangles) {
			const [r, g, b] = hexToRgb(triangle.color).map((value) => (value / 255).toFixed(3));
			for (const point of triangle.points) lines.push(`v ${point.map((value) => value.toFixed(4)).join(" ")} ${r} ${g} ${b}`);
			lines.push(`f ${offset} ${offset + 1} ${offset + 2}`);
			offset += 3;
		}
	}
	fs.writeFileSync(file, lines.join("\n") + "\n");
}

const vector = (values) => `Vector3.new(${values.join(", ")})`;

module.exports = (models, { ROOT, toRoblox }) => {
	const ids = fs.existsSync(IDS_PATH) ? JSON.parse(fs.readFileSync(IDS_PATH, "utf8")) : {};
	const forStudio = process.argv.includes("--studio");
	const objDirectory = path.join(ROOT, "assets", "models", "items");
	const buildDirectory = path.join(ROOT, "src", "shared", "MeshBuild");
	fs.mkdirSync(objDirectory, { recursive: true });
	if (forStudio) fs.mkdirSync(buildDirectory, { recursive: true });

	const entries = [];
	for (const model of models) {
		const pieces = model.pieces.filter((piece) => !piece.iconOnly).map((piece) => pieceData(piece, toRoblox));
		writeObj(path.join(objDirectory, `${model.id}.obj`), model, pieces);
		for (const piece of pieces) {
			const key = `${model.id}/${piece.name}`;
			const known = ids[key];
			const isCurrent = known && known.hash === piece.hash;
			entries.push({ key, piece, meshId: isCurrent ? known.id : "" });
			if (!isCurrent) console.log(`a publicar: ${key} (${piece.faces.length / 4} tri)`);
		}
		if (forStudio) {
			const body = pieces
				.map(
					(piece) =>
						`\t{ Name = "${piece.name}", Hash = "${piece.hash}", Center = ${vector(piece.center)}, ` +
						`Colors = { ${piece.colors.map((color) => `"${color.slice(1)}"`).join(", ")} }, ` +
						`V = { ${piece.vertices.join(",")} }, F = { ${piece.faces.join(",")} } },`
				)
				.join("\n");
			fs.writeFileSync(path.join(buildDirectory, `${model.id}.luau`), `return {\n${body}\n}\n`);
		}
	}

	const lines = entries.map(({ key, piece, meshId }) => {
		const [r, g, b] = hexToRgb(piece.dominant);
		return (
			`\t["${key}"] = { Size = ${vector(piece.size)}, Center = ${vector(piece.center)}, ` +
			`Color = Color3.fromRGB(${r}, ${g}, ${b}), MeshId = "${meshId}" },`
		);
	});
	const config = [
		"--!strict",
		"-- GERADO por tools/models/build.js export: não edite à mão.",
		"-- Malhas low poly dos itens (ver docs/refs/3d/modelos-low-poly.md). A chave é \"<Item>/<Peça>\", a",
		"-- mesma da MeshPart em ReplicatedStorage.Models.Items.<Item>.<Peça>. Size e Center são a caixa da",
		"-- malha a partir da origem do item (a empunhadura), em studs; Color é a cor que mais aparece,",
		"-- usada no bloco que entra no lugar quando a malha não está no place.",
		"",
		"export type Piece = { Size: Vector3, Center: Vector3, Color: Color3, MeshId: string }",
		"",
		"local PIECES: { [string]: Piece } = {",
		...lines,
		"}",
		"",
		"return table.freeze(PIECES)",
		"",
	].join("\n");
	if (!models.length) return;
	const isFull = fs.readdirSync(path.join(__dirname, "..", "models")).filter((file) => file.endsWith(".js")).length === models.length;
	if (isFull) fs.writeFileSync(path.join(ROOT, "src", "shared", "ItemMeshConfig.luau"), config);
	console.log(`${entries.length} peças em ${models.length} itens${isFull ? "; ItemMeshConfig.luau gravado" : ""}`);
};
