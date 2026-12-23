package mappa;

import haxe.Timer;
import util.Myevent;
import entity.Tile;

// ogni selezione cambio di array
// array di tile scoperte e array ti tile non scoperte
// quando tiro fuori una coppiadi tile ne aggiungo due in non scoperte e ne faccio lo shaffle
// e poi ridisegno, ta controllare e vedere se ha senso scriverne un articolino
@:publicFields
class Infinito extends Mappa {
	var conosciuti:Array<Tile>;
	var nuovi:Array<Tile>;
	var session:InfiniteSession;
	var hud:h2d.Object;
	var scoreText:h2d.Text;
	var timeText:h2d.Text;
	var track:h2d.Bitmap;
	var fill:h2d.Bitmap;
	var pending:Float = -1;
	var generation:Int = 0;
	var ended:Bool = false;

	public static final instance:Infinito = new Infinito();

	override private function new() {
		super();
		this.wrapper = new h2d.Object();
		this.conosciuti = new Array<Tile>();
		this.nuovi = new Array<Tile>();
	}

	// qui devo generare la prima mappa
	override public function generaTabella():h2d.Object {
		Myevent.instance.on('SELEZIONA', this.selezionatiInf);
		generation++;
		session = new InfiniteSession();
		pending = -1;
		ended = false;
		selezionatoUno = null;
		selezionatoDue = null;
		this.wrapper.removeChildren();
		this.conosciuti = [];
		this.nuovi = [];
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
				this.nuovi.push(tmp);
				this.wrapper.addChild(tmp);
			}
		}
		this.controllaCoppie();
		hud = new h2d.Object(wrapper);
		var panel = new h2d.Bitmap(h2d.Tile.fromColor(0x152536, 900, 88), hud);
		panel.alpha = 0.94;
		scoreText = new h2d.Text(hxd.Res.fonts.andrea.toFont(), hud);
		scoreText.textColor = 0;
		scoreText.addShader(new h3d.shader.ColorAdd(0x87CEFA));
		scoreText.x = 24;
		scoreText.y = 14;
		timeText = new h2d.Text(hxd.Res.fonts.andrea.toFont(), hud);
		timeText.textColor = 0;
		timeText.addShader(new h3d.shader.ColorAdd(0x87CEFA));
		timeText.y = 14;
		track = new h2d.Bitmap(h2d.Tile.fromColor(0x34495E, 852, 14), hud);
		track.x = 24;
		track.y = 54;
		fill = new h2d.Bitmap(h2d.Tile.fromColor(0x52D6AD, 852, 14), hud);
		fill.x = track.x;
		fill.y = track.y;
		refreshHud();
		return this.wrapper;
	}

	override public function topInset(height:Float):Float {
		return 88 * Math.min(1.0, height / 600);
	}

	override public function resize(width:Float, height:Float):Void {
		super.resize(width, height);
		if (hud == null) return;
		hud.scaleX = width / 900;
		hud.scaleY = topInset(height) / 88;
	}

	function refreshHud():Void {
		scoreText.text = "Punteggio: " + session.score;
		timeText.text = "Tempo: " + Math.ceil(session.remaining) + " s";
		// Fit both labels above the time bar, including longer score values.
		var textScale = Math.min(28 / scoreText.textHeight, 28 / timeText.textHeight);
		textScale = Math.min(textScale, 300 / Math.max(scoreText.textWidth, timeText.textWidth));
		scoreText.setScale(textScale);
		timeText.setScale(textScale);
		timeText.x = 670 - timeText.textWidth * timeText.scaleX;
		// The left edge stays fixed while the right edge retreats.
		fill.scaleX = session.remaining / InfiniteSession.MAX_TIME;
	}

	override public function update(dt:Float):Void {
		if (session == null || ended) return;
		session.tick(dt);
		if (!session.finished && pending >= 0) {
			pending -= dt;
			if (pending <= 0) {
				pending = -1;
				controllo();
			}
		}
		refreshHud();
		if (session.finished) {
			ended = true;
			util.Myevent.MyeventBTN.instance.emit("END");
		}
	}

	public function finalScore():Int return session == null ? 0 : session.score;

	override public function stop():Void {
		super.stop();
		ended = true;
		pending = -1;
		generation++;
	}

	// Ogni tipo da 0 a 13 deve comparire esattamente due volte.
	public function controllaCoppie():Void {
		var conteggi:Array<Int> = [for (i in 0...14) 0];
		var eccedenti:Array<Tile> = [];
		for (i in 0...this.wrapper.numChildren) {
			var figlio = this.wrapper.getChildAt(i);
			if (!Std.isOfType(figlio, Tile)) {
				continue;
			}
			var cella:Tile = cast figlio;
			if (cella.tipo < 0 || cella.tipo >= conteggi.length) {
				eccedenti.push(cella);
			} else if (conteggi[cella.tipo] < 2) {
				conteggi[cella.tipo]++;
			} else {
				eccedenti.push(cella);
			}
		}
		for (tipo in 0...conteggi.length) {
			while (conteggi[tipo] < 2 && eccedenti.length > 0) {
				var cella = eccedenti.pop();
				cella.cambio(tipo);
				conteggi[tipo]++;
			}
		}
	}

	public function selezionatiInf(tile:Tile) {
		if (session == null || session.finished || ended || pending >= 0 || !tile.visible || tile.padre != this) return;
		if (this.selezionatoUno == null) {
			this.selezionatoUno = tile;

			var ind = this.nuovi.indexOf(tile);
			if (ind > -1) {
				this.conosciuti.push(this.nuovi.splice(ind, 1)[0]);
			}

			tile.rivelare();
			return;
		}
		if (this.selezionatoUno == tile) {
			return;
		}
		if (this.selezionatoDue == null) {
			this.selezionatoDue = tile;
			var ind = this.nuovi.indexOf(tile);
			if (ind > -1) {
				this.conosciuti.push(this.nuovi.splice(ind, 1)[0]);
			}
			this.selezionatoDue.rivelare();
		}

		if (this.selezionatoUno != null) {
			if (this.selezionatoDue != null) {
				pending = 0.5;
			}
		}
	}

	override private function controllo() {
		if (ended || session.finished) return;
		if (this.selezionatoUno != null) {
			if (this.selezionatoDue != null) {
				// ho le tile selezionate
				if (this.selezionatoDue.tipo == this.selezionatoUno.tipo) {
					session.resolve(true);
					refreshHud();
					// le devo aliminare

					this.selezionatoDue.nascondi();
					this.selezionatoUno.nascondi();

					if (this.nuovi.length > 2) {
						var ind1 = Random.int(0, this.nuovi.length - 1);
						var tipo1 = this.nuovi[ind1].tipo;
						var tipo2 = this.selezionatoUno.tipo;

						this.nuovi[ind1].cambio(tipo2);
						this.selezionatoUno.cambio(tipo1);

						var ind2 = Random.int(0, this.nuovi.length - 1);

						tipo1 = this.nuovi[ind2].tipo;
						tipo2 = this.selezionatoDue.tipo;

						this.nuovi[ind2].cambio(tipo2);
						this.selezionatoDue.cambio(tipo1);

						this.nuovi.push(this.conosciuti.splice(this.conosciuti.indexOf(this.selezionatoUno), 1)[0]);
						this.nuovi.push(this.conosciuti.splice(this.conosciuti.indexOf(this.selezionatoDue), 1)[0]);
						this.controllaCoppie();
					}
					var first = selezionatoUno;
					var second = selezionatoDue;
					var currentGeneration = generation;
					Timer.delay(function() {
						if (currentGeneration != generation || ended) return;
						first.rimetti();
						second.rimetti();
					}, 1000);

					this.selezionatoDue = null;
					this.selezionatoUno = null;
					// this.controllofine();
				} else {
					session.resolve(false);
					refreshHud();
					this.selezionatoDue.coprire();
					this.selezionatoUno.coprire();
					this.selezionatoDue = null;
					this.selezionatoUno = null;
				}
			}
		}
	}
}
