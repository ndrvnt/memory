package ui;

// Cover the viewport without stretching the original artwork.
class Background extends h2d.Bitmap {
	public function new(?parent:h2d.Object) {
		super(hxd.Res.background.toTile(), parent);
	}

	public function resize(width:Float, height:Float):Void {
		var factor = Math.max(width / tile.width, height / tile.height);
		setScale(factor);
		x = (width - tile.width * factor) / 2;
		y = (height - tile.height * factor) / 2;
	}
}
