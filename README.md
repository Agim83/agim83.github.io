# Wavelet

An original music-streaming web app, live at https://agim83.github.io/.

- Home, Search, artist, album and playlist pages, plus a library sidebar.
- Player bar with shuffle, repeat (all and one), seek, volume, a queue, and a "now playing" panel with a visualizer.
- Liked Songs and your own playlists (create, rename, delete, add or remove songs), saved in `localStorage`.
- Every artist and song is fictional. The music is composed and synthesized live in the browser with the Web Audio API, from a seed for each track. There are no audio files.
- Keyboard: Space plays or pauses, ←/→ seek, Shift+←/→ go to the previous or next track, M mutes, S toggles shuffle, / opens search.

It's plain HTML, CSS and JS (`index.html`, `app.css`, `app.js`), with no build step.
