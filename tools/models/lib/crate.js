// Casco comum das caixas soltas no chão (Caixa médica, de Shields e de Terra): 1,6 de comprimento
// (eixo z da autoria, X do Roblox), 0,84 de altura e 1,08 de largura, com a origem no centro da
// base. Nada passa desse volume, porque a malha também é a área de acerto da caixa.
const HALF_LENGTH = 0.8;
const HALF_WIDTH = 0.54;
const HEIGHT = 0.84;

function hull(piece, colors, options = {}) {
	const top = options.open ? 0.66 : 0.58;
	piece.front(colors.body, [[-0.76, 0], [0.76, 0], [0.76, top], [-0.76, top]], -0.5, 0.5, { bevel: 0.05 });
	if (!options.open) {
		piece.front(colors.lid, [[-0.78, 0.56], [0.78, 0.56], [0.78, 0.82], [-0.78, 0.82]], -0.52, 0.52, { bevel: 0.06 });
	}
	const strapHeight = options.open ? 0.7 : HEIGHT;
	for (const z of [-0.44, 0.44]) {
		piece.box(colors.trim, [0, strapHeight / 2, z], [HALF_WIDTH * 2, strapHeight, 0.14], { bevel: 0.03 });
		if (!options.open) {
			for (const x of [-0.525, 0.525]) piece.box(colors.metal, [x, 0.57, z], [0.03, 0.13, 0.08], { bevel: 0.008 });
		}
	}
	for (const z of [-0.775, 0.775]) piece.box(colors.metal, [0, 0.36, z], [0.42, 0.08, 0.05], { bevel: 0.015 });
}

// Emblema no topo e nas duas faces compridas; os pontos são (u, v), com v para cima
function emblem(piece, color, points, size = 1) {
	piece.top(color, points.map(([u, v]) => [-v * size, u * size]), 0.815, HEIGHT, { bevel: 0.006 });
	const face = points.map(([u, v]) => [u * size * 0.8, 0.3 + v * size * 0.8]);
	piece.front(color, face, 0.495, 0.52, { bevel: 0.006 });
	piece.front(color, face.map(([z, y]) => [-z, y]), -0.52, -0.495, { bevel: 0.006 });
}

module.exports = { hull, emblem, HALF_LENGTH, HALF_WIDTH, HEIGHT };
