// Meta+Alt+M handled entirely inside KWin: instant, no external script delay.
var FLOAT_SLOTS = [[150,290,510,422],[972,40,757,355],[1186,625,612,333]];
var TILE_SLOTS  = [[56,8,923,1064],[989,8,923,527],[989,545,923,527]];
var busy = false;

function prio(w) {
    var c = (w.caption || "").toLowerCase();
    var r = (w.resourceClass || "").toLowerCase();
    if (c.indexOf("drift") >= 0) return 0;
    if (c.indexOf("lyricsooo") >= 0) return 1;
    if (c.indexOf("cava") >= 0) return 2;
    if (r.indexOf("spotify") >= 0) return 3;
    if (r.indexOf("kitty") >= 0) return 4;
    return 99;
}
function candidates() {
    var wins = workspace.windowList().filter(function (w) {
        return w.normalWindow && prio(w) < 99 &&
            (w.desktops.length === 0 || w.desktops.indexOf(workspace.currentDesktop) >= 0);
    });
    wins.sort(function (a, b) { return prio(a) - prio(b); });
    return wins;
}
function arrange(wins, slots) {
    for (var i = 0; i < wins.length && i < slots.length; i++) {
        var s = slots[i];
        wins[i].frameGeometry = {x: s[0], y: s[1], width: s[2], height: s[3]};
    }
}
function floatAll() {
    callDBus("org.kde.kglobalaccel", "/component/kwin",
             "org.kde.kglobalaccel.Component", "invokeShortcut", "KrohnkiteFloatAll");
}
registerShortcut("MusicLayoutToggle", "Music Layout: Toggle Floating", "Meta+Alt+M", function () {
    if (busy) return;
    busy = true;
    var wins = candidates();
    var small = wins.filter(function (w) { return w.frameGeometry.width < 800; }).length;
    var floating = wins.length > 0 && small >= Math.min(wins.length, 3);
    if (floating) {
        // One glide to tiled slots, then Krohnkite locks them in place.
        arrange(wins, TILE_SLOTS);
        floatAll();
    } else {
        floatAll();
        arrange(wins, FLOAT_SLOTS);
        var timer = new QTimer();
        timer.singleShot = true;
        timer.interval = 180;
        timer.timeout.connect(function () { arrange(candidates(), FLOAT_SLOTS); });
        timer.start();
    }
    busy = false;
});
