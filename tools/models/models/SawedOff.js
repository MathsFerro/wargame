// Escopeta de cano serrado: dois canos curtos lado a lado, caixa de metal e punho curvo de
// madeira, sem coronha. Os canos, a nervura e o guarda-mão são a peça "Barrels", que dobra para
// baixo na recarga. A massa e as abas da alça continuam em Parts.
module.exports = (Model, C) => {
	const m = new Model("SawedOff");
	const [G, D, L, W, S] = [C.gun, C.dark, C.light, C.wood, C.steel];
	const k = m.piece("Body");
	k.side(G, [[-0.18, -0.03], [0.2, -0.03], [0.2, 0.23], [-0.1, 0.23], [-0.18, 0.15]], 0.26, { bevel: 0.045 });
	k.both(L, [[-0.1, 0.02], [0.12, 0.02], [0.12, 0.14], [-0.06, 0.14]], 0.125, 0.014);
	k.both(D, [[-0.04, 0.06], [0.06, 0.06], [0.06, 0.1], [-0.04, 0.1]], 0.135, 0.008);
	// Punho curvo
	k.side(W, [[-0.08, -0.02], [-0.18, 0.13], [-0.3, 0.06], [-0.42, -0.18], [-0.44, -0.36], [-0.34, -0.42], [-0.22, -0.38], [-0.18, -0.2]], 0.2, { bevel: 0.06 });
	k.side(D, [[-0.45, -0.34], [-0.21, -0.37], [-0.2, -0.42], [-0.46, -0.4]], 0.19, { bevel: 0.02 });
	// Guarda-mato, dois gatilhos e dois cães
	k.side(D, [[-0.1, -0.02], [0.16, -0.02], [0.16, -0.12], [0.11, -0.16], [-0.04, -0.16], [-0.1, -0.12]], 0.07, {
		bevel: 0,
		hole: [[-0.065, -0.03], [0.13, -0.03], [0.13, -0.105], [0.1, -0.13], [-0.03, -0.13], [-0.065, -0.105]],
	});
	for (const x of [-0.02, 0.05]) k.side(L, [[x, -0.03], [x + 0.035, -0.03], [x + 0.045, -0.1], [x + 0.02, -0.1]], 0.04, { bevel: 0 });
	for (const z of [-0.07, 0.07]) k.side(D, [[-0.1, 0.22], [-0.16, 0.24], [-0.2, 0.33], [-0.15, 0.35], [-0.11, 0.28]], 0.05, { bevel: 0.01, z });

	const barrels = m.piece("Barrels");
	for (const z of [-0.077, 0.077]) {
		barrels.tube(S, 0.18, 1.1, 0.15, 0.08, { z, bore: 0.055, boreDepth: 0.06 });
	}
	barrels.side(D, [[0.2, 0.2], [1.08, 0.2], [1.08, 0.245], [0.2, 0.245]], 0.05, { bevel: 0.008 });
	barrels.side(W, [[0.27, -0.04], [0.68, -0.04], [0.73, 0.0], [0.73, 0.09], [0.27, 0.09]], 0.27, { bevel: 0.055 });
	for (const x of [0.36, 0.46, 0.56]) barrels.both(C.woodDark, [[x, -0.01], [x + 0.035, -0.01], [x + 0.06, 0.06], [x + 0.025, 0.06]], 0.13, 0.016);
	barrels.side(D, [[0.18, 0.04], [0.28, 0.04], [0.28, 0.24], [0.18, 0.24]], 0.3, { bevel: 0.03 });
	m.meta.previewScale = 270;
	return m;
};
