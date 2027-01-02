// Compensa a iluminação do jogo. O place usa luz ambiente arroxeada e correção de cor com mais
// saturação, então uma peça com a cor da paleta aparece mais roxa e mais viva do que no desenho.
// A tabela game-lut.json guarda como o jogo mostra cada cor (medida no Studio, ver o guia em
// docs/refs/3d/modelos-low-poly.md); toGame devolve a cor que a malha precisa ter para o jogo
// mostrar, na média entre faces ao sol e à sombra, a cor desenhada.

const fs = require("fs");
const path = require("path");

const lut = JSON.parse(fs.readFileSync(path.join(__dirname, "game-lut.json"), "utf8"));
const LEVELS = lut.levels;
const COUNT = LEVELS.length;
const MAX = 255;

const hexToRgb = (hex) => [1, 3, 5].map((start) => parseInt(hex.slice(start, start + 2), 16));
const rgbToHex = (rgb) => "#" + rgb.map((value) => Math.round(value).toString(16).padStart(2, "0")).join("");

// Posição de um valor na grade: o índice da célula e a fração dentro dela. Fora da grade, extrapola
function locate(value) {
	let index = 0;
	while (index < COUNT - 2 && value > LEVELS[index + 1]) index++;
	return [index, (value - LEVELS[index]) / (LEVELS[index + 1] - LEVELS[index])];
}

// Como o jogo mostra a cor (interpolação trilinear da tabela)
function shown(rgb) {
	const [ri, rf] = locate(rgb[0]);
	const [gi, gf] = locate(rgb[1]);
	const [bi, bf] = locate(rgb[2]);
	const out = [0, 0, 0];
	for (let dr = 0; dr < 2; dr++) {
		for (let dg = 0; dg < 2; dg++) {
			for (let db = 0; db < 2; db++) {
				const weight = (dr ? rf : 1 - rf) * (dg ? gf : 1 - gf) * (db ? bf : 1 - bf);
				const sample = lut.shown[((ri + dr) * COUNT + gi + dg) * COUNT + bi + db];
				for (let k = 0; k < 3; k++) out[k] += weight * sample[k];
			}
		}
	}
	return out.map((value) => Math.min(MAX, Math.max(0, value)));
}

const distance = (a, b) => (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2;

const cache = new Map();

// A cor da malha para o jogo mostrar a cor desenhada
function toGame(hex) {
	if (cache.has(hex)) return cache.get(hex);
	const target = hexToRgb(hex);
	let best = target;
	let bestDistance = distance(shown(target), target);
	// Busca do grosso para o fino em volta do melhor ponto
	for (const step of [32, 8, 2, 1]) {
		const origin = best;
		for (let r = -4; r <= 4; r++) {
			for (let g = -4; g <= 4; g++) {
				for (let b = -4; b <= 4; b++) {
					const candidate = [origin[0] + r * step, origin[1] + g * step, origin[2] + b * step];
					if (candidate.some((value) => value < 0 || value > MAX)) continue;
					const candidateDistance = distance(shown(candidate), target);
					if (candidateDistance < bestDistance) {
						best = candidate;
						bestDistance = candidateDistance;
					}
				}
			}
		}
	}
	const result = rgbToHex(best);
	cache.set(hex, result);
	return result;
}

module.exports = { toGame, shown, hexToRgb, rgbToHex };
