// Caixa de Terra: caixote aberto de tábuas, com um monte de terra saindo por cima.
const crate = require("../lib/crate");

module.exports = (Model, C) => {
	const m = new Model("DirtBox");
	const k = m.piece("Body");
	crate.hull(k, { body: C.dirtLight, trim: C.dirtDark, metal: C.steel }, { open: true });
	for (const y of [0.22, 0.44]) {
		for (const x of [-0.505, 0.505]) k.box(C.dirtDark, [x, y, 0], [0.012, 0.03, 0.72], { bevel: 0 });
	}
	// Monte de terra, em três camadas desencontradas
	k.top(C.dirt, [[-0.46, -0.72], [0.46, -0.72], [0.46, 0.72], [-0.46, 0.72]], 0.6, 0.72, { bevel: 0.04 });
	k.top(C.dirt, [[-0.38, -0.56], [0.3, -0.62], [0.4, 0.1], [0.34, 0.6], [-0.3, 0.56], [-0.42, 0.0]], 0.7, 0.79, { bevel: 0.05 });
	k.top(C.dirtDark, [[-0.24, -0.36], [0.16, -0.42], [0.26, -0.02], [0.12, 0.3], [-0.2, 0.24]], 0.77, 0.84, { bevel: 0.05 });
	k.box(C.dirtLight, [0.22, 0.79, 0.42], [0.14, 0.08, 0.16], { bevel: 0.03, rot: { axis: "y", deg: 25, at: [0.22, 0.79, 0.42] } });
	k.box(C.steel, [-0.24, 0.77, -0.52], [0.1, 0.07, 0.12], { bevel: 0.025, rot: { axis: "y", deg: -20, at: [-0.24, 0.77, -0.52] } });
	k.box(C.dirtDark, [0.3, 0.77, -0.3], [0.1, 0.06, 0.1], { bevel: 0.025 });
	m.meta.previewScale = 170;
	m.meta.icon = { yaw: 55, pitch: 28 };
	return m;
};
