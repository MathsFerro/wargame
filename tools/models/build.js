// Gera os modelos low poly dos itens a partir das definições em models/.
//   node tools/models/build.js preview [Id ...]   folhas de conferência em tools/models/out/
//   node tools/models/build.js export [--studio]   OBJ, config do jogo e dados de publicação
//   node tools/models/build.js overview [Id ...]  uma folha só, com todos os itens
//   node tools/models/build.js icons [--studio]    miniaturas do jogo e arte dos Game Passes
//   node tools/models/build.js inside Id x y z     confere se um ponto (coordenadas do Roblox, as
//                                                   do módulo do item) fica dentro da malha Body
// O guia do padrão está em docs/refs/3d/modelos-low-poly.md.

const fs = require("fs");
const path = require("path");
const { Model, toRoblox } = require("./lib/kit");
const palette = require("./lib/palette");
const { render, trim, sheet, writePng } = require("./lib/render");

const ROOT = path.resolve(__dirname, "..", "..");
const OUT = path.join(__dirname, "out");

function loadModels(filter) {
	const directory = path.join(__dirname, "models");
	return fs
		.readdirSync(directory)
		.filter((file) => file.endsWith(".js"))
		.map((file) => require(path.join(directory, file))(Model, palette))
		.filter((model) => !filter.length || filter.includes(model.id));
}

const allTriangles = (model, withIconOnly = true) =>
	model.pieces.filter((piece) => withIconOnly || !piece.iconOnly).flatMap((piece) => piece.triangles);

function bounds(triangles) {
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
	return { min, max };
}

function preview(models) {
	fs.mkdirSync(OUT, { recursive: true });
	for (const model of models) {
		const triangles = allTriangles(model);
		const scale = model.meta.previewScale || 260;
		const images = [
			render(triangles, { pixelsPerStud: scale, ink: 1.2 }),
			render(triangles, { pixelsPerStud: scale, ink: 1.2, yaw: 180 }),
			render(triangles, { pixelsPerStud: scale, ink: 1.2, yaw: 40, pitch: 22 }),
			render(triangles, { pixelsPerStud: scale, ink: 1.2, yaw: -140, pitch: 25 }),
			render(triangles, { pixelsPerStud: scale, ink: 1.2, yaw: 90, pitch: 0 }),
			render(triangles, { pixelsPerStud: scale, ink: 1.2, pitch: 89 }),
		];
		writePng(path.join(OUT, `${model.id}.png`), sheet(images, 2));
		const size = bounds(triangles);
		const stats = model.pieces.map((piece) => `${piece.name}${piece.iconOnly ? "*" : ""}=${piece.triangles.length}`).join(" ");
		console.log(`${model.id}: ${triangles.length} tri | ${stats} | x ${size.min[0].toFixed(2)}..${size.max[0].toFixed(2)} y ${size.min[1].toFixed(2)}..${size.max[1].toFixed(2)} z ${size.min[2].toFixed(2)}..${size.max[2].toFixed(2)}`);
	}
}

// Uma folha só, com a vista lateral e a de três quartos de cada item
function overview(models) {
	fs.mkdirSync(OUT, { recursive: true });
	const images = [];
	for (const model of models) {
		const triangles = allTriangles(model);
		const scale = model.meta.previewScale || 150;
		images.push(render(triangles, { pixelsPerStud: scale, ink: 1 }));
		images.push(render(triangles, { pixelsPerStud: scale, ink: 1, yaw: 35, pitch: 20 }));
		images.push(render(triangles, { pixelsPerStud: scale, ink: 1, yaw: -145, pitch: 20 }));
		console.log(`${model.id}: ${triangles.length} tri | ${model.pieces.map((piece) => `${piece.name}${piece.iconOnly ? "*" : ""}=${piece.triangles.length}`).join(" ")}`);
	}
	writePng(path.join(OUT, "_overview.png"), sheet(images, 3));
}

// Quantas voltas a superfície dá em torno do ponto: 1 dentro de uma malha fechada, 0 fora
function windingNumber(triangles, point) {
	const from = (vertex) => vertex.map((value, axis) => value - point[axis]);
	const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
	const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
	const length = (a) => Math.sqrt(dot(a, a));
	let total = 0;
	for (const triangle of triangles) {
		const [a, b, c] = triangle.points.map((vertex) => from(toRoblox(vertex)));
		const [la, lb, lc] = [length(a), length(b), length(c)];
		const solid = dot(a, cross(b, c));
		total += 2 * Math.atan2(solid, la * lb * lc + dot(a, b) * lc + dot(b, c) * la + dot(c, a) * lb);
	}
	return Math.abs(total / (4 * Math.PI));
}

// O ponto de pega (ItemMeshModule.grip) é um bloco opaco de 0,02 stud: o bloco inteiro precisa
// ficar dentro da malha, ou aparece na mão do personagem
function inside(model, point) {
	const GRIP_HALF = 0.01;
	const body = model.pieces.filter((piece) => piece.name === "Body" && !piece.iconOnly).flatMap((piece) => piece.triangles);
	let lowest = Infinity;
	for (const x of [-GRIP_HALF, GRIP_HALF]) {
		for (const y of [-GRIP_HALF, GRIP_HALF]) {
			for (const z of [-GRIP_HALF, GRIP_HALF]) {
				lowest = Math.min(lowest, windingNumber(body, [point[0] + x, point[1] + y, point[2] + z]));
			}
		}
	}
	console.log(`${model.id}: ${lowest > 0.5 ? "dentro da malha" : "FORA da malha"} (voltas no pior canto: ${lowest.toFixed(2)})`);
}

const [command, ...rest] = process.argv.slice(2);
const ids = command === "inside" ? rest.slice(0, 1) : rest.filter((value) => !value.startsWith("--"));
const models = loadModels(ids);
if (command === "inside") inside(models[0], rest.slice(1, 4).map(Number));
else if (command === "preview") preview(models);
else if (command === "overview") overview(models);
else if (command === "export") require("./lib/export")(models, { ROOT, OUT, bounds, toRoblox });
else if (command === "icons") require("./lib/icons")(models, { ROOT, OUT, allTriangles, render, trim, sheet, writePng });
else console.log("uso: node tools/models/build.js preview|overview|export|icons [Id ...] | inside Id x y z");
