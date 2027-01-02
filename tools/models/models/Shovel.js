// Pá: cabo de madeira com empunhadura em D e lâmina pontuda de metal. Fica no referencial do cabo:
// a origem é o centro dele, o cabo segue o eixo y e a lâmina fica em +y, como o jogo a segura.
module.exports = (Model, C) => {
	const m = new Model("Shovel");
	const k = m.piece("Body");
	k.lathe(C.wood, [[-0.98, 0.085], [1.2, 0.085]], { axis: "y", sides: 6 });
	// Empunhadura em D
	k.front(C.dark, [[-0.09, -0.9], [0.09, -0.9], [0.25, -1.06], [0.25, -1.3], [-0.25, -1.3], [-0.25, -1.06]], -0.065, 0.065, {
		bevel: 0.02,
		hole: [[-0.07, -1.0], [0.07, -1.0], [0.15, -1.09], [0.15, -1.2], [-0.15, -1.2], [-0.15, -1.09]],
	});
	// Encaixe e lâmina
	k.lathe(C.steel, [[1.0, 0.1], [1.06, 0.125], [1.5, 0.11]], { axis: "y", sides: 6 });
	k.front(C.silver, [[-0.3, 1.25], [0.3, 1.25], [0.45, 1.42], [0.45, 1.95], [0.3, 2.2], [0, 2.35], [-0.3, 2.2], [-0.45, 1.95], [-0.45, 1.42]], -0.045, 0.045, { bevel: 0.03 });
	for (const [x0, x1] of [[0.04, 0.072], [-0.072, -0.04]]) {
		k.front(C.steel, [[-0.07, 1.4], [0.07, 1.4], [0.03, 2.12], [-0.03, 2.12]], x0, x1, { bevel: 0.012 });
	}
	m.meta.previewScale = 110;
	m.meta.icon = { yaw: 70, pitch: 10, roll: -45 };
	return m;
};
