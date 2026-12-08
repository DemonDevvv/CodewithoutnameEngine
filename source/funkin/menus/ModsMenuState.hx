package funkin.menus;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.backend.assets.ModsFolder;
import funkin.backend.utils.ZipUtil;
import haxe.io.Path;
import openfl.events.Event;
import openfl.events.IOErrorEvent;
import openfl.events.ProgressEvent;
import openfl.net.URLLoader;
import openfl.net.URLLoaderDataFormat;
import openfl.net.URLRequest;
import openfl.utils.ByteArray;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

class ModsMenuState extends MusicBeatState {
	static inline var VISIBLE_ROWS:Int = 10;
	static inline var MAX_DOWNLOAD_BYTES:Int = 536870912;
	var entries:Array<ModMenuEntry> = [];
	var rows:Array<FlxText> = [];
	var gameBananaMods:Array<GameBananaMod> = [];
	var gameBananaRows:Array<FlxText> = [];
	var selected:Int = 0;
	var info:FlxText;
	var icon:FlxSprite;
	var tabLabel:FlxText;
	var statusText:FlxText;
	var progressBackground:FlxSprite;
	var progressFill:FlxSprite;
	var gameBananaTab:Bool = false;
	var gameBananaLoaded:Bool = false;
	var requestLoader:URLLoader;
	var downloadLoader:URLLoader;
	var previewLoader:URLLoader;
	var loadingGameBanana:Bool = false;
	var previewShownId:Int = -1;
	var downloadTooLarge:Bool = false;
	var downloading:Bool = false;
	var changed:Bool = false;

	override function create() {
		super.create();

		var background = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF17131F);
		add(background);

		add(new FlxText(24, 18, FlxG.width - 48, "Mods & Addons", 32));
		tabLabel = new FlxText(24, 61, FlxG.width - 48, "TAB: Browse GameBanana | Latest FNF mods (check engine compatibility)", 14);
		add(tabLabel);
		add(new FlxText(24, FlxG.height - 34, FlxG.width - 48,
			"UP/DOWN: select | SHIFT+UP/DOWN: reorder | ENTER: toggle/download | BACK: return", 14));

		info = new FlxText(FlxG.width * 0.53, 100, FlxG.width * 0.42, "", 18);
		info.setFormat(null, 18, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(info);

		icon = new FlxSprite(FlxG.width * 0.53, 360);
		add(icon);

		statusText = new FlxText(FlxG.width * 0.53, FlxG.height - 92, FlxG.width * 0.42, "", 14);
		add(statusText);
		progressBackground = new FlxSprite(FlxG.width * 0.53, FlxG.height - 56).makeGraphic(Std.int(FlxG.width * 0.4), 12, 0xFF444444);
		progressFill = new FlxSprite(progressBackground.x, progressBackground.y).makeGraphic(Std.int(FlxG.width * 0.4), 12, 0xFF55CC88);
		progressBackground.visible = progressFill.visible = false;
		add(progressBackground);
		add(progressFill);

		scanEntries();
		for (i in 0...Std.int(Math.min(entries.length, VISIBLE_ROWS))) {
			var row = new FlxText(30, 95 + i * 36, FlxG.width * 0.48, "", 20);
			rows.push(row);
			add(row);
		}
		updateSelection();
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.TAB && !downloading) {
			gameBananaTab = !gameBananaTab;
			selected = 0;
			updateSelection();
			if (gameBananaTab && !gameBananaLoaded && !loadingGameBanana)
				loadGameBananaMods();
		}

		var activeEntries = gameBananaTab ? gameBananaMods.length : entries.length;
		if (!downloading && activeEntries > 0 && (controls.UP_P || controls.DOWN_P)) {
			var change = controls.DOWN_P ? 1 : -1;
			if (!gameBananaTab && FlxG.keys.pressed.SHIFT)
				movePriority(change);
			else {
				selected = FlxMath.wrap(selected + change, 0, activeEntries - 1);
				updateSelection();
			}
		}

		if (controls.ACCEPT && !downloading) {
			if (gameBananaTab && gameBananaMods.length > 0)
				downloadSelectedMod();
			else if (!gameBananaTab && entries.length > 0)
				toggleSelected();
		}
		if (controls.BACK) {
			if (downloading) return;
			if (gameBananaTab) {
				gameBananaTab = false;
				selected = 0;
				updateSelection();
			} else if (changed) {
				Options.save();
				ModsFolder.reloadMods();
			} else
				FlxG.switchState(new MainMenuState());
		}
	}

	function scanEntries():Void {
		#if sys
		for (name in ModsFolder.getModsList()) {
			var path = ModsFolder.modsPath + name;
			var config = ModsFolder.getModConfig(name);
			var common = config.get("Common");
			var title = common != null && common.exists("NAME") ? common.get("NAME") : name;
			var description = common != null && common.exists("DESCRIPTION") ? common.get("DESCRIPTION") : "";
			entries.push({
				id: 'mod:$name',
				name: name,
				title: title == "YOUR MOD NAME HERE" ? name : title,
				description: description == "YOUR MOD DESCRIPTION HERE" ? "" : description,
				path: path,
				isAddon: false
			});
		}

		if (FileSystem.exists(ModsFolder.addonsPath) && FileSystem.isDirectory(ModsFolder.addonsPath))
			for (name in FileSystem.readDirectory(ModsFolder.addonsPath))
				if (FileSystem.isDirectory(ModsFolder.addonsPath + name))
					entries.push({
						id: 'addon:$name',
						name: name,
						title: name,
						description: "",
						path: ModsFolder.addonsPath + name,
						isAddon: true
					});
		#end

		entries.sort((a, b) -> {
			var ai = Options.modLoadOrder.indexOf(a.id);
			var bi = Options.modLoadOrder.indexOf(b.id);
			if (ai < 0) ai = Options.modLoadOrder.length;
			if (bi < 0) bi = Options.modLoadOrder.length;
			return ai - bi;
		});
	}

	function isEnabled(entry:ModMenuEntry):Bool {
		if (entry.isAddon) return !Options.disabledAddons.contains(entry.name);
		return Options.enabledMods == null
			? entry.name == ModsFolder.currentModFolder
			: Options.enabledMods.contains(entry.name);
	}

	function toggleSelected():Void {
		var entry = entries[selected];
		if (entry.isAddon) {
			if (Options.disabledAddons.contains(entry.name))
				Options.disabledAddons.remove(entry.name);
			else
				Options.disabledAddons.push(entry.name);
		} else {
			if (Options.enabledMods == null)
				Options.enabledMods = ModsFolder.currentModFolder == null ? [] : [ModsFolder.currentModFolder];
			if (Options.enabledMods.contains(entry.name))
				Options.enabledMods.remove(entry.name);
			else
				Options.enabledMods.push(entry.name);
		}

		changed = true;
		updateSelection();
	}

	function movePriority(change:Int):Void {
		if (entries.length < 2) return;
		var next = selected + change;
		if (next < 0 || next >= entries.length) return;

		var item = entries.splice(selected, 1)[0];
		entries.insert(next, item);
		selected = next;
		Options.modLoadOrder = [for (entry in entries) entry.id];
		changed = true;
		updateSelection();
	}

	function updateSelection():Void {
		for (row in rows) row.visible = !gameBananaTab;
		for (row in gameBananaRows) row.visible = gameBananaTab;
		tabLabel.text = gameBananaTab
			? "TAB: Local Mods & Addons | GameBanana latest FNF mods (check engine compatibility)"
			: "TAB: Browse GameBanana | Latest FNF mods (check engine compatibility)";
		statusText.text = "";
		progressBackground.visible = progressFill.visible = downloading;

		if (gameBananaTab) {
			var start = Std.int(selected / VISIBLE_ROWS) * VISIBLE_ROWS;
			for (i in 0...gameBananaRows.length) {
				var row = gameBananaRows[i];
				var itemIndex = start + i;
				if (itemIndex >= gameBananaMods.length) {
					row.visible = false;
					continue;
				}
				var mod = gameBananaMods[itemIndex];
				row.text = '${itemIndex == selected ? "> " : "  "}${mod.title}';
				row.color = itemIndex == selected ? FlxColor.YELLOW : FlxColor.WHITE;
			}
			if (gameBananaMods.length == 0) {
				info.text = gameBananaLoaded ? "No downloadable ZIP mods found." : "Loading GameBanana listings...";
				icon.visible = false;
				return;
			}

			var mod = gameBananaMods[selected];
			info.text = '${mod.title}\nby ${mod.author}\n\n${mod.description}\n\n${mod.fileName}';
			loadSelectedPreview(mod);
			return;
		}

		var start = Std.int(selected / VISIBLE_ROWS) * VISIBLE_ROWS;
		for (i in 0...rows.length) {
			var itemIndex = start + i;
			if (itemIndex >= entries.length) {
				rows[i].visible = false;
				continue;
			}
			var entry = entries[itemIndex];
			rows[i].text = '${itemIndex == selected ? "> " : "  "}[${isEnabled(entry) ? "x" : " "}] ${entry.title}';
			rows[i].color = itemIndex == selected ? FlxColor.YELLOW : FlxColor.WHITE;
		}

		if (entries.length == 0) {
			info.text = "No mods or addons found.";
			icon.visible = false;
			return;
		}

		var entry = entries[selected];
		info.text = '${entry.isAddon ? "Addon" : "Mod"}: ${entry.title}\n\n${entry.description}\n\n${isEnabled(entry) ? "Enabled" : "Disabled"}'
			+ (changed ? "\n\nChanges apply after returning." : "");
		var iconPath = '${entry.path}/icon.png';
		#if sys
		if (FileSystem.exists(iconPath)) {
			icon.loadGraphic(iconPath);
			icon.setGraphicSize(160, 160);
			icon.updateHitbox();
			icon.visible = true;
		} else
		#end
			icon.visible = false;
	}

	function loadGameBananaMods():Void {
		#if sys
		loadingGameBanana = true;
		statusText.text = "Fetching latest listings...";
		var url = "https://api.gamebanana.com/Core/List/Section?itemtype=Mod&sort=udate&direction=desc&page=1&gameid=8694&format=json";
		requestText(url, function(response) {
			try {
				var ids:Array<Int> = cast haxe.Json.parse(response);
				if (ids == null || ids.length == 0) {
					loadingGameBanana = false;
					gameBananaLoaded = true;
					statusText.text = "No recent listings were returned.";
					updateSelection();
					return;
				}
				loadGameBananaDetails(ids.slice(0, 20));
			} catch (e:Dynamic) {
				loadingGameBanana = false;
				gameBananaLoaded = true;
				statusText.text = 'Could not parse GameBanana listings: $e';
				Logs.error(statusText.text);
			}
		});
		#else
		statusText.text = "GameBanana downloads require a desktop build.";
		#end
	}

	function loadGameBananaDetails(ids:Array<Int>):Void {
		#if sys
		var fields = "name,Owner().name,description,Files().aFiles(),Preview().sSubFeedImageUrl()";
		var encodedFields = StringTools.urlEncode(fields);
		var pairs = [for (id in ids)
			'itemtype%5B%5D=Mod&itemid%5B%5D=$id&fields%5B%5D=$encodedFields'
		];
		var url = 'https://api.gamebanana.com/Core/Item/Data?${pairs.join("&")}&return_keys=1&format=json';
		statusText.text = "Loading mod details...";
		requestText(url, function(response) {
			try {
				var values:Array<Dynamic> = cast haxe.Json.parse(response);
				gameBananaMods = [];
				for (i in 0...values.length) {
					var data:Dynamic = values[i];
					var files:Dynamic = Reflect.field(data, "Files().aFiles()");
					var fileName = "";
					var downloadUrl = "";
					if (files != null) {
						for (fileId in Reflect.fields(files)) {
							var file:Dynamic = Reflect.field(files, fileId);
							var candidateName:String = Reflect.field(file, "_sFile");
							var candidateUrl:String = Reflect.field(file, "_sDownloadUrl");
							if (candidateName != null && Path.extension(candidateName).toLowerCase() == "zip"
								&& candidateUrl != null && candidateUrl.startsWith("https://gamebanana.com/dl/")) {
								fileName = candidateName;
								downloadUrl = candidateUrl;
								break;
							}
						}
					}
					if (downloadUrl == "") continue;
					var preview:String = Reflect.field(data, "Preview().sSubFeedImageUrl()");
					gameBananaMods.push({
						id: ids[i],
						title: Reflect.field(data, "name") ?? 'Mod ${ids[i]}',
						author: Reflect.field(data, "Owner().name") ?? "Unknown",
						description: Reflect.field(data, "description") ?? "",
						fileName: fileName,
						downloadUrl: downloadUrl,
						previewUrl: preview != null && preview.startsWith("https://") ? preview : ""
					});
				}
				gameBananaLoaded = true;
				loadingGameBanana = false;
				selected = 0;
				statusText.text = gameBananaMods.length == 0 ? "No downloadable ZIP mods found in recent listings." : "";
				createGameBananaRows();
				updateSelection();
			} catch (e:Dynamic) {
				loadingGameBanana = false;
				gameBananaLoaded = true;
				statusText.text = 'Could not parse GameBanana mod details: $e';
				Logs.error(statusText.text);
			}
		});
		#end
	}

	function requestText(url:String, onComplete:String->Void):Void {
		var loader = new URLLoader();
		loader.dataFormat = URLLoaderDataFormat.TEXT;
		requestLoader = loader;
		loader.addEventListener(Event.COMPLETE, function(_) {
			requestLoader = null;
			onComplete(Std.string(loader.data));
		});
		loader.addEventListener(IOErrorEvent.IO_ERROR, function(event) {
			requestLoader = null;
			loadingGameBanana = false;
			statusText.text = 'GameBanana request failed: ${event.text}';
			Logs.error(statusText.text);
		});
		loader.load(new URLRequest(url));
	}

	function createGameBananaRows():Void {
		for (row in gameBananaRows) remove(row, true);
		gameBananaRows = [];
		for (i in 0...Std.int(Math.min(gameBananaMods.length, VISIBLE_ROWS))) {
			var row = new FlxText(30, 95 + i * 36, FlxG.width * 0.48, "", 20);
			gameBananaRows.push(row);
			add(row);
		}
	}

	function loadSelectedPreview(mod:GameBananaMod):Void {
		#if sys
		if (previewShownId != mod.id) icon.visible = false;
		if (mod.previewUrl == "" || previewLoader != null) {
			return;
		}
		var cachedPath = './.temp/gamebanana-${mod.id}.jpg';
		if (FileSystem.exists(cachedPath)) {
			icon.loadGraphic(cachedPath);
			icon.setGraphicSize(300, 180);
			icon.updateHitbox();
			icon.visible = true;
			previewShownId = mod.id;
			return;
		}

		var loader = new URLLoader();
		loader.dataFormat = URLLoaderDataFormat.BINARY;
		previewLoader = loader;
		loader.addEventListener(Event.COMPLETE, function(_) {
			previewLoader = null;
			try {
				FileSystem.createDirectory("./.temp/");
				saveLoaderBytes(loader, cachedPath);
				if (gameBananaTab && gameBananaMods.length > selected && gameBananaMods[selected].id == mod.id) {
					icon.loadGraphic(cachedPath);
					icon.setGraphicSize(300, 180);
					icon.updateHitbox();
					icon.visible = true;
					previewShownId = mod.id;
				} else {
					updateSelection();
				}
			} catch (e:Dynamic) {
				Logs.warn('Could not cache GameBanana preview: $e');
			}
		});
		loader.addEventListener(IOErrorEvent.IO_ERROR, function(event) {
			previewLoader = null;
			Logs.warn('Could not load GameBanana preview: ${event.text}');
		});
		loader.load(new URLRequest(mod.previewUrl));
		#end
	}

	function downloadSelectedMod():Void {
		#if sys
		var mod = gameBananaMods[selected];
		var target = '${ModsFolder.modsPath}GameBanana_${mod.id}';
		if (FileSystem.exists(target)) {
			statusText.text = "This mod is already installed.";
			return;
		}

		downloading = true;
		statusText.text = 'Downloading ${mod.fileName}...';
		progressBackground.visible = progressFill.visible = true;
		progressFill.scale.x = 0;
		var loader = new URLLoader();
		loader.dataFormat = URLLoaderDataFormat.BINARY;
		downloadLoader = loader;
		loader.addEventListener(ProgressEvent.PROGRESS, function(event) {
			if (event.bytesLoaded > MAX_DOWNLOAD_BYTES) {
				downloadTooLarge = true;
				loader.close();
				return;
			}
			if (event.bytesTotal > 0) {
				progressFill.scale.x = Math.min(1, event.bytesLoaded / event.bytesTotal);
				progressFill.updateHitbox();
			}
		});
		loader.addEventListener(Event.COMPLETE, function(_) {
			try {
				FileSystem.createDirectory("./.temp/");
				var archivePath = './.temp/gamebanana-${mod.id}.zip';
				saveLoaderBytes(loader, archivePath);
				var stagingPath = './.temp/gamebanana-${mod.id}-${Std.int(Date.now().getTime())}-extract';
				extractSafeZip(archivePath, stagingPath);
				FileSystem.createDirectory(ModsFolder.modsPath);
				FileSystem.rename(stagingPath, target);
				FileSystem.deleteFile(archivePath);
				downloading = false;
				progressBackground.visible = progressFill.visible = false;
				statusText.text = 'Installed to $target. Reopen this menu to refresh the list.';
				downloadLoader = null;
			} catch (e:Dynamic) {
				downloading = false;
				progressBackground.visible = progressFill.visible = false;
				statusText.text = 'Download/install failed: $e';
				Logs.error(statusText.text);
				downloadLoader = null;
			}
		});
		loader.addEventListener(IOErrorEvent.IO_ERROR, function(event) {
			downloading = false;
			progressBackground.visible = progressFill.visible = false;
			statusText.text = downloadTooLarge
				? "Download cancelled: the archive exceeds the 512 MiB limit."
				: 'Download failed: ${event.text}';
			Logs.error(statusText.text);
			downloadLoader = null;
		});
		downloadTooLarge = false;
		loader.load(new URLRequest(mod.downloadUrl));
		#end
	}

	#if sys
	function saveLoaderBytes(loader:URLLoader, path:String):Void {
		var data:ByteArray = cast loader.data;
		data.position = 0;
		var output = File.write(path, true);
		output.writeBytes(data, 0, data.length);
		output.close();
	}

	function extractSafeZip(archivePath:String, destination:String):Void {
		var reader = ZipUtil.openZip(archivePath);
		var files = reader.read();
		if (files == null || files.length == 0)
			throw "The downloaded file is not a readable ZIP archive.";

		var entries = [for (entry in files) entry];
		var totalSize:Float = 0;
		var commonRoot:String = null;
		var stripRoot = true;
		for (entry in entries) {
			var normalized = entry.fileName.replace("\\", "/");
			if (normalized.startsWith("/") || normalized.indexOf(":") >= 0 || normalized.indexOf("\x00") >= 0)
				throw 'Unsafe ZIP path: ${entry.fileName}';
			var parts = normalized.split("/");
			for (part in parts)
				if (part == "..") throw 'Unsafe ZIP path: ${entry.fileName}';

			if (!normalized.endsWith("/")) {
				if (entry.fileSize < 0 || entry.fileSize > 134217728)
					throw 'ZIP entry exceeds the per-file extraction limit: ${entry.fileName}';
				totalSize += entry.fileSize;
				if (totalSize > 536870912)
					throw "ZIP archive exceeds the total extraction limit.";
			}

			if (parts.length < 2) {
				stripRoot = false;
			} else if (commonRoot == null) {
				commonRoot = parts[0];
			} else if (commonRoot != parts[0]) {
				stripRoot = false;
			}
		}
		if (!stripRoot) commonRoot = null;

		FileSystem.createDirectory(destination);
		for (entry in entries) {
			var normalized = entry.fileName.replace("\\", "/");
			if (commonRoot != null) {
				if (!normalized.startsWith('$commonRoot/'))
					throw 'Inconsistent ZIP root folder: ${entry.fileName}';
				normalized = normalized.substr(commonRoot.length + 1);
			}
			if (normalized == "") continue;
			var target = '$destination/$normalized';
			if (normalized.endsWith("/")) {
				FileSystem.createDirectory(target);
			} else {
				var parent = Path.directory(target);
				if (parent != null && parent != "") FileSystem.createDirectory(parent);
				File.saveBytes(target, ZipUtil.unzip(entry));
			}
		}
	}
	#end
}

private typedef ModMenuEntry = {
	var id:String;
	var name:String;
	var title:String;
	var description:String;
	var path:String;
	var isAddon:Bool;
}

private typedef GameBananaMod = {
	var id:Int;
	var title:String;
	var author:String;
	var description:String;
	var fileName:String;
	var downloadUrl:String;
	var previewUrl:String;
}
