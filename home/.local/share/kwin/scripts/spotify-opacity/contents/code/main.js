// Spotify transparan 80% tanpa Force rule dan tanpa blur paksa (aeby, 2026-12-26)
function isSpotify(w) {
    var r = (w.resourceClass || "").toLowerCase();
    var n = (w.resourceName || "").toLowerCase();
    var d = (w.desktopFileName || "").toLowerCase();
    return r.indexOf("spotify") >= 0 || n.indexOf("spotify") >= 0 || d.indexOf("spotify") >= 0;
}
function applyOpacity(w) {
    if (isSpotify(w)) {
        w.opacity = 0.8;
    }
}
workspace.windowList().forEach(applyOpacity);
workspace.windowAdded.connect(applyOpacity);
