package mappa;

import util.Myevent.MyeventBTN;

class Title extends h2d.Object {
	private var sprite:ui.Background;
	private var content:h2d.Object;
	private var start:ui.MenuButton;
	private var infinito:ui.MenuButton;

	public function new() {
		super();
	}

	public function resize(width:Float, height:Float):Void {
		sprite.resize(width, height);
		var margin = Math.min(24.0, Math.min(width, height) * 0.04);
		var factor = Math.min((width - margin * 2) / 780, (height - margin * 2) / 550);
		content.setScale(factor);
		content.x = (width - 780 * factor) / 2;
		content.y = margin;
	}

	public function init() {
		sprite = new ui.Background(this);
		content = new h2d.Object(this);

		// Centered pivots keep the two enlarged cards easy to position and rotate.
		var backTile = hxd.Res.cover.toTile().clone();
		backTile.setCenterRatio(0.5, 0.5);
		var back = new h2d.Bitmap(backTile, content);
		back.setScale(1.4);
		back.rotation = Math.PI / 18;
		back.x = 185;
		back.y = 140;

		var frontTile = hxd.Res.ba.toTile().clone();
		frontTile.setCenterRatio(0.5, 0.5);
		var front = new h2d.Bitmap(frontTile, content);
		front.setScale(1.4);
		front.rotation = -Math.PI / 15;
		front.x = 125;
		front.y = 125;

		var heading = new h2d.Text(hxd.Res.fonts.andrea.toFont(), content);
		heading.text = "Memory";
		// This bitmap font has black glyphs: tinting alone cannot lighten them.
		// Keep the atlas alpha and replace its RGB with the title color.
		heading.textColor = 0x000000;
		heading.addShader(new h3d.shader.ColorAdd(0x87CEFA));
		heading.setScale(Math.min(470 / heading.textWidth, 145 / heading.textHeight));
		heading.x = 310;
		heading.y = 125 - heading.textHeight * heading.scaleY / 2;

		start = new ui.MenuButton("Classico", function() {
			MyeventBTN.instance.emit('START');
		}, content);
		start.x = (780 - ui.MenuButton.WIDTH) / 2;
		start.y = 295;
		infinito = new ui.MenuButton("Infinito", function() {
			MyeventBTN.instance.emit('INFINITO');
		}, content);
		infinito.x = (780 - ui.MenuButton.WIDTH) / 2;
		infinito.y = 405;
	}
}
