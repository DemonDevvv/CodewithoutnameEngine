package funkin.menus;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.game.PlayState;

class SongResultsSubState extends MusicBeatSubstate {
	var game:PlayState;
	var continued:Bool = false;

	public function new(game:PlayState) {
		super();
		this.game = game;
	}

	override function create():Void {
		super.create();

		var background = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xEE101018);
		background.scrollFactor.set();
		add(background);

		var accuracy = game.accuracy;
		var accuracyText = accuracy < 0 ? "N/A" : '${CoolUtil.quantize(accuracy * 100, 100)}%';
		var rank = accuracy < 0 ? "D" : getRank(accuracy * 100);
		var meanMs = game.timingOffsetCount == 0
			? "N/A"
			: '${CoolUtil.quantize(game.totalTimingOffsetMs / game.timingOffsetCount, 100)} ms';
		var hits = game.hits;
		var judgments = [
			TU.translate("game.sickCount", [hits.get("sick") ?? 0]),
			TU.translate("game.goodCount", [hits.get("good") ?? 0]),
			TU.translate("game.badCount", [hits.get("bad") ?? 0]),
			TU.translate("game.shitCount", [hits.get("shit") ?? 0]),
			TU.translate("game.missesCount", [game.misses]),
			TU.translate("game.comboBreakCount", [game.comboBreakCount])
		].join("   ");

		var title = new FlxText(40, 38, FlxG.width - 80,
			TU.translate("game.results.title"), 34);
		title.alignment = CENTER;
		add(title);

		var summary = new FlxText(70, 105, FlxG.width - 140, [
			TU.translate("game.results.song", [PlayState.SONG.meta.displayName]),
			TU.translate("game.results.difficulty", [TU.translateDiff(PlayState.difficulty)]),
			TU.translate("game.results.score", [game.songScore]),
			TU.translate("game.results.accuracy", [accuracyText]),
			TU.translate("game.results.rank", [rank]),
			TU.translate("game.results.maxCombo", [game.maxCombo]),
			TU.translate("game.results.meanMs", [meanMs])
		].join("\n"), 22);
		summary.alignment = CENTER;
		add(summary);

		var judgmentText = new FlxText(40, FlxG.height - 135, FlxG.width - 80, judgments, 18);
		judgmentText.alignment = CENTER;
		judgmentText.color = FlxColor.CYAN;
		add(judgmentText);

		var continueText = new FlxText(40, FlxG.height - 62, FlxG.width - 80,
			TU.translate("game.results.continue"), 16);
		continueText.alignment = CENTER;
		continueText.alpha = 0.8;
		add(continueText);
	}

	override function update(elapsed:Float):Void {
		super.update(elapsed);
		if (!continued && (controls.ACCEPT || controls.BACK)) {
			continued = true;
			close();
			game.continueAfterResults();
		}
	}

	static function getRank(accuracy:Float):String {
		if (accuracy >= 99.5) return "S+";
		if (accuracy >= 95) return "S";
		if (accuracy >= 90) return "A";
		if (accuracy >= 80) return "B";
		if (accuracy >= 70) return "C";
		return "D";
	}
}
