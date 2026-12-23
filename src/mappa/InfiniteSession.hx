package mappa;

class InfiniteSession {
	public static inline var MAX_TIME:Float = 50;
	public var remaining(default, null):Float = MAX_TIME;
	public var score(default, null):Int = 0;
	public var finished(get, never):Bool;
	inline function get_finished():Bool return remaining <= 0;

	public function new() {}

	public function tick(dt:Float):Void {
		remaining = Math.max(0, remaining - Math.max(0, dt));
	}

	public function resolve(correct:Bool):Void {
		if (finished) return;
		if (correct) score++;
		remaining = Math.max(0, Math.min(MAX_TIME, remaining + (correct ? 7 : -5)));
	}
}
