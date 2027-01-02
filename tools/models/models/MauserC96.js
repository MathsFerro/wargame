// Mauser C96: cano fino e comprido, carregador fixo em caixa à frente do gatilho e cabo de
// "vassoura" de madeira. O ferrolho é a peça "Bolt" (recua) e o clipe de balas é a peça "Clip",
// que só aparece na mão durante a recarga. A massa e as abas da alça continuam em Parts.
module.exports = (Model, C) => {
	const m = new Model("MauserC96");
	const [S, M, D, W] = [C.steel, "#6a7385", C.dark, C.woodDark];
	const k = m.piece("Body");
	// Extensão do cano e cano
	k.side(S, [[-0.2, 0.12], [0.42, 0.12], [0.42, 0.26], [0.38, 0.28], [0.08, 0.28], [0.06, 0.2], [-0.2, 0.2]], 0.16, { bevel: 0.03 });
	k.tube(S, 0.4, 0.95, 0.2, 0.05, { r1: 0.042, sides: 6, bore: 0.026 });
	k.tube(D, 0.38, 0.46, 0.2, 0.062, { sides: 6 });
	// Armação e carregador em caixa
	k.side(M, [[-0.28, 0.14], [0.2, 0.14], [0.2, -0.02], [0.02, -0.04], [-0.2, -0.04], [-0.3, 0.04]], 0.17, { bevel: 0.03 });
	k.side(M, [[0.18, 0.13], [0.42, 0.13], [0.42, -0.2], [0.38, -0.24], [0.2, -0.22], [0.18, -0.18]], 0.17, { bevel: 0.03 });
	k.both(D, [[0.22, 0.06], [0.38, 0.06], [0.38, -0.14], [0.22, -0.14]], 0.082, 0.012);
	k.both(D, [[-0.18, 0.03], [0.1, 0.03], [0.1, 0.1], [-0.18, 0.1]], 0.082, 0.012);
	// Guarda-mato redondo e gatilho
	k.side(M, [[-0.04, -0.03], [0.19, -0.03], [0.19, -0.13], [0.14, -0.17], [0.0, -0.17], [-0.05, -0.12]], 0.06, {
		bevel: 0,
		hole: [[-0.01, -0.04], [0.16, -0.04], [0.16, -0.12], [0.13, -0.142], [0.01, -0.142], [-0.015, -0.115]],
	});
	k.side(D, [[0.05, -0.04], [0.09, -0.04], [0.09, -0.11], [0.06, -0.11]], 0.045, { bevel: 0 });
	// Cabo de vassoura
	k.side(W, [[-0.06, -0.03], [-0.26, -0.01], [-0.3, -0.12], [-0.42, -0.4], [-0.4, -0.52], [-0.27, -0.56], [-0.18, -0.5], [-0.14, -0.38], [-0.08, -0.16]], 0.19, { bevel: 0.06 });
	for (const y of [-0.2, -0.28, -0.36, -0.44]) k.both(C.wood, [[-0.13, y], [-0.33, y + 0.02], [-0.345, y - 0.015], [-0.14, y - 0.035]], 0.09, 0.012);
	k.ring(S, -0.33, -0.585, 0.02, 0.045, 0.03, { sides: 8 });
	// Cão e base da alça
	k.side(D, [[-0.26, 0.14], [-0.33, 0.15], [-0.37, 0.27], [-0.32, 0.29], [-0.27, 0.22]], 0.06, { bevel: 0.012 });
	k.side(D, [[-0.12, 0.27], [0.0, 0.27], [-0.01, 0.32], [-0.11, 0.32]], 0.15, { bevel: 0.012 });

	const bolt = m.piece("Bolt");
	bolt.side(M, [[-0.28, 0.18], [0.06, 0.18], [0.06, 0.26], [-0.25, 0.26], [-0.28, 0.23]], 0.1, { bevel: 0.02 });
	for (const z of [-0.06, 0.06]) bolt.box(D, [-0.24, 0.22, z], [0.07, 0.07, 0.04], { bevel: 0.012 });

	const clip = m.piece("Clip");
	clip.box(C.brass, [0.3, 0.0, 0], [0.16, 0.16, 0.055], { bevel: 0.012 });
	clip.box(S, [0.3, -0.1, 0], [0.16, 0.04, 0.07], { bevel: 0.008 });
	clip.box(C.brass, [0.3, 0.07, 0], [0.13, 0.02, 0.05], { bevel: 0 });
	m.meta.previewScale = 300;
	return m;
};
