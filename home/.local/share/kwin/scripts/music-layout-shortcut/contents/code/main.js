// Meta+Alt+M handled entirely inside KWin: instant, no external script delay.
// Slots are assigned by role, not by order: drift or Spotify takes the
// left-middle slot, lyricsooo top-right, cava bottom-right. Other kitty
// terminals fill whichever slots are still free.
var FLOAT_SLOTS = [[150,290,510,422],[972,40,757,355],[1186,625,612,333]];
var SPOTIFY_FLOAT = [120,240,720,600]; // Spotify minimum size is 800x600-ish; keep it fully on screen
var TILE_SLOTS  = [[56,8,923,1064],[989,8,923,527],[989,545,923,527]];
var busy = false;

function role(w) {
    var c = (w.caption || "").toLowerCase();
    var r = (w.resourceClass || "").toLowerCase();
    if (c.indexOf("drift") >= 0) return "main";
    if (r.indexOf("spotify") >= 0) return "spotify";
    if (c.indexOf("lyricsooo") >= 0) return "lyrics";
    if (c.indexOf("cava") >= 0) return "cava";
    if (r.indexOf("kitty") >= 0) return "kitty";
    return "";
}
function candidates() {
    return workspace.windowList().filter(function (w) {
        return w.normalWindow && role(w) !== "" &&
            (w.desktops.length === 0 || w.desktops.indexOf(workspace.currentDesktop) >= 0);
    });
}
function place(w, s) {
    w.frameGeometry = {x: s[0], y: s[1], width: s[2], height: s[3]};
}
function arrange(wins, floating) {
    var slots = floating ? FLOAT_SLOTS : TILE_SLOTS;
    var used = [false, false, false];
    var rest = [];
    wins.forEach(function (w) {
        var r = role(w);
        if (r === "main") { place(w, slots[0]); used[0] = true; }
        else if (r === "spotify") {
            // Spotify replaces drift on the left when drift is not open.
            var hasDrift = wins.some(function (o) { return role(o) === "main"; });
            if (!hasDrift) { place(w, floating ? SPOTIFY_FLOAT : slots[0]); used[0] = true; }
            else rest.push(w);
        }
        else if (r === "lyrics") { place(w, slots[1]); used[1] = true; }
        else if (r === "cava") { place(w, slots[2]); used[2] = true; }
        else rest.push(w);
    });
    rest.forEach(function (w) {
        for (var i = 0; i < 3; i++) {
            if (!used[i]) { place(w, slots[i]); used[i] = true; break; }
        }
    });
}
function floatAll() {
    callDBus("org.kde.kglobalaccel", "/component/kwin",
             "org.kde.kglobalaccel.Component", "invokeShortcut", "KrohnkiteFloatAll");
}
registerShortcut("MusicLayoutToggle", "Music Layout: Toggle Floating", "Meta+Alt+M", function () {
    if (busy) return;
    busy = true;
    var wins = candidates();
    // Tiling slots are 923 wide; any clearly smaller window means floating.
    // (Spotify cannot shrink below ~800 wide, so do not require all small.)
    var floating = wins.some(function (w) { return w.frameGeometry.width < 850; });
    if (floating) {
        arrange(wins, false);
        floatAll();
    } else {
        floatAll();
        arrange(wins, true);
        var timer = new QTimer();
        timer.singleShot = true;
        timer.interval = 180;
        timer.timeout.connect(function () { arrange(candidates(), true); });
        timer.start();
    }
    var unlock = new QTimer();
    unlock.singleShot = true;
    unlock.interval = 450;
    unlock.timeout.connect(function () { busy = false; });
    unlock.start();
});
