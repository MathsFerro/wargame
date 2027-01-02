// Granada: corpo verde em gomos, tampa de metal, alavanca e argola. A origem é o centro do corpo.
module.exports = (Model, C) => {
	const m = new Model("Grenade");
	const k = m.piece("Body");
	k.lathe(C.olive, [[-0.35, 0.13], [-0.29, 0.25], [-0.13, 0.35], [0.13, 0.35], [0.27, 0.25], [0.33, 0.15]], { axis: "y" });
	for (const y of [-0.13, 0.02, 0.17]) k.lathe(C.oliveDark, [[y - 0.02, 0.352], [y - 0.01, 0.362], [y + 0.01, 0.362], [y + 0.02, 0.352]], { axis: "y", open: true });
	k.lathe(C.steel, [[0.31, 0.16], [0.37, 0.16], [0.42, 0.11], [0.52, 0.11]], { axis: "y" });
	// Alavanca, que desce pelo lado
	k.side(C.light, [[-0.08, 0.5], [-0.08, 0.55], [0.26, 0.55], [0.4, 0.36], [0.42, 0.02], [0.37, 0.02], [0.35, 0.33], [0.24, 0.5]], 0.14, { bevel: 0.015 });
	// Argola do pino
	k.lathe(C.silver, [[-0.012, 0.055], [-0.012, 0.085], [0.012, 0.085], [0.012, 0.055], [-0.012, 0.055]], { axis: "z", at: [-0.2, 0.42], open: true });
	k.box(C.silver, [-0.1, 0.47, 0], [0.12, 0.025, 0.025], { bevel: 0 });
	m.meta.previewScale = 420;
	m.meta.icon = { yaw: 25, pitch: 12, roll: 0 };
	return m;
};
