// Caixa médica: verde-oliva, com faixas escuras e um "+" branco (nunca uma cruz vermelha, que é um
// emblema protegido).
const crate = require("../lib/crate");

module.exports = (Model, C) => {
	const m = new Model("MedKit");
	const k = m.piece("Body");
	crate.hull(k, { body: C.olive, lid: "#7c8b56", trim: C.oliveDark, metal: C.steel });
	const [a, b] = [0.075, 0.24];
	crate.emblem(k, C.white, [[-a, -b], [a, -b], [a, -a], [b, -a], [b, a], [a, a], [a, b], [-a, b], [-a, a], [-b, a], [-b, -a], [-a, -a]]);
	m.meta.previewScale = 170;
	m.meta.icon = { yaw: 55, pitch: 28 };
	return m;
};
