// Granada de fumaça: lata cinza com uma faixa escura e outra amarela, tampa, alavanca e argola.
// A origem é o centro da lata.
module.exports = (Model, C) => {
	const m = new Model("Smoke");
	const k = m.piece("Body");
	k.lathe(C.silver, [[-0.425, 0.2], [-0.39, 0.25], [0.39, 0.25], [0.425, 0.2]], { axis: "y" });
	k.lathe(C.dark, [[0.03, 0.25], [0.045, 0.26], [0.195, 0.26], [0.21, 0.25]], { axis: "y", open: true });
	k.lathe(C.yellow, [[-0.25, 0.25], [-0.24, 0.258], [-0.18, 0.258], [-0.17, 0.25]], { axis: "y", open: true });
	k.lathe(C.dark, [[0.41, 0.13], [0.5, 0.13], [0.54, 0.08], [0.62, 0.08]], { axis: "y" });
	k.side(C.light, [[-0.06, 0.6], [-0.06, 0.65], [0.2, 0.65], [0.31, 0.5], [0.33, 0.1], [0.28, 0.1], [0.265, 0.47], [0.18, 0.6]], 0.12, { bevel: 0.015 });
	k.lathe(C.steel, [[-0.012, 0.05], [-0.012, 0.078], [0.012, 0.078], [0.012, 0.05], [-0.012, 0.05]], { axis: "z", at: [-0.17, 0.53], open: true });
	k.box(C.steel, [-0.08, 0.57, 0], [0.1, 0.025, 0.025], { bevel: 0 });
	m.meta.previewScale = 380;
	m.meta.icon = { yaw: 25, pitch: 12, roll: 0 };
	return m;
};
