// Spicetify 2.45.1 on Spotify 1.3.3 lacks Spicetify.URI, and CosmosAsync
// fails on https URLs ("Resolver not found!"). This fills in what
// playback-bar-waveform.js needs; Spicetify's own versions win once fixed.
(function shim() {
  if (!window.Spicetify?.CosmosAsync || !Spicetify.Platform?.AuthorizationAPI) return setTimeout(shim, 100);

  Spicetify.URI ??= {
    Type: { TRACK: "track", EPISODE: "episode", ALBUM: "album", ARTIST: "artist", PLAYLIST: "playlist" },
    fromString(uri) {
      const [, type, id] = String(uri).split(":");
      return { type, id };
    },
  };

  const cosmosGet = Spicetify.CosmosAsync.get.bind(Spicetify.CosmosAsync);
  Spicetify.CosmosAsync.get = async (url, ...rest) => {
    try {
      return await cosmosGet(url, ...rest);
    } catch (err) {
      if (!/^https:/.test(url)) throw err;
      const { token } = await Spicetify.Platform.AuthorizationAPI.getState();
      const res = await fetch(url, { headers: { authorization: `Bearer ${token.accessToken}` } });
      if (!res.ok) throw err;
      return res.json();
    }
  };
})();

// Spotify 1.3.6 dropped the classes playback-bar-waveform.js finds the
// playback bar by (".main-nowPlayingBar-center .playback-bar"), and
// Spicetify 2.46.2 doesn't map them back. Put them back on the player
// controls and the progress bar's row, again whenever Spotify re-renders
// them.
(function tagPlaybackBar() {
  if (!document.body) return setTimeout(tagPlaybackBar, 100);

  const tag = () => {
    if (document.querySelector(".main-nowPlayingBar-center .playback-bar")) return;
    const controls = document.querySelector("[data-testid='now-playing-bar'] [data-testid='player-controls']");
    const row = controls?.querySelector(":scope > :has([data-testid='playback-progressbar'])");
    if (!row) return;
    controls.classList.add("main-nowPlayingBar-center");
    row.classList.add("playback-bar");
  };

  new MutationObserver(tag).observe(document.body, { childList: true, subtree: true });
  tag();
})();

// Spotify 1.3.12 moved the progress bar's background colour onto a new
// track element with only a hashed class, which Spicetify doesn't map so
// playback-bar-waveform.js clears the wrong element and a grey box sits
// behind the waveform. Clear the slider areas' parent instead, as
// Konsl/spicetify-extensions#29 does.
(function clearTrackBackground() {
  if (!document.head) return setTimeout(clearTrackBackground, 100);

  const style = document.createElement("style");
  style.textContent = `.main-nowPlayingBar-center .playback-bar :has(> .x-progressBar-sliderArea) { background: none; }`;
  document.head.appendChild(style);
})();

// seekSongKeybinds.js seeks on left/right through Mousetrap, which listens
// on document: by then the track list has moved focus along the row's
// cells. Seek here, in the capture phase, and stop the key before the
// track list or Mousetrap sees it.
(function arrowSeek() {
  if (!window.Spicetify?.Player) return setTimeout(arrowSeek, 100);

  const steps = { ArrowLeft: -5000, ArrowRight: 5000 };
  window.addEventListener("keydown", (e) => {
    const step = steps[e.key];
    if (!step || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return;
    if (e.target.closest?.("input, textarea, [contenteditable]")) return;
    e.preventDefault();
    e.stopPropagation();
    if (step < 0) Spicetify.Player.skipBack(-step);
    else Spicetify.Player.skipForward(step);
  }, true);
})();
