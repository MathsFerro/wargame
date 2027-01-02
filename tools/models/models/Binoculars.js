// Binóculo: dois tubos que alargam para a frente, lentes azuis, oculares escuras e uma ponte com a
// roda de foco. A origem é o centro da ponte, por onde ele é segurado.
module.exports = (Model, C) => {
	const m = new Model("Binoculars");
	const k = m.piece("Body");
	for (const z of [-0.27, 0.27]) {
		k.lathe(C.oliveDark, [[-0.36, 0.13], [-0.2, 0.15], [-0.08, 0.2], [0.14, 0.2], [0.22, 0.23], [0.5, 0.23]], { axis: "x", at: [0, z] });
		k.lathe(C.dark, [[-0.48, 0.1], [-0.46, 0.13], [-0.34, 0.13], [-0.34, 0.1]], { axis: "x", at: [0, z] });
		k.lathe(C.dark, [[0.46, 0.235], [0.48, 0.245], [0.56, 0.245], [0.56, 0.2], [0.54, 0.2]], { axis: "x", at: [0, z], open: true });
		k.lathe(C.lens, [[0.54, 0.2], [0.545, 0.0]], { axis: "x", at: [0, z], open: true });
		k.lathe(C.lens, [[-0.485, 0.0], [-0.48, 0.1]], { axis: "x", at: [0, z], open: true });
	}
	k.box(C.dark, [0, 0.0, 0], [0.4, 0.18, 0.3], { bevel: 0.03 });
	k.lathe(C.steel, [[-0.1, 0.06], [-0.08, 0.08], [0.08, 0.08], [0.1, 0.06]], { axis: "x", at: [0.12, 0] });
	m.meta.previewScale = 320;
	m.meta.icon = { yaw: 40, pitch: 25, roll: 0 };
	return m;
};
