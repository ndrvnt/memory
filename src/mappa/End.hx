package mappa;

import util.Myevent.MyeventBTN;

class End extends h2d.Object {
	private var sprite:ui.Background;
	private var tf:h2d.Text;
	private var restart:ui.MenuButton;
	private var menu:ui.MenuButton;

	public function new() {
		super();
	}

	public function resize(width:Float, height:Float):Void {
		sprite.resize(width, height);
		var margin = Math.min(24.0, Math.min(width, height) * 0.04);
		var availableWidth = Math.max(1, width - margin * 2);
		var availableHeight = Math.max(1, height - margin * 2);
		tf.setScale(Math.min(0.65, availableWidth / tf.textWidth));
		restart.setScale(Math.min(1.0, availableWidth / ui.MenuButton.WIDTH));
		menu.setScale(restart.scaleX);
		var gap = 32.0;
		var buttonGap = 20.0;
		var totalHeight = tf.textHeight * tf.scaleY + gap + 2 * (ui.MenuButton.HEIGHT + 6) * restart.scaleY + buttonGap;
		if (totalHeight > availableHeight) {
			var factor = availableHeight / totalHeight;
			tf.setScale(tf.scaleX * factor);
			restart.setScale(restart.scaleX * factor);
			menu.setScale(restart.scaleX);
			gap *= factor;
			buttonGap *= factor;
			totalHeight *= factor;
		}
		tf.x = (width - tf.textWidth * tf.scaleX) / 2;
		tf.y = (height - totalHeight) / 2;
		restart.x = (width - ui.MenuButton.WIDTH * restart.scaleX) / 2;
		restart.y = tf.y + tf.textHeight * tf.scaleY + gap;
		menu.x = restart.x;
		menu.y = restart.y + (ui.MenuButton.HEIGHT + 6) * restart.scaleY + buttonGap;
	}

	public function setMessage(message:String):Void {
		tf.text = message;
	}

	public function init() {
		sprite = new ui.Background(this);
		tf = new h2d.Text(hxd.Res.fonts.andrea.toFont(), this);
		tf.textColor = 0;
		tf.addShader(new h3d.shader.ColorAdd(0x87CEFA));
		tf.text = "Hai trovato tutte le coppie!";
		tf.textAlign = MultilineCenter;
		restart = new ui.MenuButton("Ricomincia", function() {
			MyeventBTN.instance.emit('RESTART');
		}, this);
		menu = new ui.MenuButton("Menu iniziale", function() {
			MyeventBTN.instance.emit('MENU');
		}, this);
	}
}
