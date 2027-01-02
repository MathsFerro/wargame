// Caixa de Shields: o casco das caixas em azul, com um escudo branco.
const crate = require("../lib/crate");

module.exports = (Model, C) => {
	const m = new Model("ShieldBox");
	const k = m.piece("Body");
	crate.hull(k, { body: C.blue, lid: "#3f82e6", trim: C.blueDark, metal: C.steel });
	crate.emblem(k, C.white, [[-0.2, 0.24], [0.2, 0.24], [0.2, 0.0], [0.13, -0.15], [0, -0.25], [-0.13, -0.15], [-0.2, 0.0]]);
	m.meta.previewScale = 170;
	m.meta.icon = { yaw: 55, pitch: 28 };
	return m;
};
