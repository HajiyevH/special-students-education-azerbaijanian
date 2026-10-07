import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

const source = readFileSync(new URL('../../web/audio-preview.js', import.meta.url), 'utf8');
function harness({ hold = false, fail = false } = {}) {
  const listeners = new Map();
  const started = [];
  let requests = 0;
  let resumes = 0;
  class Context {
    state = 'suspended';
    destination = {};
    resume() { resumes++; this.state = 'running'; return Promise.resolve(); }
    decodeAudioData(bytes) { return Promise.resolve(bytes); }
    createBufferSource() {
      return {
        connect() {},
        start() { started.push(this.buffer); if (!hold) queueMicrotask(() => this.onended()); },
        stop() { this.onended(); },
      };
    }
  }
  const window = { AudioContext: Context };
  vm.runInNewContext(source, {
    window, URL, console, setTimeout, clearTimeout,
    document: { baseURI: 'http://localhost:8080/', addEventListener: (type, handler) => listeners.set(type, handler) },
    fetch: async url => { requests++; return { ok: !fail, status: fail ? 404 : 200, arrayBuffer: async () => url }; },
  });
  return { audio: window.sesimAudio, listeners, started, get requests() { return requests; },
    get resumes() { return resumes; }, allowLoad() { fail = false; } };
}
test('pointer and keyboard gestures unlock audio before asynchronous loading', () => {
  const h = harness();
  h.listeners.get('pointerdown')();
  assert.equal(h.resumes, 1);
  assert.equal(h.requests, 0);
  h.listeners.get('keydown')();
  assert.equal(h.resumes, 1);
});
test('sequence preserves order, resolves asset URLs and reuses decoded clips', async () => {
  const h = harness();
  await h.audio.playSequence(['asset://audio/me.mp3', 'asset://audio/eve.mp3']);
  assert.deepEqual(h.started, ['http://localhost:8080/assets/assets/audio/me.mp3', 'http://localhost:8080/assets/assets/audio/eve.mp3']);
  await h.audio.playSequence(['asset://audio/me.mp3']);
  assert.equal(h.requests, 2);
  assert.equal(h.audio.isPlaying, false);
});
test('stop finishes active playback and cancels remaining sentence words', async () => {
  const h = harness({ hold: true });
  const sequence = h.audio.playSequence(['asset://audio/first.mp3', 'asset://audio/second.mp3']);
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(h.started.length, 1);
  h.audio.stop();
  await sequence;
  assert.equal(h.started.length, 1);
  assert.equal(h.audio.isPlaying, false);
});
test('missing audio is reported and does not poison the cache', async () => {
  const h = harness({ fail: true });
  await assert.rejects(h.audio.playSequence(['asset://audio/me.mp3']), /404/);
  assert.equal(h.audio.isPlaying, false);
  h.allowLoad();
  await h.audio.playSequence(['asset://audio/me.mp3']);
  assert.equal(h.requests, 2);
  await assert.rejects(h.audio.playSequence(['file://audio/private.mp3']), /Only bundled/);
});

test('stopping during the word pause prevents the next clip', async () => {
  const h = harness();
  const sequence = h.audio.playSequence(['asset://audio/first.mp3', 'asset://audio/second.mp3']);
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(h.started.length, 1);
  h.audio.stop();
  await sequence;
  assert.equal(h.started.length, 1);
  assert.equal(h.audio.isPlaying, false);
});
