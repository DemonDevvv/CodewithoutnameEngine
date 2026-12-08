import funkin.backend.utils.DiscordUtil;
import funkin.backend.utils.TranslationUtil;

function onGameOver() {
	DiscordUtil.changePresence(TranslationUtil.translate('rpc.gameOver'), TranslationUtil.translate('rpc.song', [PlayState.SONG.meta.displayName, PlayState.difficulty]));
}

function onDiscordPresenceUpdate(e) {
	var data = e.presence;

	if(data.button1Label == null)
		data.button1Label = TranslationUtil.translate('rpc.discordButton');
	if(data.button1Url == null)
		data.button1Url = "https://discord.gg/Y7hCgb27zm";
}

function onPlayStateUpdate() {
	var accuracy = PlayState.instance.accuracy < 0 ? "-%" : Math.round(PlayState.instance.accuracy * 100) + "%";
	var now = Date.now().getTime();
	var songTime = PlayState.instance.inst == null ? 0 : PlayState.instance.inst.time;
	var songLength = PlayState.instance.inst == null ? 0 : PlayState.instance.inst.length;
	DiscordUtil.changePresenceAdvanced({
		details: TranslationUtil.translate('rpc.accuracy', [accuracy]),
		state: TranslationUtil.translate(PlayState.instance.paused ? 'rpc.song-paused' : 'rpc.song', [PlayState.SONG.meta.displayName, PlayState.difficulty]),
		startTimestamp: Std.int((now - songTime) / 1000),
		endTimestamp: Std.int((now + songLength - songTime) / 1000),
		smallImageKey: PlayState.instance.getIconRPC()
	});
}

function onMenuLoaded(name:String) {
	// Name is either "Main Menu", "Freeplay", "Title Screen", "Options Menu", "Credits Menu", "Beta Warning", "Update Available Screen", "Update Screen"
	DiscordUtil.changePresenceSince(TranslationUtil.translate('rpc.menus'), null);
}

function onEditorTreeLoaded(name:String) {
	DiscordUtil.changePresenceSince(TranslationUtil.translate('rpc.' + switch(name) {
		case "Character Editor": 'choosingCharacter';
		case "Chart Editor": 'choosingChart';
		case "Stage Editor": 'choosingStage';
	}), null);
}

function onEditorLoaded(name:String, editingThing:String) {
	DiscordUtil.changePresenceSince(TranslationUtil.translate('rpc.' + switch(name) {
		case "Character Editor": 'editingCharacter';
		case "Chart Editor": 'editingChart';
		case "Stage Editor": 'editingStage';
	}), editingThing);
}