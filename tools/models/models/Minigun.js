// Minigun: caixa grande, motor atrás, caixa de munição verde e o feixe de seis canos, que é a peça
// "Barrels" e gira em torno de y = 0,12. Tons alternados nos canos deixam o giro visível.
module.exports = (Model, C) => {
	const m = new Model("Minigun");
	const k = m.piece("Body");
	const [G, D, L, O, OD] = [C.gun, C.dark, C.light, C.olive, C.oliveDark];
	k.side(G, [[-0.15, -0.06], [0.55, -0.06], [0.55, 0.3], [-0.08, 0.3], [-0.15, 0.23]], 0.34, { bevel: 0.05 });
	k.both(D, [[0.0, 0.04], [0.4, 0.04], [0.4, 0.2], [0.02, 0.2]], 0.165);
	k.both(C.yellow, [[0.06, 0.09], [0.34, 0.09], [0.34, 0.15], [0.06, 0.15]], 0.17, 0.012);
	// Motor e tampa de trás
	k.lathe(D, [[-0.5, 0.1], [-0.46, 0.14], [-0.14, 0.14]], { axis: "x", at: [0.12, 0] });
	k.lathe(L, [[-0.54, 0.09], [-0.5, 0.16], [-0.46, 0.16], [-0.46, 0.1]], { axis: "x", at: [0.12, 0] });
	// Carcaça do feixe
	k.lathe(D, [[0.53, 0.18], [0.57, 0.225], [0.8, 0.225], [0.84, 0.18]], { axis: "x", at: [0.12, 0], sides: 10 });
	// Empunhadura, gatilho e caixa de munição
	k.side(D, [[-0.06, -0.04], [-0.28, -0.04], [-0.31, -0.18], [-0.4, -0.46], [-0.36, -0.52], [-0.21, -0.52], [-0.17, -0.46], [-0.1, -0.22]], 0.22, { bevel: 0.05 });
	k.side(L, [[-0.05, -0.06], [0.0, -0.06], [-0.01, -0.12], [0.01, -0.17], [-0.02, -0.17], [-0.05, -0.12]], 0.05, { bevel: 0 });
	k.side(O, [[0.13, -0.05], [0.59, -0.05], [0.59, -0.43], [0.55, -0.47], [0.17, -0.47], [0.13, -0.43]], 0.36, { bevel: 0.04 });
	k.both(OD, [[0.19, -0.14], [0.53, -0.14], [0.53, -0.38], [0.19, -0.38]], 0.175, 0.012);
	k.side(OD, [[0.11, -0.02], [0.61, -0.02], [0.61, -0.08], [0.11, -0.08]], 0.38, { bevel: 0.015 });
	// Alça de transporte
	k.side(L, [[0.38, 0.29], [0.46, 0.29], [0.46, 0.5], [0.5, 0.5], [0.5, 0.56], [0.0, 0.56], [-0.04, 0.52], [0.0, 0.5], [0.38, 0.5]], 0.08, { bevel: 0.015 });

	const barrels = m.piece("Barrels");
	for (let index = 0; index < 6; index++) {
		const angle = (index * Math.PI) / 3 + Math.PI / 6;
		const [y, z] = [0.12 + 0.14 * Math.sin(angle), 0.14 * Math.cos(angle)];
		barrels.tube(index % 2 === 0 ? C.steel : G, 0.8, 2.05, y, 0.05, { z, sides: 6, bore: 0.028, boreDepth: 0.03 });
	}
	barrels.lathe(D, [[1.74, 0.205], [1.76, 0.22], [1.84, 0.22], [1.86, 0.205]], { axis: "x", at: [0.12, 0], sides: 12 });
	barrels.lathe(D, [[1.2, 0.205], [1.22, 0.215], [1.28, 0.215], [1.3, 0.205]], { axis: "x", at: [0.12, 0], sides: 12 });
	barrels.tube(D, 0.8, 2.0, 0.12, 0.06, { sides: 6 });
	m.meta.previewScale = 130;
	return m;
};
