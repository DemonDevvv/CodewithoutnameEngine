package funkin.game;

import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.graphics.frames.FlxFramesCollection;
import openfl.display.BitmapData;
import funkin.backend.assets.Paths;
import haxe.io.Path;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

class NoteSkinManager {
	static var framesCache:Map<String, FlxFramesCollection> = [];

	public static function list(category:String):Array<String> {
		var result:Array<String> = [""];
		var seen:Map<String, Bool> = [];
		for (file in Paths.getFolderContent('images/$category')) {
			if (Path.extension(file).toLowerCase() != "png") continue;
			var key = '$category/${Path.withoutExtension(file)}';
			var xmlPath = Paths.getPath('images/$key.xml');
			if (xmlPath == null || !Assets.exists(xmlPath)) continue;
			var id = 'asset:$key';
			if (!seen.exists(id)) {
				seen.set(id, true);
				result.push(id);
			}
		}

		#if sys
		var folder = 'skins/$category';
		if (!FileSystem.exists('skins')) FileSystem.createDirectory('skins');
		if (!FileSystem.exists(folder)) FileSystem.createDirectory(folder);
		for (file in FileSystem.readDirectory(folder)) {
			if (Path.extension(file).toLowerCase() != "png") continue;
			var base = Path.withoutExtension(file);
			var xml = Path.join([folder, '$base.xml']);
			if (!FileSystem.exists(xml)) continue;
			result.push('file:$base');
		}
		#end
		return result;
	}

	public static function loadFrames(id:String, category:String):FlxFramesCollection {
		if (id == null || id.length == 0) return null;
		var cacheKey = '$category:$id';
		if (framesCache.exists(cacheKey)) {
			var cached = framesCache.get(cacheKey);
			if (cached != null && cached.parent != null && !cached.parent.isDestroyed) return cached;
			framesCache.remove(cacheKey);
		}

		var frames:FlxFramesCollection = null;
		if (id.startsWith("asset:")) {
			var path = id.substr("asset:".length);
			frames = Paths.getFrames(path);
		}
		#if sys
		else if (id.startsWith("file:")) {
			var base = id.substr("file:".length);
			var folder = 'skins/$category';
			var png = Path.join([folder, '$base.png']);
			var xml = Path.join([folder, '$base.xml']);
			if (!FileSystem.exists(png) || !FileSystem.exists(xml))
				throw 'Custom skin pair is missing: $png and $xml';
			var graphic:FlxGraphic = FlxG.bitmap.add(BitmapData.fromBytes(File.getBytes(png)), false, cacheKey);
			frames = FlxAtlasFrames.fromSparrow(graphic, File.getContent(xml));
		}
		#end

		if (frames == null) throw 'Could not load custom skin atlas "$id"';
		framesCache.set(cacheKey, frames);
		return frames;
	}
}
