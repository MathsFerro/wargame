// Kit de formas low poly dos itens. Eixos de autoria, em studs, com a origem na empunhadura:
//   x = frente (cano), y = cima, z = direita de quem segura.
// No Roblox a frente é -Z: a conversão (x, y, z) -> (z, y, -x) é feita na exportação.
// Toda face sai com sombreamento plano e os vértices no sentido anti-horário visto de fora.

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const cross = (a, b) => [
	a[1] * b[2] - a[2] * b[1],
	a[2] * b[0] - a[0] * b[2],
	a[0] * b[1] - a[1] * b[0],
];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

function signedArea(points) {
	let area = 0;
	for (let i = 0; i < points.length; i++) {
		const [x1, y1] = points[i];
		const [x2, y2] = points[(i + 1) % points.length];
		area += x1 * y2 - x2 * y1;
	}
	return area / 2;
}

// Anti-horário e sem pontos repetidos
function normalize(points) {
	const clean = points.filter((point, index) => {
		const next = points[(index + 1) % points.length];
		return Math.hypot(point[0] - next[0], point[1] - next[1]) > 1e-6;
	});
	return signedArea(clean) < 0 ? clean.reverse() : clean;
}

function isInside(p, a, b, c) {
	const d1 = (p[0] - b[0]) * (a[1] - b[1]) - (a[0] - b[0]) * (p[1] - b[1]);
	const d2 = (p[0] - c[0]) * (b[1] - c[1]) - (b[0] - c[0]) * (p[1] - c[1]);
	const d3 = (p[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (p[1] - a[1]);
	const hasNegative = d1 < -1e-9 || d2 < -1e-9 || d3 < -1e-9;
	const hasPositive = d1 > 1e-9 || d2 > 1e-9 || d3 > 1e-9;
	return !(hasNegative && hasPositive);
}

// Corte de orelhas. Devolve trios de índices do polígono
function triangulate(points) {
	const indices = points.map((_, index) => index);
	const triangles = [];
	let guard = points.length * points.length + 8;
	while (indices.length > 3 && guard-- > 0) {
		let clipped = false;
		for (let i = 0; i < indices.length; i++) {
			const ia = indices[(i + indices.length - 1) % indices.length];
			const ib = indices[i];
			const ic = indices[(i + 1) % indices.length];
			const [a, b, c] = [points[ia], points[ib], points[ic]];
			const turn = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
			if (turn <= 1e-10) continue;
			const blocked = indices.some(
				(index) =>
					index !== ia &&
					index !== ib &&
					index !== ic &&
					![a, b, c].some((corner) => Math.hypot(corner[0] - points[index][0], corner[1] - points[index][1]) < 1e-9) &&
					isInside(points[index], a, b, c)
			);
			if (blocked) continue;
			triangles.push([ia, ib, ic]);
			indices.splice(i, 1);
			clipped = true;
			break;
		}
		if (!clipped) indices.splice(0, 1); // polígono degenerado: descarta um ponto e segue
	}
	if (indices.length === 3) triangles.push([indices[0], indices[1], indices[2]]);
	return triangles;
}

// Contorno recuado para dentro, ponto a ponto (mesma contagem do original)
function inset(points, amount) {
	const count = points.length;
	return points.map((point, index) => {
		const previous = points[(index + count - 1) % count];
		const next = points[(index + 1) % count];
		const d1 = [point[0] - previous[0], point[1] - previous[1]];
		const d2 = [next[0] - point[0], next[1] - point[1]];
		const l1 = Math.hypot(d1[0], d1[1]);
		const l2 = Math.hypot(d2[0], d2[1]);
		const n1 = [-d1[1] / l1, d1[0] / l1];
		const n2 = [-d2[1] / l2, d2[0] / l2];
		const scale = Math.min(amount / Math.max(1 + n1[0] * n2[0] + n1[1] * n2[1], 0.35), amount * 2.2);
		return [point[0] + (n1[0] + n2[0]) * scale, point[1] + (n1[1] + n2[1]) * scale];
	});
}

// Junta o contorno e o furo em um polígono só, pela ponte mais curta entre os dois
function mergeLoops(loops) {
	const outer = loops[0].points.map((point, index) => ({ point, cap: loops[0].capPoints[index] }));
	if (loops.length === 1) return outer;
	const hole = loops[1].points.map((point, index) => ({ point, cap: loops[1].capPoints[index] }));
	let best = [0, 0, Infinity];
	outer.forEach((a, i) => {
		hole.forEach((b, j) => {
			const distance = Math.hypot(a.point[0] - b.point[0], a.point[1] - b.point[1]);
			if (distance < best[2]) best = [i, j, distance];
		});
	});
	const [i, j] = best;
	return [...outer.slice(0, i + 1), ...hole.slice(j), ...hole.slice(0, j + 1), ...outer.slice(i)];
}

const FRAMES = {
	// perfil lateral (x, y), largura em z
	side: { u: [1, 0, 0], v: [0, 1, 0], w: [0, 0, 1] },
	// seção frontal (z, y), comprimento em x (w = -x)
	front: { u: [0, 0, 1], v: [0, 1, 0], w: [-1, 0, 0] },
	// planta (x, z), altura em y (w = -y)
	top: { u: [1, 0, 0], v: [0, 0, 1], w: [0, -1, 0] },
};

const LATHE_AXES = {
	x: { a: [1, 0, 0], b: [0, 1, 0], c: [0, 0, 1] },
	y: { a: [0, 1, 0], b: [0, 0, 1], c: [1, 0, 0] },
	z: { a: [0, 0, 1], b: [1, 0, 0], c: [0, 1, 0] },
};

function rotate(point, axis, degrees, about) {
	const angle = (degrees * Math.PI) / 180;
	const [cosine, sine] = [Math.cos(angle), Math.sin(angle)];
	const p = sub(point, about);
	let rotated;
	if (axis === "x") rotated = [p[0], p[1] * cosine - p[2] * sine, p[1] * sine + p[2] * cosine];
	else if (axis === "y") rotated = [p[0] * cosine + p[2] * sine, p[1], -p[0] * sine + p[2] * cosine];
	else rotated = [p[0] * cosine - p[1] * sine, p[0] * sine + p[1] * cosine, p[2]];
	return [rotated[0] + about[0], rotated[1] + about[1], rotated[2] + about[2]];
}

let nextShapeId = 1;

class Piece {
	constructor(name) {
		this.name = name;
		this.triangles = []; // { points: [a, b, c], color: "#rrggbb", shape }
	}

	_emit(shape, color, options, a, b, c, outward) {
		let points = [a, b, c];
		const normal = cross(sub(b, a), sub(c, a));
		if (Math.hypot(...normal) < 1e-10) return;
		if (outward && dot(normal, outward) < 0) points = [a, c, b];
		for (const rotation of options.rot ? [].concat(options.rot) : []) {
			points = points.map((point) => rotate(point, rotation.axis, rotation.deg, rotation.at || [0, 0, 0]));
		}
		if (options.move) points = points.map((point) => [point[0] + options.move[0], point[1] + options.move[1], point[2] + options.move[2]]);
		this.triangles.push({ points, color, shape });
	}

	// Extrusão de um polígono entre w0 e w1, com chanfro de um segmento nas bordas
	_extrude(frame, color, rawPoints, w0, w1, options = {}) {
		const shape = nextShapeId++;
		const points = normalize(rawPoints);
		const low = Math.min(w0, w1);
		const high = Math.max(w0, w1);
		const smallest = Math.min(...points.map((p, i) => Math.hypot(p[0] - points[(i + 1) % points.length][0], p[1] - points[(i + 1) % points.length][1])));
		const bevel = Math.max(0, Math.min(options.bevel ?? 0.025, (high - low) * 0.45, smallest * 0.45));
		const capPoints = bevel > 0 ? inset(points, bevel) : points;
		const place = (point, w) => [
			frame.u[0] * point[0] + frame.v[0] * point[1] + frame.w[0] * w,
			frame.u[1] * point[0] + frame.v[1] * point[1] + frame.w[1] * w,
			frame.u[2] * point[0] + frame.v[2] * point[1] + frame.w[2] * w,
		];
		const emit = (a, b, c, outward) => this._emit(shape, color, options, a, b, c, outward);
		const minus = [-frame.w[0], -frame.w[1], -frame.w[2]];

		// Com furo: o contorno do furo entra no polígono por uma ponte, só para fechar as tampas
		const loops = [{ points, capPoints }];
		if (options.hole) {
			const hole = normalize(options.hole).reverse();
			loops.push({ points: hole, capPoints: bevel > 0 ? inset(hole, bevel) : hole });
		}
		const merged = mergeLoops(loops);
		for (const [ia, ib, ic] of triangulate(merged.map((entry) => entry.point))) {
			const [a, b, c] = [merged[ia].cap, merged[ib].cap, merged[ic].cap];
			emit(place(a, high), place(b, high), place(c, high), frame.w);
			emit(place(a, low), place(b, low), place(c, low), minus);
		}
		for (const loop of loops) this._walls(loop, frame, place, emit, low, high, bevel, minus);
		return this;
	}

	_walls(loop, frame, place, emit, low, high, bevel, minus) {
		const { points, capPoints } = loop;
		for (let i = 0; i < points.length; i++) {
			const j = (i + 1) % points.length;
			const edge = [points[j][0] - points[i][0], points[j][1] - points[i][1]];
			const outward2 = [edge[1], -edge[0]];
			const outward = [
				frame.u[0] * outward2[0] + frame.v[0] * outward2[1],
				frame.u[1] * outward2[0] + frame.v[1] * outward2[1],
				frame.u[2] * outward2[0] + frame.v[2] * outward2[1],
			];
			const [a, b, c, d] = [
				place(points[i], high - bevel),
				place(points[j], high - bevel),
				place(points[j], low + bevel),
				place(points[i], low + bevel),
			];
			emit(a, b, c, outward);
			emit(a, c, d, outward);
			if (bevel <= 0) continue;
			const length = Math.hypot(...outward) || 1;
			for (const [w, cap, direction] of [
				[high, high - bevel, frame.w],
				[low, low + bevel, minus],
			]) {
				const slanted = outward.map((value, k) => value / length + direction[k]);
				const [e, f, g, h] = [place(points[i], cap), place(points[j], cap), place(capPoints[j], w), place(capPoints[i], w)];
				emit(e, f, g, slanted);
				emit(e, g, h, slanted);
			}
		}
	}

	// Perfil lateral (x, y), centrado em z (options.z), com "width" de largura
	side(color, points, width, options = {}) {
		const z = options.z ?? 0;
		return this._extrude(FRAMES.side, color, points, z - width / 2, z + width / 2, options);
	}

	// O mesmo detalhe nas duas laterais: centro em z = ±at
	both(color, points, at, width = 0.02, options = {}) {
		this.side(color, points, width, { bevel: 0.006, ...options, z: at });
		return this.side(color, points, width, { bevel: 0.006, ...options, z: -at });
	}

	// Seção frontal (z, y), estendida de x0 a x1
	front(color, points, x0, x1, options = {}) {
		return this._extrude(FRAMES.front, color, points, -Math.max(x0, x1), -Math.min(x0, x1), options);
	}

	// Planta (x, z), estendida de y0 a y1
	top(color, points, y0, y1, options = {}) {
		return this._extrude(FRAMES.top, color, points, -Math.max(y0, y1), -Math.min(y0, y1), options);
	}

	// Caixa com chanfro: centro e tamanho em (x, y, z)
	box(color, center, size, options = {}) {
		const [hx, hy] = [size[0] / 2, size[1] / 2];
		const points = [
			[center[0] - hx, center[1] - hy],
			[center[0] + hx, center[1] - hy],
			[center[0] + hx, center[1] + hy],
			[center[0] - hx, center[1] + hy],
		];
		return this.side(color, points, size[2], { bevel: 0.015, ...options, z: center[2] });
	}

	// Sólido de revolução: profile é [[t, raio], ...] ao longo do eixo, de trás para a frente.
	// As pontas fecham sozinhas; voltar em t desenha uma cavidade (a boca do cano)
	lathe(color, profile, options = {}) {
		const shape = nextShapeId++;
		const axis = LATHE_AXES[options.axis || "x"];
		const center = options.at || [0, 0]; // as duas coordenadas fora do eixo, na ordem (b, c)
		const sides = options.sides || 8;
		const phase = options.phase ?? Math.PI / sides; // face plana para cima
		const squash = options.squash || [1, 1]; // achata em (b, c)
		const full = [...profile];
		if (!options.open && full[0][1] > 0) full.unshift([full[0][0], 0]);
		if (!options.open && full[full.length - 1][1] > 0) full.push([full[full.length - 1][0], 0]);
		const place = (t, radius, k) => {
			const angle = phase + (2 * Math.PI * k) / sides;
			const b = center[0] + Math.cos(angle) * radius * squash[0];
			const c = center[1] + Math.sin(angle) * radius * squash[1];
			return [
				axis.a[0] * t + axis.b[0] * b + axis.c[0] * c,
				axis.a[1] * t + axis.b[1] * b + axis.c[1] * c,
				axis.a[2] * t + axis.b[2] * b + axis.c[2] * c,
			];
		};
		for (let i = 0; i < full.length - 1; i++) {
			const [t0, r0] = full[i];
			const [t1, r1] = full[i + 1];
			for (let k = 0; k < sides; k++) {
				const [a, b, c, d] = [place(t0, r0, k), place(t0, r0, k + 1), place(t1, r1, k + 1), place(t1, r1, k)];
				this._emit(shape, color, options, a, b, c);
				this._emit(shape, color, options, a, c, d);
			}
		}
		return this;
	}

	// Tubo ao longo de x, de x0 a x1, no centro (y, options.z)
	tube(color, x0, x1, y, radius, options = {}) {
		const end = options.r1 ?? radius;
		const profile = [
			[x0, radius],
			[x1, end],
		];
		if (options.bore) profile.push([x1, options.bore], [x1 - (options.boreDepth || 0.06), options.bore]);
		return this.lathe(color, profile, { ...options, axis: "x", at: [y, options.z ?? 0] });
	}

	// Aro vazado de frente para x, em segmentos retos: centro (y, z), raios e profundidade
	ring(color, x, y, inner, outer, depth, options = {}) {
		const [x0, x1] = [x - depth / 2, x + depth / 2];
		return this.lathe(
			color,
			[
				[x0, inner],
				[x0, outer],
				[x1, outer],
				[x1, inner],
				[x0, inner],
			].map(([t, r]) => [t, Math.max(r, 1e-4)]),
			{ sides: 10, ...options, axis: "x", at: [y, options.z ?? 0], open: true }
		);
	}

	// Trilho dentado no topo: dentes de x0 a x1, entre y0 e y1
	teeth(color, x0, x1, y0, y1, count, width, options = {}) {
		const pitch = (x1 - x0) / count;
		for (let i = 0; i < count; i++) {
			const start = x0 + pitch * i;
			this.box(color, [start + pitch * 0.3, (y0 + y1) / 2, options.z ?? 0], [pitch * 0.6, y1 - y0, width], { bevel: 0, ...options });
		}
		return this;
	}
}

class Model {
	constructor(id) {
		this.id = id;
		this.pieces = [];
		this.meta = {};
	}

	piece(name) {
		const piece = new Piece(name);
		this.pieces.push(piece);
		return piece;
	}
}

function hexToRgb(hex) {
	const value = parseInt(hex.slice(1), 16);
	return [(value >> 16) & 255, (value >> 8) & 255, value & 255];
}

// (x, y, z) de autoria -> (X, Y, Z) do Roblox
const toRoblox = (point) => [point[2], point[1], -point[0]];

module.exports = { Model, Piece, hexToRgb, toRoblox, sub, cross, dot };
