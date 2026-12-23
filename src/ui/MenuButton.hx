package ui;

class MenuButton extends h2d.Object {
	public static inline var WIDTH:Int = 378;
	public static inline var HEIGHT:Int = 82;
	var background:h2d.Graphics;

	public function new(label:String, action:Void->Void, ?parent:h2d.Object) {
		super(parent);
		background = new h2d.Graphics(this);
		drawBackground(false);

		var text = new h2d.Text(hxd.Res.fonts.andrea.toFont(), this);
		text.text = label;
		// Recolor the black bitmap glyphs while preserving their transparency.
		text.textColor = 0;
		text.addShader(new h3d.shader.ColorAdd(0x87CEFA));
		text.setScale(Math.min(290 / text.textWidth, 54 / text.textHeight));
		text.x = (WIDTH - text.textWidth * text.scaleX) / 2;
		text.y = (HEIGHT - text.textHeight * text.scaleY) / 2;

		var hit = new h2d.Interactive(WIDTH, HEIGHT, this);
		hit.onOver = function(_) drawBackground(true);
		hit.onOut = function(_) drawBackground(false);
		hit.onClick = function(_) action();
	}

	function drawBackground(hover:Bool):Void {
		background.clear();
		background.beginFill(0x081725, 0.3);
		background.drawRoundedRect(0, 5, WIDTH, HEIGHT, 18);
		background.endFill();
		background.lineStyle(2, 0x87CEFA, hover ? 1 : 0.7);
		background.beginFill(hover ? 0x244D70 : 0x17334D);
		background.drawRoundedRect(0, 0, WIDTH, HEIGHT, 18);
		background.endFill();
	}
}
