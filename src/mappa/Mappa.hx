package mappa;

import haxe.Timer;
import util.Myevent;
import entity.Tile;

@:publicFields
class Mappa {
	var wrapper:h2d.Object;
	var background:ui.Background;
	var selezionatoUno:Tile = null;
	var selezionatoDue:Tile = null;
	var comparisonTimer:Timer;

	public static final instance:Mappa = new Mappa();

	private function new() {
		this.wrapper = new h2d.Object();
	}

	public function generaTabella():h2d.Object {
		stop();
		Myevent.instance.on('SELEZIONA', this.selezionati);
		this.wrapper.removeChildren();
		this.background = new ui.Background(this.wrapper);
		var mazzo:Array<Int> = new Array<Int>();
		for (i in 0...14) {
			mazzo.push(i);
			mazzo.push(i);
		}
		Random.shuffle(mazzo);
		Random.shuffle(mazzo);
		var indice = 0;
		for (i in 0...7) {
			for (j in 0...4) {
				var tmp:Tile = new Tile(mazzo[indice], (i * 150), (j * 150), this);
				indice++;
				this.wrapper.addChild(tmp);
			}
		}
		return this.wrapper;
	}

	public function update(dt:Float):Void {}

	public function stop():Void {
		if (comparisonTimer != null) {
			comparisonTimer.stop();
			comparisonTimer = null;
		}
		selezionatoUno = null;
		selezionatoDue = null;
	}

	public function topInset(height:Float):Float return 64 * Math.min(1.0, height / 600);

	public function resize(width:Float, height:Float):Void {
		if (background == null) return;
		background.resize(width, height);
		var padding = Math.min(32.0, Math.min(width, height) * 0.05);
		var inset = topInset(height);
		var cellSize = 150.0;
		var step = cellSize + 12;
		var boardWidth = 6 * step + cellSize;
		var boardHeight = 3 * step + cellSize;
		var factor = Math.min((width - padding * 2) / boardWidth, (height - inset - padding * 2) / boardHeight);
		var left = (width - boardWidth * factor) / 2;
		var top = inset + (height - inset - boardHeight * factor) / 2;
		for (i in 0...wrapper.numChildren) {
			var child = wrapper.getChildAt(i);
			if (!Std.isOfType(child, Tile)) continue;
			var cell:Tile = cast child;
			cell.setScale(factor);
			cell.x = left + cell.column * step * factor;
			cell.y = top + cell.row * step * factor;
		}
	}

	public function selezionati(tile:Tile) {
		if (comparisonTimer != null) return;
		trace("MAPPA");
		if (this.selezionatoUno == null) {
			this.selezionatoUno = tile;
			tile.rivelare();
			return;
		}
		if (this.selezionatoUno == tile) {
			return;
		}
		if (this.selezionatoDue == null) {
			this.selezionatoDue = tile;
			this.selezionatoDue.rivelare();
		}

		if (this.selezionatoUno != null) {
			if (this.selezionatoDue != null) {
				comparisonTimer = Timer.delay(function() {
					comparisonTimer = null;
					controllo();
				}, 1000);
			}
		}
	}

	private function controllo() {
		if (this.selezionatoUno != null) {
			if (this.selezionatoDue != null) {
				// ho le tile selezionate
				if (this.selezionatoDue.tipo == this.selezionatoUno.tipo) {
					// le devo aliminare
					this.selezionatoDue.elimina();
					this.selezionatoUno.elimina();
					this.selezionatoDue = null;
					this.selezionatoUno = null;
					this.controllofine();
				} else {
					this.selezionatoDue.coprire();
					this.selezionatoUno.coprire();
					this.selezionatoDue = null;
					this.selezionatoUno = null;
				}
			}
		}
	}

	public function eliminaFiglio(t:Tile) {
		this.wrapper.removeChild(t);
	}

	private function controllofine() {
		// alla fine deve rimanere solo lo spondo
		if (this.wrapper.numChildren == 1) {
			MyeventBTN.instance.emit("END");
		}
	}
}
