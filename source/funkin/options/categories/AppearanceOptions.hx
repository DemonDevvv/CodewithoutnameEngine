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
	static final DIRECTION_NAMES:Array<String> = ["purple", "blue", "green", "red"];
	static final DIRECTION_LABELS:Array<String> = ["left", "down", "up", "right"];
	static final NOTE_PREFIXES:Array<String> = ["purple0", "blue0", "green0", "red0"];

	var directionOptions:Array<NoteDirectionOption> = [];
	var modeOption:ArrayOption;
	var noteSkinOption:ArrayOption;
	var splashSkinOption:ArrayOption;
	var previewMode:Int = 0;
	var leftPanel:FlxSprite;
	var rightPanel:FlxSprite;
	var notePreview:FlxSprite;
	var splashPreview:FlxSprite;
	var shortcutText:funkin.backend.FunkinText;
	var selectedDirection:Int = 0;
	var panelWidth:Float = -1;
	var panelHeight:Float = -1;

	public function new() {
		super('AppearanceOptions.noteSkins-name', 'AppearanceOptions.noteSkins-desc', 'AppearanceOptions.NoteSkins.');

		leftPanel = new FlxSprite();
		rightPanel = new FlxSprite();
		notePreview = new FlxSprite();
		splashPreview = new FlxSprite();
		shortcutText = new funkin.backend.FunkinText(0, 0, 0, translate('shortcuts'), 14, false);

		for (i in 0...DIRECTION_LABELS.length) {
			var directionIndex = i;
			var option = new NoteDirectionOption(this, directionIndex,
				getNameID(DIRECTION_LABELS[i]), getDescID('direction'));
			directionOptions.push(option);
			add(option);
		}

		modeOption = new ArrayOption(getNameID('previewMode'), getDescID('previewMode'),
			[0, 1, 2], [getID('mode-note'), getID('mode-sustain'), getID('mode-splash')],
			'previewMode', (_) -> updatePreview(), this);
		modeOption.currentSelection = 0;
		add(modeOption);

		var notes = NoteSkinManager.list('noteskins');
		var noteLabels = [for (id in notes) skinLabel(id)];
		noteSkinOption = new ArrayOption(getNameID('noteSkin'), getDescID('noteSkin'), notes, noteLabels,
			'customNoteSkin', (_) -> updatePreview());
		add(noteSkinOption);

		var splashes = NoteSkinManager.list('splashes');
		var splashLabels = [for (id in splashes) skinLabel(id)];
		splashSkinOption = new ArrayOption(getNameID('splashSkin'), getDescID('splashSkin'), splashes, splashLabels,
			'customSplashSkin', (_) -> updatePreview());
		add(splashSkinOption);

		add(new Checkbox(getNameID('forceNotes'), getDescID('forceNotes'), 'forceCustomNoteSkin'));
		add(new Checkbox(getNameID('forceSplashes'), getDescID('forceSplashes'), 'forceCustomSplashSkin'));
		add(new TextOption(getNameID('preview'), getDescID('preview'), ' >', replayPreview));
		add(new TextOption(getNameID('reset'), getDescID('reset'), ' >', resetSelection));
		updatePreview();
	}

	static function skinLabel(id:String):String {
		if (id == null || id.length == 0) return 'AppearanceOptions.NoteSkins.default';
		var label = id.substr(id.indexOf(':') + 1);
		label = label.substr(label.lastIndexOf('/') + 1);
		return label.length > 16 ? label.substr(0, 13) + '...' : label;
	}

	public function setDirection(value:Int) {
		selectedDirection = FlxMath.wrap(value, 0, DIRECTION_NAMES.length - 1);
		updatePreview();
	}

	override public function changeSelection(change:Int, force:Bool = false) {
		var previous = curSelected;
		super.changeSelection(change, force);
		if (curSelected < directionOptions.length && (previous != curSelected || force))
			setDirection(curSelected);
	}

	function resetSelection() {
		setDirection(0);
		modeOption.currentSelection = 0;
		noteSkinOption.changeSelection(-noteSkinOption.currentSelection);
		splashSkinOption.changeSelection(-splashSkinOption.currentSelection);
		updatePreview();
	}

	function replayPreview() {
		if (modeOption.currentSelection != 2) modeOption.currentSelection = 2;
		updatePreview();
	}

	function loadPreviewFrames(id:String, category:String, defaultPath:String):flixel.graphics.frames.FlxFramesCollection {
		if (id != null && id.length > 0) {
			try {
				var frames = NoteSkinManager.loadFrames(id, category);
				if (frames != null) return frames;
			} catch (error:Dynamic) {
				Logs.warn('Unable to preview $category atlas "$id": ${Std.string(error)}');
			}
		}
		return Paths.getFrames(defaultPath);
	}

	function playFirstAvailable(sprite:FlxSprite, prefixes:Array<String>):Bool {
		for (i in 0...prefixes.length) {
			var animationName = 'preview$i';
			sprite.animation.addByPrefix(animationName, prefixes[i], 24, true);
			var animation = sprite.animation.getByName(animationName);
			if (animation != null && animation.numFrames > 0) {
				sprite.animation.play(animationName, true);
				return true;
			}
		}
		return false;
	}

	function updatePreview() {
		if (notePreview == null || splashPreview == null) return;

		notePreview.frames = loadPreviewFrames(Options.customNoteSkin, 'noteskins', 'game/notes/default');
		splashPreview.frames = loadPreviewFrames(Options.customSplashSkin, 'splashes', 'game/splashes/default');

		var notePrefix = NOTE_PREFIXES[selectedDirection];
		if (modeOption.currentSelection == 1) notePrefix = DIRECTION_NAMES[selectedDirection] + ' hold piece';
		if (!playFirstAvailable(notePreview, [notePrefix])) {
			notePreview.frames = Paths.getFrames('game/notes/default');
			playFirstAvailable(notePreview, [modeOption.currentSelection == 1 ? DIRECTION_NAMES[selectedDirection] + ' hold piece' : NOTE_PREFIXES[selectedDirection]]);
		}
		if (!playFirstAvailable(splashPreview, ['note impact 1 ' + DIRECTION_NAMES[selectedDirection], 'splash ' + DIRECTION_NAMES[selectedDirection]])) {
			splashPreview.frames = Paths.getFrames('game/splashes/default');
			playFirstAvailable(splashPreview, ['note impact 1 ' + DIRECTION_NAMES[selectedDirection], 'splash ' + DIRECTION_NAMES[selectedDirection]]);
		}
	}

	function updateLayout() {
		var width = FlxG.width;
		var height = FlxG.height;
		var leftX = 24.0;
		var panelTop = 104.0;
		var panelHeight = height - panelTop - 34;
		var leftWidth = width * 0.51;
		var rightX = width * 0.56;
		var rightWidth = width - rightX - 24;

		if (this.panelWidth != width || this.panelHeight != height) {
			this.panelWidth = width;
			this.panelHeight = height;
			leftPanel.makeGraphic(Std.int(leftWidth), Std.int(panelHeight), 0x66000000);
			rightPanel.makeGraphic(Std.int(rightWidth), Std.int(panelHeight), 0x66000000);
		}
		leftPanel.setPosition(x + leftX, y + panelTop);
		rightPanel.setPosition(x + rightX, y + panelTop);

		var directionWidth = leftWidth / directionOptions.length;
		for (i in 0...directionOptions.length) {
			var option = directionOptions[i];
			option.scale.set(Math.min(1, directionWidth / 100), Math.min(1, directionWidth / 100));
			option.color = i == selectedDirection ? 0xFFFFFF00 : 0xFFFFFFFF;
			option.x = x + leftX + i * directionWidth + 4;
			option.y = y + panelTop + 4;
		}

		var rightStart = directionOptions.length;
		var rowHeight = (panelHeight - 24) / (length - rightStart);
		var controlScale = Math.min(1, rightWidth / 390);
		for (i in rightStart...length) {
			var option:FlxSprite = members[i];
			option.scale.set(controlScale, controlScale);
			option.x = x + rightX + 18;
			option.y = y + panelTop + 12 + (i - rightStart) * rowHeight;
		}

		var previewX = x + leftX + leftWidth * 0.5;
		var previewY = y + panelTop + panelHeight * 0.57;
		var previewSprite = modeOption.currentSelection == 2 ? splashPreview : notePreview;
		var maxSize = modeOption.currentSelection == 2 ? 190.0 : 150.0;
		var frame = previewSprite.frame;
		if (frame != null) {
			var frameSize = Math.max(frame.frame.width, frame.frame.height);
			if (frameSize > 0) previewSprite.scale.set(maxSize / frameSize, maxSize / frameSize);
		}
		previewSprite.updateHitbox();
		previewSprite.setPosition(previewX - previewSprite.width * 0.5, previewY - previewSprite.height * 0.5);
		notePreview.visible = modeOption.currentSelection != 2;
		splashPreview.visible = modeOption.currentSelection == 2;

		shortcutText.x = x + leftX + 14;
		shortcutText.y = y + height - 31;
		shortcutText.fieldWidth = leftWidth - 28;
	}

	override function update(elapsed:Float) {
		super.update(elapsed);
		if (inputEnabled) {
			if (FlxG.keys.justPressed.R) resetSelection();
			if (FlxG.keys.justPressed.M) {
				modeOption.currentSelection = (modeOption.currentSelection + 1) % 3;
				updatePreview();
			}
			if (FlxG.keys.justPressed.SPACE) replayPreview();
		}
		updateLayout();
		notePreview.update(elapsed);
		splashPreview.update(elapsed);
		shortcutText.update(elapsed);
	}

	override function draw() {
		leftPanel.draw();
		rightPanel.draw();
		super.draw();
		if (notePreview.visible) notePreview.draw();
		if (splashPreview.visible) splashPreview.draw();
		shortcutText.draw();
	}

	override function destroy() {
		super.destroy();
		leftPanel = flixel.util.FlxDestroyUtil.destroy(leftPanel);
		rightPanel = flixel.util.FlxDestroyUtil.destroy(rightPanel);
		notePreview = flixel.util.FlxDestroyUtil.destroy(notePreview);
		splashPreview = flixel.util.FlxDestroyUtil.destroy(splashPreview);
		shortcutText = flixel.util.FlxDestroyUtil.destroy(shortcutText);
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

class NoteDirectionOption extends TextOption {
	var owner:NoteSkinOptions;
	var direction:Int;

	public function new(owner:NoteSkinOptions, direction:Int, text:String, desc:String) {
		this.owner = owner;
		this.direction = direction;
		super(text, desc);
		itemHeight = 44;
	}

	override function changeSelection(change:Int) {
		var next = FlxMath.wrap(direction + change, 0, 3);
		owner.setDirection(next);
		owner.changeSelection(next - owner.curSelected);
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
