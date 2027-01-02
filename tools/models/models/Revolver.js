// Revólver .357: cano grosso com reforço embaixo, armação de aço e punho curvo de madeira. O
// tambor é a peça "Cylinder" (centro em y = 0,15, x = 0,11): gira um sexto de volta a cada tiro e
// abre para o lado na recarga. A alça e a massa continuam em Parts.
module.exports = (Model, C) => {
	const m = new Model("Revolver");
	const [S, M, D, W] = [C.silver, C.steel, C.dark, C.wood];
	const k = m.piece("Body");
	// Cano com reforço e nervura
	k.side(S, [[0.27, 0.04], [0.84, 0.04], [0.9, 0.1], [0.9, 0.31], [0.86, 0.345], [0.27, 0.345]], 0.15, { bevel: 0.04 });
	k.both(M, [[0.32, 0.13], [0.86, 0.13], [0.86, 0.16], [0.32, 0.16]], 0.076, 0.01);
	k.tube(D, 0.88, 0.905, 0.24, 0.05, { bore: 0.034, boreDepth: 0.02 });
	// Armação: ponte de cima, fundo e suporte do tambor
	k.side(S, [[-0.24, 0.29], [0.3, 0.29], [0.3, 0.345], [-0.2, 0.345], [-0.24, 0.31]], 0.17, { bevel: 0.025 });
	k.side(S, [[-0.26, -0.03], [-0.04, -0.03], [-0.04, 0.32], [-0.22, 0.32], [-0.26, 0.26]], 0.18, { bevel: 0.03 });
	k.side(S, [[-0.1, -0.06], [0.3, -0.06], [0.3, 0.0], [-0.1, 0.0]], 0.17, { bevel: 0.02 });
	k.side(S, [[0.26, -0.05], [0.32, -0.05], [0.32, 0.3], [0.26, 0.3]], 0.16, { bevel: 0.02 });
	// Guarda-mato e gatilho
	k.side(S, [[-0.06, -0.05], [0.24, -0.05], [0.24, -0.16], [0.18, -0.21], [0.02, -0.21], [-0.06, -0.15]], 0.07, {
		bevel: 0,
		hole: [[-0.02, -0.06], [0.205, -0.06], [0.205, -0.145], [0.17, -0.178], [0.03, -0.178], [-0.02, -0.135]],
	});
	k.side(D, [[0.05, -0.06], [0.1, -0.06], [0.09, -0.11], [0.11, -0.16], [0.08, -0.16], [0.045, -0.11]], 0.05, { bevel: 0 });
	// Punho curvo de madeira
	k.side(W, [[-0.05, -0.02], [-0.26, 0.04], [-0.3, -0.06], [-0.4, -0.3], [-0.42, -0.44], [-0.32, -0.5], [-0.18, -0.46], [-0.14, -0.3], [-0.06, -0.14]], 0.18, { bevel: 0.055 });
	k.both(M, [[-0.21, -0.2], [-0.17, -0.2], [-0.17, -0.24], [-0.21, -0.24]], 0.088, 0.008);
	// Cão
	k.side(D, [[-0.22, 0.2], [-0.3, 0.22], [-0.36, 0.34], [-0.3, 0.37], [-0.24, 0.3]], 0.06, { bevel: 0.012 });

	const cylinder = m.piece("Cylinder");
	cylinder.tube(M, -0.04, 0.26, 0.15, 0.178, { sides: 6, phase: Math.PI / 6 });
	for (let index = 0; index < 6; index++) {
		const angle = (index * Math.PI) / 3;
		const [y, z] = [0.15 + 0.15 * Math.sin(angle), 0.15 * Math.cos(angle)];
		cylinder.tube(D, 0.05, 0.262, y, 0.04, { z, sides: 6 });
	}
	cylinder.tube(D, -0.045, 0.265, 0.15, 0.04, { sides: 6 });
	m.meta.previewScale = 300;
	return m;
};
