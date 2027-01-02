// Martelo de construção: cabo de madeira com a pega escura e cabeça de metal, com a face de bater
// para a frente (+x) e a cunha para trás. Fica no referencial do cabo, com a origem no centro dele.
module.exports = (Model, C) => {
	const m = new Model("Hammer");
	const k = m.piece("Body");
	k.lathe(C.wood, [[-0.3, 0.075], [0.6, 0.075]], { axis: "y", sides: 6 });
	k.lathe(C.dark, [[-0.65, 0.07], [-0.62, 0.095], [-0.28, 0.095], [-0.25, 0.07]], { axis: "y", sides: 6 });
	k.side(C.steel, [
		[-0.425, 0.68], [-0.2, 0.52], [0.2, 0.52], [0.26, 0.56], [0.36, 0.56], [0.36, 0.86], [0.26, 0.86], [0.2, 0.9], [-0.2, 0.9], [-0.425, 0.76],
	], 0.36, { bevel: 0.05 });
	k.box(C.silver, [0.39, 0.71, 0], [0.07, 0.34, 0.4], { bevel: 0.03 });
	k.both(C.dark, [[-0.1, 0.6], [0.1, 0.6], [0.1, 0.82], [-0.1, 0.82]], 0.175, 0.014);
	m.meta.previewScale = 260;
	m.meta.icon = { yaw: 20, pitch: 12, roll: -30 };
	return m;
};
