// Browser audio is unlocked synchronously by the user's gesture, before
// Flutter's asynchronous vocabulary/file work. No network speech service.
(() => {
  let context;
  let operation = 0;
  let current;
  let playing = false;
  const cache = new Map();
  const getContext = () => {
    const Constructor = window.AudioContext || window.webkitAudioContext;
    if (!Constructor) throw new Error('Web Audio is unavailable');
    return context || (context = new Constructor());
  };
  const unlock = () => {
    try {
      const audio = getContext();
      if (audio.state !== 'running') audio.resume().catch(console.error);
    } catch (error) { console.error(error); }
  };
  document.addEventListener('pointerdown', unlock, { capture: true });
  document.addEventListener('keydown', unlock, { capture: true });

  const stop = () => {
    ++operation;
    playing = false;
    if (current) {
      const active = current;
      current = undefined;
      active.node.stop();
      active.finish();
    }
  };
  const load = (uri) => {
    if (!uri.startsWith('asset://')) {
      return Promise.reject(new Error('Only bundled audio is supported in the preview'));
    }
    const url = new URL('assets/' + uri.replace('asset://', 'assets/'), document.baseURI).href;
    if (!cache.has(url)) {
      const pending = fetch(url).then(response => {
        if (!response.ok) throw new Error(`Audio file unavailable (${response.status})`);
        return response.arrayBuffer();
      }).then(bytes => getContext().decodeAudioData(bytes));
      cache.set(url, pending);
      pending.catch(() => cache.delete(url));
    }
    return cache.get(url);
  };
  window.sesimAudio = {
    stop,
    get isPlaying() { return playing; },
    async playSequence(uris) {
      stop();
      const id = operation;
      const audio = getContext();
      // Pointer/keyboard capture already invoked resume in the gesture.
      if (audio.state !== 'running') await audio.resume();
      if (id !== operation) return;
      if (audio.state !== 'running') throw new Error('Browser audio is blocked');
      playing = true;
      try {
        // Start all loads together so subsequent clips have no fetch pauses.
        const buffers = await Promise.all(uris.map(load));
        for (const buffer of buffers) {
          if (id !== operation) return;
          await new Promise(resolve => {
            const node = audio.createBufferSource();
            node.buffer = buffer;
            node.connect(audio.destination);
            const active = { node, finish: resolve };
            current = active;
            node.onended = () => {
              if (current === active) current = undefined;
              resolve();
            };
            node.start();
          });
        }
      } finally {
        if (id === operation) playing = false;
      }
    },
  };
})();
