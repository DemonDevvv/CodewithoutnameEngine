package funkin.game;

import haxe.Json;
import haxe.io.Path;
import funkin.options.Options;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

typedef ReplayInput = {
	var time:Float;
	var player:Int;
	var lane:Int;
	var down:Bool;
}

class ReplaySystem {
	public static var playback(default, null):Bool = false;
	public static var recording(default, null):Bool = false;
	public static var paused:Bool = false;
	static var pending:Dynamic;
	static var replay:Dynamic;
	static var events:Array<ReplayInput> = [];
	static var cursor:Int = 0;
	static var held:Map<String, Bool> = [];
	static var justPressed:Map<String, Bool> = [];
	static var justReleased:Map<String, Bool> = [];
	static var savedPsychInput:Bool;
	static var savedReleaseGrace:Float;
	static var savedPlaybackRate:Float;
	static var savedGhostTapping:Bool;
	static var savedPracticeMode:Bool;
	static var savedSettingsAvailable:Bool = false;

	static inline function key(player:Int, lane:Int):String
		return '$player:$lane';

	public static function queuePlayback(json:String):Void {
		var data:Dynamic = Json.parse(json);
		if (data.song == null || data.difficulty == null || data.inputs == null || data.seed == null)
			throw "Replay data is missing required fields";
		savedPsychInput = Options.psychInput;
		savedReleaseGrace = Options.releaseGraceMs;
		savedPlaybackRate = Options.playbackRate;
		savedGhostTapping = Options.ghostTapping;
		savedPracticeMode = Options.practiceMode;
		savedSettingsAvailable = true;
		Options.psychInput = data.psychInput == null ? Options.psychInput : data.psychInput;
		Options.releaseGraceMs = data.releaseGraceMs == null ? Options.releaseGraceMs : data.releaseGraceMs;
		Options.playbackRate = data.playbackRate == null ? Options.playbackRate : data.playbackRate;
		Options.ghostTapping = data.ghostTapping == null ? Options.ghostTapping : data.ghostTapping;
		Options.practiceMode = data.practiceMode == null ? Options.practiceMode : data.practiceMode;
		pending = data;
	}

	public static function beginSong(song:String, difficulty:String, variation:String):Void {
		if (pending != null) {
			replay = pending;
			pending = null;
			events = cast replay.inputs;
			events.sort((a, b) -> a.time < b.time ? -1 : a.time > b.time ? 1 : 0);
			cursor = 0;
			held = [];
			justPressed = [];
			justReleased = [];
			playback = true;
			recording = false;
			paused = false;
			FlxG.random.currentSeed = Std.int(replay.seed);
			if (PlayState.instance != null) PlayState.instance.validScore = false;
		} else if (Options.recordReplays && !Options.botplay) {
			replay = {
				version: 1,
				song: song,
				difficulty: difficulty,
				variation: variation,
				seed: FlxG.random.currentSeed,
				psychInput: Options.psychInput,
				releaseGraceMs: Options.releaseGraceMs,
				playbackRate: Options.playbackRate,
				ghostTapping: Options.ghostTapping,
				practiceMode: Options.practiceMode,
				inputs: []
			};
			events = [];
			recording = true;
			playback = false;
		}
	}

	public static function recordInput(time:Float, player:Int, lane:Int, down:Bool):Void {
		if (!recording || time < 0) return;
		events.push({time: time, player: player, lane: lane, down: down});
	}

	public static function updatePlayback(time:Float):Void {
		if (!playback || paused) return;
		justPressed = [];
		justReleased = [];
		while (cursor < events.length && events[cursor].time <= time) {
			var event = events[cursor++];
			var eventKey = key(event.player, event.lane);
			held.set(eventKey, event.down);
			if (event.down) justPressed.set(eventKey, true);
			else justReleased.set(eventKey, true);
		}
	}

	public static function getPressed(player:Int, lane:Int):Bool
		return held.exists(key(player, lane)) && held.get(key(player, lane));

	public static function getJustPressed(player:Int, lane:Int):Bool
		return justPressed.exists(key(player, lane));

	public static function getJustReleased(player:Int, lane:Int):Bool
		return justReleased.exists(key(player, lane));

	public static function seek(time:Float):Void {
		if (!playback) return;
		cursor = 0;
		held = [];
		while (cursor < events.length && events[cursor].time < time) {
			var event = events[cursor++];
			held.set(key(event.player, event.lane), event.down);
		}
		justPressed = [];
		justReleased = [];
	}

	public static function finishSong():Void {
		if (recording) {
			replay.inputs = events;
			#if sys
			if (!FileSystem.exists("replays")) FileSystem.createDirectory("replays");
			var safeSong = ~/[^A-Za-z0-9._-]/g.replace(Std.string(replay.song), "_");
			var path = Path.join(["replays", '${safeSong}-${Date.now().getTime()}.json']);
			File.saveContent(path, Json.stringify(replay, null, "\t"));
			#end
		}
		recording = false;
		playback = false;
		if (savedSettingsAvailable) {
			Options.psychInput = savedPsychInput;
			Options.releaseGraceMs = savedReleaseGrace;
			Options.playbackRate = savedPlaybackRate;
			Options.ghostTapping = savedGhostTapping;
			Options.practiceMode = savedPracticeMode;
			savedSettingsAvailable = false;
		}
		paused = false;
		pending = null;
		replay = null;
		events = [];
		cursor = 0;
		held = [];
		justPressed = [];
		justReleased = [];
	}

	public static function togglePause():Bool {
		if (!playback) return false;
		paused = !paused;
		if (FlxG.sound.music != null) {
			if (paused) FlxG.sound.music.pause();
			else FlxG.sound.music.resume();
		}
		if (PlayState.instance != null) {
			for (line in PlayState.instance.strumLines.members)
				if (line.vocals != null) {
					if (paused) line.vocals.pause();
					else line.vocals.resume();
				}
		}
		return paused;
	}
}
