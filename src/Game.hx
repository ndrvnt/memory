import mappa.End;
import util.Myevent.MyeventBTN;
import mappa.Title;
import mappa.Mappa;
import mappa.Infinito;

@:publicFields
class Game extends hxd.App {
	var titleScene:h2d.Scene;
	var mainscene:h2d.Scene;
	var endscene:h2d.Scene;
	var mappa:Mappa;
	var minfinito:Infinito;
	var mappaAttiva:Mappa;
	var title:Title;
	var fine:End;
	var menuButton:ui.MenuButton;
	var playing:Bool = false;

	override function init() {
		super.init();
		this.titleScene = new h2d.Scene();
		this.title = new Title();

		this.endscene = new h2d.Scene();
		this.fine = new End();

		this.mainscene = new h2d.Scene();

		this.minfinito = Infinito.instance;
		this.mappa = Mappa.instance;

		this.title.init();
		this.titleScene.addChild(this.title);
		this.mainscene.addChild(this.mappa.generaTabella());

		this.fine.init();
		this.endscene.addChild(this.fine);
		menuButton = new ui.MenuButton("Menu iniziale", this.tornaAlMenu);

		setScene(this.titleScene);
		onResize();
		MyeventBTN.instance.on("START", this.iniziaGioco);
		MyeventBTN.instance.on("INFINITO", this.iniziaGiocoInfinito);
		MyeventBTN.instance.on("RESTART", this.ricominciaGioco);
		MyeventBTN.instance.on("MENU", this.tornaAlMenu);
		MyeventBTN.instance.on("END", this.fineGioco);
	}

	public function iniziaGioco():Void {
		mappaAttiva = mappa;
		playing = true;
		this.mainscene.removeChildren();
		this.mainscene.addChild(this.mappa.generaTabella());
		this.mainscene.addChild(menuButton);
		setScene(this.mainscene);
		onResize();
	}

	public function iniziaGiocoInfinito():Void {
		mappaAttiva = minfinito;
		playing = true;
		this.mainscene.removeChildren();
		this.mainscene.addChild(this.minfinito.generaTabella());
		this.mainscene.addChild(menuButton);
		setScene(this.mainscene);
		onResize();
	}

	public function tornaAlMenu():Void {
		playing = false;
		if (mappaAttiva != null) mappaAttiva.stop();
		mappaAttiva = null;
		setScene(this.titleScene);
		onResize();
	}

	public function ricominciaGioco():Void {
		if (Std.isOfType(mappaAttiva, Infinito)) {
			iniziaGiocoInfinito();
		} else {
			iniziaGioco();
		}
	}

	public function fineGioco():Void {
		playing = false;
		if (Std.isOfType(mappaAttiva, Infinito)) {
			var infinite:Infinito = cast mappaAttiva;
			fine.setMessage("Tempo scaduto!\nPunteggio: " + infinite.finalScore());
		} else {
			fine.setMessage("Hai trovato tutte le coppie!");
		}
		setScene(this.endscene);
		onResize();
	}

	override function onResize() {
		super.onResize();
		if (title == null || mappa == null || fine == null)
			return;
		title.resize(engine.width, engine.height);
		mappa.resize(engine.width, engine.height);
		minfinito.resize(engine.width, engine.height);
		fine.resize(engine.width, engine.height);
		var headerScale = Math.min(1.0, engine.height / 600);
		menuButton.setScale(Math.min(0.45 * headerScale, engine.width * 0.19 / ui.MenuButton.WIDTH));
		menuButton.x = engine.width * 876 / 900 - ui.MenuButton.WIDTH * menuButton.scaleX;
		menuButton.y = 10 * headerScale;
	}

	override function update(dt:Float):Void {
		if (playing && mappaAttiva != null)
			mappaAttiva.update(dt);
	}

	private function controlloHit() {}

	public static var inst:Game;

	static function main() {
		#if js
		hxd.Res.initEmbed();
		#else
		hxd.res.Resource.LIVE_UPDATE = true;
		hxd.Res.initLocal();
		#end
		inst = new Game();
	}
}
