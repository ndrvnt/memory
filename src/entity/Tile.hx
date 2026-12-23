package entity;

import util.Myevent;
import mappa.Mappa;
import h2d.Object;

@:publicFields
class Tile extends h2d.Object {
	var tipo:Int = -1;
	var column:Int;
	var row:Int;
	var sprite:h2d.Bitmap;
	var cover:h2d.Bitmap;
	var mappa:Mappa;
	var scoprire:Int = 0;
	var padre:Mappa;

	public function new(tipo:Int, X:Int, Y:Int, padre:Mappa) {
		super();
		this.tipo = tipo;
		this.column = Std.int(X / 150);
		this.row = Std.int(Y / 150);
		this.padre = padre;
		this.cover = new h2d.Bitmap(hxd.Res.cover.toTile());
		this.sprite = this.getSprite();
		this.addChild(this.sprite);

		this.addChild(this.cover);
		this.x = X;
		this.y = Y;
		this.mappa = Mappa.instance;
		this.cover.alpha = 1;
		var interaction = new h2d.Interactive(150, 150, sprite);
		interaction.onClick = function(event:hxd.Event) {
			Myevent.instance.emit('SELEZIONA', this);
		}
	}

	public function rivelare() {
		this.cover.alpha = 0;
	}

	public function coprire() {
		this.cover.alpha = 1;
	}

	public function update(dt:Float) {}

	private function getSprite():h2d.Bitmap {
		var sprite:h2d.Bitmap;
		switch (this.tipo) {
			case 0:
				sprite = new h2d.Bitmap(hxd.Res.space.toTile());
			case 1:
				sprite = new h2d.Bitmap(hxd.Res.haxe.toTile());
			case 2:
				sprite = new h2d.Bitmap(hxd.Res.georgia.toTile());
			case 3:
				sprite = new h2d.Bitmap(hxd.Res.russia.toTile());
			case 4:
				sprite = new h2d.Bitmap(hxd.Res.node.toTile());
			case 5:
				sprite = new h2d.Bitmap(hxd.Res.gdr.toTile());
			case 6:
				sprite = new h2d.Bitmap(hxd.Res.birra.toTile());
			case 7:
				sprite = new h2d.Bitmap(hxd.Res.angular.toTile());
			case 8:
				sprite = new h2d.Bitmap(hxd.Res.heaps.toTile());
			case 9:
				sprite = new h2d.Bitmap(hxd.Res.bau.toTile());
			case 10:
				sprite = new h2d.Bitmap(hxd.Res.bear.toTile());
			case 11:
				sprite = new h2d.Bitmap(hxd.Res.unipi.toTile());
			case 12:
				sprite = new h2d.Bitmap(hxd.Res.ba.toTile());
			case 13:
				sprite = new h2d.Bitmap(hxd.Res.italia.toTile());
			case 14:
				sprite = new h2d.Bitmap(hxd.Res.vue.toTile());
			case _:
				sprite = new h2d.Bitmap(hxd.Res.bau.toTile());
		}
		return sprite;
	}

	public function elimina() {
		this.removeChildren();
		this.cover = null;
		this.sprite = null;
		this.tipo = -1;
		this.padre.eliminaFiglio(this);
	}

	public function nascondi() {
		this.visible = false;
		this.cover.alpha = 0.3;
		this.sprite.alpha = 1;
	}

	public function cambio(tipo:Int) {
		trace(this.tipo, "CAMBIO", tipo);
		this.tipo = tipo;
		this.sprite.tile = this.getSprite().tile;
	}

	public function rimetti() {
		this.visible = true;
	}
}
