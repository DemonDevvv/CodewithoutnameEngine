package funkin.options.categories;

import funkin.backend.system.framerate.Framerate;
import funkin.backend.assets.Paths;
import funkin.backend.utils.MemoryUtil;
import funkin.options.Options;
import funkin.game.NoteSkinManager;

class AppearanceOptions extends TreeMenuScreen {
	var framerateOption:NumOption; // use for changing the text
	var fpsAdvancedOption:TextOption;
	var lastFPSDebugMode:Int = 1; 

	public function new() {
		super('optionsTree.appearance-name', 'optionsTree.appearance-desc', 'AppearanceOptions.');

		add(new ArrayOption(getNameID('framePacer'), getDescID('framePacer'),
			[0, 1, 2, 3], [getID('framePacer-off'), getID('framePacer-adaptive'), getID('framePacer-followDisplay'), getID('framePacer-unlimited')],
			'framePacerMode', __changeFramePacer
		));
		add(framerateOption = new NumOption(getNameID('framerate'), getDescID('framerate'),
			30, Math.POSITIVE_INFINITY, 1,
			'framerate', __changeFPS
		));
		framerateOption.locked = Options.framePacerMode >= 2;
		add(new Checkbox(getNameID('fpsCounter'), getDescID('fpsCounter'), 'fpsCounter', __changeFPSCounter));
		add(new Checkbox(getNameID('flashingMenu'), getDescID('flashingMenu'), 'flashingMenu'));
		add(new Checkbox(getNameID('colorHealthBar'), getDescID('colorHealthBar'), 'colorHealthBar'));
		add(new Checkbox(getNameID('showTimingMs'), getDescID('showTimingMs'), 'showTimingMs'));
		add(new Checkbox(getNameID('showJudgementStats'), getDescID('showJudgementStats'), 'showJudgementStats'));
		add(new ArrayOption(getNameID('timeBarStyle'), getDescID('timeBarStyle'), [0, 1, 2, 3],
			[getID('timeBarRemaining'), getID('timeBarElapsed'), getID('timeBarSong'), getID('timeBarMinimal')], 'timeBarStyle'));
		add(new Checkbox(getNameID('hudZoomEnabled'), getDescID('hudZoomEnabled'), 'hudZoomEnabled'));
		add(new NumOption(getNameID('hudZoomStrength'), getDescID('hudZoomStrength'), 0, 0.1, 0.005, 'hudZoomStrength'));
		add(new Checkbox(getNameID('recordReplays'), getDescID('recordReplays'), 'recordReplays'));
		add(new TextOption(getNameID('noteColors'), getDescID('noteColors'), ' >', () ->
			parent.addMenu(new NoteColorOptions())));
		add(new TextOption(getNameID('noteSkins'), getDescID('noteSkins'), ' >', () ->
			parent.addMenu(new NoteSkinOptions())));
		add(new TextOption(getNameID('performance'), getDescID('performance'), ' >', () ->
			parent.addMenu(new PerformanceOptions())));
		add(new Checkbox(getNameID('week6PixelPerfect'), getDescID('week6PixelPerfect'), 'week6PixelPerfect'));
		#if DISCORD_RPC add(new Checkbox(getNameID('discordRPC'), getDescID('discordRPC'), 'discordRPC')); #end

		add(new Separator());
		add(new TextOption('optionsMenu.advanced', 'optionsTree.appearance.advanced-desc', ' >', () ->
			parent.addMenu(new AdvancedAppearanceOptions())));

		__changeFPSCounter();
	}

	private function __changeFramePacer(value:Int) {
		Options.applyFramePacerMode();
		framerateOption.locked = value >= 2;
	}

	private function __changeFPS(value:Float) {
		var framerate = Math.floor(value);
		if (FlxG.updateFramerate < framerate) FlxG.drawFramerate = FlxG.updateFramerate = framerate;
		else FlxG.updateFramerate = FlxG.drawFramerate = framerate;
	}

	private function __changeFPSCounter() {
		if (Framerate.debugMode != 0 && !Options.fpsCounter) lastFPSDebugMode = Framerate.debugMode;
		Framerate.debugMode = Options.fpsCounter ? (lastFPSDebugMode ?? 1) : 0;
		
		if (Options.fpsCounter) {
			if (fpsAdvancedOption == null) {
				insert(3, fpsAdvancedOption = new TextOption(getNameID('fpsAdvanced'), getDescID('fpsAdvanced'), ' >', () -> parent.addMenu(new FramerateAppearanceOptions())));
			}
		} else if (fpsAdvancedOption != null) {
			remove(fpsAdvancedOption, true);
			fpsAdvancedOption = flixel.util.FlxDestroyUtil.destroy(fpsAdvancedOption);
			if (curSelected >= length) changeSelection(0, true);
		}
	}
}

class NoteColorOptions extends TreeMenuScreen {
	public function new() {
		super('AppearanceOptions.noteColors', 'AppearanceOptions.noteColors-desc', 'AppearanceOptions.NoteColors.');

		add(new Checkbox(getNameID('enabled'), getDescID('enabled'), 'customNoteHSV'));
		add(new NumOption(getNameID('leftHue'), getDescID('hue-desc'), 0, 360, 1, 'noteLeftHue'));
		add(new NumOption(getNameID('leftSaturation'), getDescID('saturation-desc'), 0, 1, 0.05, 'noteLeftSaturation'));
		add(new NumOption(getNameID('leftBrightness'), getDescID('brightness-desc'), 0, 1, 0.05, 'noteLeftBrightness'));
		add(new NumOption(getNameID('downHue'), getDescID('hue-desc'), 0, 360, 1, 'noteDownHue'));
		add(new NumOption(getNameID('downSaturation'), getDescID('saturation-desc'), 0, 1, 0.05, 'noteDownSaturation'));
		add(new NumOption(getNameID('downBrightness'), getDescID('brightness-desc'), 0, 1, 0.05, 'noteDownBrightness'));
		add(new NumOption(getNameID('upHue'), getDescID('hue-desc'), 0, 360, 1, 'noteUpHue'));
		add(new NumOption(getNameID('upSaturation'), getDescID('saturation-desc'), 0, 1, 0.05, 'noteUpSaturation'));
		add(new NumOption(getNameID('upBrightness'), getDescID('brightness-desc'), 0, 1, 0.05, 'noteUpBrightness'));
		add(new NumOption(getNameID('rightHue'), getDescID('hue-desc'), 0, 360, 1, 'noteRightHue'));
		add(new NumOption(getNameID('rightSaturation'), getDescID('saturation-desc'), 0, 1, 0.05, 'noteRightSaturation'));
		add(new NumOption(getNameID('rightBrightness'), getDescID('brightness-desc'), 0, 1, 0.05, 'noteRightBrightness'));
		add(new NumOption(getNameID('laneUnderlay'), getDescID('laneUnderlay-desc'), 0, 100, 5, 'laneUnderlayAlpha'));
	}
}

class PerformanceOptions extends TreeMenuScreen {
	public function new() {
		super('AppearanceOptions.performance-name', 'AppearanceOptions.performance-desc', 'AppearanceOptions.Performance.');

		add(new Checkbox(getNameID('gpuCaching'), getDescID('gpuCaching'), 'gpuCaching'));
		add(new Checkbox(getNameID('gpuOnlyBitmaps'), getDescID('gpuOnlyBitmaps'), 'gpuOnlyBitmaps'));
		add(new Checkbox(getNameID('gameplayShaders'), getDescID('gameplayShaders'), 'gameplayShaders'));
		add(new TextOption(getNameID('disableShaders'), getDescID('disableShaders'), ' >', () -> {
			Options.gameplayShaders = false;
			Options.save();
		}));
		add(new TextOption(getNameID('clearMemory'), getDescID('clearMemory'), ' >', () -> {
			Paths.clearCache();
			funkin.backend.utils.MemoryUtil.clearMajor();
		}));
	}
}

class NoteSkinOptions extends TreeMenuScreen {
	public function new() {
		super('AppearanceOptions.noteSkins-name', 'AppearanceOptions.noteSkins-desc', 'AppearanceOptions.NoteSkins.');

		var notes = NoteSkinManager.list("noteskins");
		var noteLabels = [for (id in notes) id == "" ? getID("default") : id.substr(id.indexOf(":") + 1)];
		add(new Checkbox(getNameID('forceNotes'), getDescID('forceNotes'), 'forceCustomNoteSkin'));
		add(new ArrayOption(getNameID('noteSkin'), getDescID('noteSkin'), notes, noteLabels, 'customNoteSkin'));

		var splashes = NoteSkinManager.list("splashes");
		var splashLabels = [for (id in splashes) id == "" ? getID("default") : id.substr(id.indexOf(":") + 1)];
		add(new Checkbox(getNameID('forceSplashes'), getDescID('forceSplashes'), 'forceCustomSplashSkin'));
		add(new ArrayOption(getNameID('splashSkin'), getDescID('splashSkin'), splashes, splashLabels, 'customSplashSkin'));
		add(new TextOption(getNameID('preview'), getDescID('preview'), ' >', () ->
			parent.addMenu(new NoteSkinPreviewOptions(Options.customNoteSkin, Options.customSplashSkin))));
	}
}

class NoteSkinPreviewOptions extends TreeMenuScreen {
	public function new(noteSkin:String, splashSkin:String) {
		super('AppearanceOptions.NoteSkins.preview-name', 'AppearanceOptions.NoteSkins.preview-desc', 'AppearanceOptions.NoteSkins.');

		add(new NoteSkinPreviewOption(getNameID('previewInfo'), getDescID('previewInfo'), noteSkin, splashSkin));
		add(new TextOption(getNameID('previewBack'), getDescID('previewBack'), ' >', close));
	}
}

class NoteSkinPreviewOption extends TextOption {
	public function new(text:String, desc:String, noteSkin:String, splashSkin:String) {
		super(text, desc);
		itemHeight = 170;

		var notes = noteSkin == "" ? Paths.getFrames("game/notes/default") : NoteSkinManager.loadFrames(noteSkin, "noteskins");
		var notePrefixes = ["purple0", "blue0", "green0", "red0"];
		for (i in 0...4) {
			var arrow = new FlxSprite(105 + i * 72, 72);
			arrow.frames = notes;
			arrow.animation.addByPrefix("preview", notePrefixes[i], 24, true);
			arrow.animation.play("preview");
			arrow.setGraphicSize(56, 56);
			arrow.updateHitbox();
			add(arrow);
		}

		var splashFrames = splashSkin == "" ? Paths.getFrames("game/splashes/default") : NoteSkinManager.loadFrames(splashSkin, "splashes");
		var splash = new FlxSprite(410, 72);
		splash.frames = splashFrames;
		splash.animation.addByPrefix("preview", "note impact 1 purple", 24, true);
		splash.animation.play("preview");
		splash.setGraphicSize(64, 64);
		splash.updateHitbox();
		add(splash);
	}
}

class AdvancedAppearanceOptions extends TreeMenuScreen {
	var qualityOptions:Array<OptionType> = [];

	public function new() {
		super('optionsMenu.advanced', 'optionsTree.appearance.advanced-desc', 'AppearanceOptions.Advanced.');

		add(new ArrayOption(getNameID('quality'), getDescID('quality'),
			[0, 1, 2], [getID('quality-low'), getID('quality-high'), getID('quality-custom')],
			'quality', __changeQuality
		));

		for (option in (qualityOptions = [
			new Checkbox(getNameID('antialiasing'), getDescID('antialiasing'), 'antialiasing', __changeAntialiasing),
			new Checkbox(getNameID('lowMemoryMode'), getDescID('lowMemoryMode'), 'lowMemoryMode'),
			new Checkbox(getNameID('gameplayShaders'), getDescID('gameplayShaders'), 'gameplayShaders')
		])) 
			add(option);

		add(new Checkbox(getNameID('gpuOnlyBitmaps'), getDescID('gpuOnlyBitmaps'), 'gpuOnlyBitmaps'));

		updateQualityOptions();
	}

	private function updateQualityOptions() {
		for (option in qualityOptions) {
			option.locked = Options.quality != 2;
			if (option is Checkbox) {
				final checkbox:Checkbox = cast option;
				checkbox.checked = Reflect.field(checkbox.parent, checkbox.optionName);
			}
			else if (option is SliderOption) {
				final slider:SliderOption = cast option;
				slider.currentValue = Reflect.field(slider.parent, slider.optionName);
			}
			else if (option is NumOption) {
				final num:NumOption = cast option;
				num.currentValue = Reflect.field(num.parent, num.optionName);
			}
			else if (option is ArrayOption) {
				final array:ArrayOption = cast option;
				array.currentSelection = Reflect.field(array.parent, array.optionName);
			}
		}
	}

	private function __changeQuality(value:Dynamic) {
		Options.applyQuality();
		updateQualityOptions();
	}

	private function __changeAntialiasing() {
		FlxG.game.stage.quality = (FlxG.enableAntialiasing = Options.antialiasing) ? BEST : LOW;
	}
}

class FramerateAppearanceOptions extends TreeMenuScreen {
	public function new() {
		super('AppearanceOptions.fpsAdvanced-name', 'AppearanceOptions.fpsAdvanced-desc', 'AppearanceOptions.Advanced.');

		add(new Checkbox(getNameID('fpsCounterConductor'), getDescID('fpsCounterConductor'), 'fpsCounterConductor', () -> Framerate.conductorInfo.visible = Options.fpsCounterConductor));
		add(new Checkbox(getNameID('fpsCounterFlixel'), getDescID('fpsCounterFlixel'), 'fpsCounterFlixel', () -> Framerate.flixelInfo.visible = Options.fpsCounterFlixel));
		add(new Checkbox(getNameID('fpsCounterSystem'), getDescID('fpsCounterSystem'), 'fpsCounterSystem', () -> Framerate.systemInfo.visible = Options.fpsCounterSystem));
		add(new Checkbox(getNameID('fpsCounterAssets'), getDescID('fpsCounterAssets'), 'fpsCounterAssets', () -> Framerate.assetInfo.visible = Options.fpsCounterAssets));
		#if (gl_stats && !disable_cffi && (!html5 || !canvas))
		add(new Checkbox(getNameID('fpsCounterStats'), 'optionsMenu.desc-missing', 'fpsCounterStats', () -> Framerate.statsInfo.visible = Options.fpsCounterStats));
		#end
	}
}
