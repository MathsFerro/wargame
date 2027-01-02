// Renderizador em software (ortográfico, z-buffer, sombreamento plano) e gravação de PNG, sem
// dependências. Serve para conferir os modelos e para gerar os ícones "adesivo".

const fs = require("fs");
const zlib = require("zlib");
const { hexToRgb, sub, cross, dot } = require("./kit");

const INK = [26, 29, 42]; // contorno dos ícones (#1a1d2a)

function normalized(vector) {
	const length = Math.hypot(...vector) || 1;
	return vector.map((value) => value / length);
}

// Câmera olhando o lado direito da arma (cano para a direita na imagem), girada por yaw (em volta
// de y), pitch (inclina para ver de cima) e roll (gira a imagem), em graus
function createView({ yaw = 0, pitch = 0, roll = 0 }) {
	const [y, p, r] = [yaw, pitch, roll].map((degrees) => (degrees * Math.PI) / 180);
	// O olho fica em +z (lado direito da arma) e o cano (+x) aponta para a direita da imagem
	const toEye = [Math.sin(y) * Math.cos(p), Math.sin(p), Math.cos(y) * Math.cos(p)];
	const right = normalized(cross([0, 1, 0], toEye));
	const up = normalized(cross(toEye, right));
	const [cosine, sine] = [Math.cos(r), Math.sin(r)];
	const rolledRight = right.map((value, i) => value * cosine - up[i] * sine);
	const rolledUp = up.map((value, i) => right[i] * sine + value * cosine);
	return { right: rolledRight, up: rolledUp, toEye };
}

// triangles: { points, color, shape }. Devolve { width, height, data (RGBA) }
function render(triangles, options = {}) {
	const view = createView(options);
	const scaleUp = options.supersample || 3;
	const padding = (options.padding ?? 10) * scaleUp;
	const outline = Math.round((options.outline ?? 0) * scaleUp);
	const light = normalized(options.light || [0.35, 0.8, 0.5]);

	const projected = triangles.map((triangle) => {
		const points = triangle.points.map((point) => [dot(point, view.right), dot(point, view.up), dot(point, view.toEye)]);
		const normal = normalized(cross(sub(triangle.points[1], triangle.points[0]), sub(triangle.points[2], triangle.points[0])));
		return { points, normal, color: triangle.color, shape: triangle.shape };
	});
	let [minX, maxX, minY, maxY] = [Infinity, -Infinity, Infinity, -Infinity];
	for (const triangle of projected) {
		for (const [x, y] of triangle.points) {
			minX = Math.min(minX, x);
			maxX = Math.max(maxX, x);
			minY = Math.min(minY, y);
			maxY = Math.max(maxY, y);
		}
	}
	// Encaixa em options.width x options.height (pixels finais), faz o lado maior medir
	// options.maxSide ou usa pixelsPerStud
	const margin = padding + outline;
	let zoom = (options.pixelsPerStud || 100) * scaleUp;
	if (options.maxSide) zoom = (options.maxSide * scaleUp - margin * 2) / Math.max(maxX - minX, maxY - minY);
	if (options.width && options.height) {
		zoom = Math.min(
			(options.width * scaleUp - margin * 2) / (maxX - minX),
			(options.height * scaleUp - margin * 2) / (maxY - minY)
		);
	}
	const width = options.width ? options.width * scaleUp : Math.ceil((maxX - minX) * zoom + margin * 2);
	const height = options.height ? options.height * scaleUp : Math.ceil((maxY - minY) * zoom + margin * 2);
	const offsetX = (width - (maxX - minX) * zoom) / 2 - minX * zoom;
	const offsetY = (height - (maxY - minY) * zoom) / 2 + maxY * zoom;

	const depth = new Float32Array(width * height).fill(-Infinity);
	const shapeAt = new Int32Array(width * height);
	const faceAt = new Int32Array(width * height).fill(-1);
	const color = new Uint8ClampedArray(width * height * 3);

	projected.forEach((triangle, faceIndex) => {
		const facing = dot(triangle.normal, view.toEye);
		if (facing <= 0) return; // face de costas
		const shade = 0.62 + 0.5 * Math.max(0, dot(triangle.normal, light)) + 0.1 * Math.max(0, triangle.normal[1]);
		const rgb = hexToRgb(triangle.color).map((value) => Math.min(255, value * shade));
		const [a, b, c] = triangle.points.map(([x, y, z]) => [x * zoom + offsetX, offsetY - y * zoom, z]);
		const area = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
		if (Math.abs(area) < 1e-9) return;
		const x0 = Math.max(0, Math.floor(Math.min(a[0], b[0], c[0])));
		const x1 = Math.min(width - 1, Math.ceil(Math.max(a[0], b[0], c[0])));
		const y0 = Math.max(0, Math.floor(Math.min(a[1], b[1], c[1])));
		const y1 = Math.min(height - 1, Math.ceil(Math.max(a[1], b[1], c[1])));
		for (let py = y0; py <= y1; py++) {
			for (let px = x0; px <= x1; px++) {
				const [sx, sy] = [px + 0.5, py + 0.5];
				const w0 = ((b[0] - sx) * (c[1] - sy) - (b[1] - sy) * (c[0] - sx)) / area;
				const w1 = ((c[0] - sx) * (a[1] - sy) - (c[1] - sy) * (a[0] - sx)) / area;
				const w2 = 1 - w0 - w1;
				if (w0 < 0 || w1 < 0 || w2 < 0) continue;
				const z = w0 * a[2] + w1 * b[2] + w2 * c[2];
				const index = py * width + px;
				if (z <= depth[index]) continue;
				depth[index] = z;
				shapeAt[index] = triangle.shape;
				faceAt[index] = faceIndex;
				color[index * 3] = rgb[0];
				color[index * 3 + 1] = rgb[1];
				color[index * 3 + 2] = rgb[2];
			}
		}
	});

	// Linhas finas entre peças e nos degraus de profundidade
	const inkWidth = Math.round((options.ink ?? 0) * scaleUp);
	const isLine = new Uint8Array(width * height);
	if (inkWidth > 0) {
		const step = Math.max(1, Math.round(inkWidth / 2));
		for (let py = step; py < height - step; py++) {
			for (let px = step; px < width - step; px++) {
				const index = py * width + px;
				if (faceAt[index] < 0) continue;
				for (const neighbor of [index + step, index + step * width]) {
					if (faceAt[neighbor] < 0) continue;
					const differentShape = shapeAt[neighbor] !== shapeAt[index];
					const jump = Math.abs(depth[neighbor] - depth[index]) * zoom > inkWidth * 6;
					if (differentShape || jump) {
						for (let dy = -step; dy <= step; dy++) {
							for (let dx = -step; dx <= step; dx++) isLine[index + dy * width + dx] = 1;
						}
					}
				}
			}
		}
	}

	// Contorno grosso por fora: pixels a até "outline" da silhueta (distância euclidiana, para os
	// cantos saírem redondos)
	const alpha = new Uint8Array(width * height);
	if (outline > 0) {
		const FAR = 1e12;
		const squared = new Float64Array(width * height);
		for (let i = 0; i < squared.length; i++) squared[i] = faceAt[i] >= 0 ? 0 : FAR;
		const size = Math.max(width, height);
		const [line, result, vertex, bound] = [new Float64Array(size), new Float64Array(size), new Int32Array(size), new Float64Array(size + 1)];
		// Transformada de distância em uma dimensão (envelope inferior de parábolas)
		const transform = (length) => {
			let last = 0;
			vertex[0] = 0;
			bound[0] = -Infinity;
			bound[1] = Infinity;
			for (let q = 1; q < length; q++) {
				let cut;
				do {
					const p = vertex[last];
					cut = (line[q] + q * q - (line[p] + p * p)) / (2 * q - 2 * p);
				} while (cut <= bound[last] && --last >= 0);
				last++;
				vertex[last] = q;
				bound[last] = cut;
				bound[last + 1] = Infinity;
			}
			last = 0;
			for (let q = 0; q < length; q++) {
				while (bound[last + 1] < q) last++;
				const p = vertex[last];
				result[q] = (q - p) * (q - p) + line[p];
			}
		};
		for (let px = 0; px < width; px++) {
			for (let py = 0; py < height; py++) line[py] = squared[py * width + px];
			transform(height);
			for (let py = 0; py < height; py++) squared[py * width + px] = result[py];
		}
		for (let py = 0; py < height; py++) {
			for (let px = 0; px < width; px++) line[px] = squared[py * width + px];
			transform(width);
			for (let px = 0; px < width; px++) alpha[py * width + px] = result[px] <= outline * outline ? 1 : 0;
		}
	}

	// Reduz para o tamanho final, com média
	const outWidth = Math.floor(width / scaleUp);
	const outHeight = Math.floor(height / scaleUp);
	const data = Buffer.alloc(outWidth * outHeight * 4);
	for (let oy = 0; oy < outHeight; oy++) {
		for (let ox = 0; ox < outWidth; ox++) {
			let [r, g, b, a] = [0, 0, 0, 0];
			for (let sy = 0; sy < scaleUp; sy++) {
				for (let sx = 0; sx < scaleUp; sx++) {
					const index = (oy * scaleUp + sy) * width + ox * scaleUp + sx;
					if (faceAt[index] >= 0) {
						const line = isLine[index];
						r += line ? INK[0] : color[index * 3];
						g += line ? INK[1] : color[index * 3 + 1];
						b += line ? INK[2] : color[index * 3 + 2];
						a += 1;
					} else if (alpha[index]) {
						r += INK[0];
						g += INK[1];
						b += INK[2];
						a += 1;
					}
				}
			}
			const out = (oy * outWidth + ox) * 4;
			if (a > 0) {
				data[out] = r / a;
				data[out + 1] = g / a;
				data[out + 2] = b / a;
				data[out + 3] = (a / (scaleUp * scaleUp)) * 255;
			}
		}
	}
	return { width: outWidth, height: outHeight, data };
}

// Corta as bordas transparentes, deixando "padding" pixels
function trim(image, padding = 2) {
	let [minX, maxX, minY, maxY] = [image.width, -1, image.height, -1];
	for (let y = 0; y < image.height; y++) {
		for (let x = 0; x < image.width; x++) {
			if (image.data[(y * image.width + x) * 4 + 3] > 0) {
				minX = Math.min(minX, x);
				maxX = Math.max(maxX, x);
				minY = Math.min(minY, y);
				maxY = Math.max(maxY, y);
			}
		}
	}
	minX = Math.max(0, minX - padding);
	minY = Math.max(0, minY - padding);
	maxX = Math.min(image.width - 1, maxX + padding);
	maxY = Math.min(image.height - 1, maxY + padding);
	const width = maxX - minX + 1;
	const height = maxY - minY + 1;
	const data = Buffer.alloc(width * height * 4);
	for (let y = 0; y < height; y++) {
		image.data.copy(data, y * width * 4, ((y + minY) * image.width + minX) * 4, ((y + minY) * image.width + minX + width) * 4);
	}
	return { width, height, data };
}

// Cola imagens em uma folha, com fundo liso, para conferência
function sheet(images, columns, background = [128, 139, 168]) {
	const cellWidth = Math.max(...images.map((image) => image.width));
	const cellHeight = Math.max(...images.map((image) => image.height));
	const rows = Math.ceil(images.length / columns);
	const width = cellWidth * columns;
	const height = cellHeight * rows;
	const data = Buffer.alloc(width * height * 4);
	for (let i = 0; i < width * height; i++) data.set([...background, 255], i * 4);
	images.forEach((image, index) => {
		const left = (index % columns) * cellWidth + Math.floor((cellWidth - image.width) / 2);
		const top = Math.floor(index / columns) * cellHeight + Math.floor((cellHeight - image.height) / 2);
		for (let y = 0; y < image.height; y++) {
			for (let x = 0; x < image.width; x++) {
				const source = (y * image.width + x) * 4;
				const target = ((top + y) * width + left + x) * 4;
				const a = image.data[source + 3] / 255;
				for (let k = 0; k < 3; k++) data[target + k] = image.data[source + k] * a + data[target + k] * (1 - a);
			}
		}
	});
	return { width, height, data };
}

const CRC_TABLE = new Int32Array(256).map((_, n) => {
	let c = n;
	for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
	return c;
});

function crc32(buffer) {
	let crc = -1;
	for (const byte of buffer) crc = CRC_TABLE[(crc ^ byte) & 255] ^ (crc >>> 8);
	return (crc ^ -1) >>> 0;
}

function chunk(type, body) {
	const head = Buffer.alloc(8);
	head.writeUInt32BE(body.length, 0);
	head.write(type, 4, "ascii");
	const tail = Buffer.alloc(4);
	tail.writeUInt32BE(crc32(Buffer.concat([head.subarray(4), body])), 0);
	return Buffer.concat([head, body, tail]);
}

function writePng(path, image) {
	const header = Buffer.alloc(13);
	header.writeUInt32BE(image.width, 0);
	header.writeUInt32BE(image.height, 4);
	header.set([8, 6, 0, 0, 0], 8);
	const raw = Buffer.alloc((image.width * 4 + 1) * image.height);
	for (let y = 0; y < image.height; y++) {
		image.data.copy(raw, y * (image.width * 4 + 1) + 1, y * image.width * 4, (y + 1) * image.width * 4);
	}
	const png = Buffer.concat([
		Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
		chunk("IHDR", header),
		chunk("IDAT", zlib.deflateSync(raw, { level: 9 })),
		chunk("IEND", Buffer.alloc(0)),
	]);
	fs.writeFileSync(path, png);
}

module.exports = { render, trim, sheet, writePng };
