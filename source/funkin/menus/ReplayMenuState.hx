package funkin.menus;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import haxe.Json;
import haxe.io.Path;
import funkin.game.PlayState;
import funkin.game.ReplaySystem;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

class ReplayMenuState extends MusicBeatState {
	var files:Array<String> = [];
	var selected:Int = 0;
	var listText:FlxText;
	var titleText:FlxText;

	override function create():Void {
		super.create();
		#if sys
		if (!FileSystem.exists("replays")) FileSystem.createDirectory("replays");
		files = [for (name in FileSystem.readDirectory("replays")) if (Path.extension(name).toLowerCase() == "json") Path.join(["replays", name])];
		files.sort((a, b) -> a > b ? -1 : a < b ? 1 : 0);
		#end

		titleText = new FlxText(0, 60, FlxG.width, "Replays  -  UP/DOWN: Select   ENTER: Play   ESC: Back");
		titleText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, CENTER);
		add(titleText);
		listText = new FlxText(FlxG.width * 0.15, 140, FlxG.width * 0.7, "");
		listText.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.WHITE, CENTER);
		add(listText);
		updateList();
	}

	override function update(elapsed:Float):Void {
		super.update(elapsed);
		if (controls.BACK) {
			FlxG.switchState(new FreeplayState());
			return;
		}
		if (files.length == 0) return;
		if (controls.UP_P) selected = FlxMath.wrap(selected - 1, 0, files.length - 1);
		if (controls.DOWN_P) selected = FlxMath.wrap(selected + 1, 0, files.length - 1);
		if (controls.UP_P || controls.DOWN_P) updateList();
		if (controls.ACCEPT) playSelected();
	}

	function updateList():Void {
		if (files.length == 0) {
			listText.text = "No replays found in replays/";
			return;
		}
		listText.text = [for (i => file in files) '${i == selected ? "> " : "  "}${Path.withoutDirectory(file)}'].join("\n");
	}

	function playSelected():Void {
		#if sys
		var json = File.getContent(files[selected]);
		var data:Dynamic = Json.parse(json);
		if (data.song == null || data.difficulty == null || data.inputs == null || data.seed == null)
			throw 'Replay file is missing required fields: ${files[selected]}';
		ReplaySystem.queuePlayback(json);
		PlayState.loadSong(Std.string(data.song), Std.string(data.difficulty), data.variation);
		FlxG.switchState(new PlayState());
		#end
	}
}
