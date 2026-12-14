// Node 22+ driver for example/benchmark/style.dart. No npm dependencies.
// Pass the localhost VM service URI printed by flutter run --profile.
import { once } from 'node:events';
import { setTimeout as delay } from 'node:timers/promises';

const suite = process.argv[3] ?? 'all';
if (
  !process.argv[2] ||
  !['all', 'smoke', 'timing', 'memory', 'continuous', 'control', 'stages', 'vector', 'properties', 'stress', 'stress-nocache', 'stress-control', 'properties-raster', 'soak'].includes(suite)
) {
  throw Error(
    'Usage: node benchmark/style.mjs <VM service URI> [all|smoke|timing|memory|continuous|control|stages|vector|properties|stress|stress-nocache|stress-control|properties-raster|soak]',
  );
}
const url = new URL(process.argv[2]);
if (!['localhost', '127.0.0.1', '[::1]'].includes(url.hostname))
  throw Error('Expected a local VM service');
url.protocol = 'ws:';
if (!url.pathname.endsWith('/ws'))
  url.pathname = url.pathname.replace(/\/?$/, '/ws');
const socket = new WebSocket(url);
let serial = 0;
const pending = new Map();
function disconnect(error) {
  for (const request of pending.values()) request.reject(error);
  pending.clear();
}
socket.onclose = ({ code }) => disconnect(Error(`VM service closed (${code})`));
socket.onerror = () => disconnect(Error('VM service socket failed'));
await Promise.race([
  once(socket, 'open'),
  once(socket, 'close').then(() => { throw Error('VM service closed before opening'); }),
]);
socket.onmessage = ({ data }) => {
  const { id, result, error } = JSON.parse(data);
  if (!pending.has(id)) return;
  const { resolve, reject } = pending.get(id);
  pending.delete(id);
  if (error) reject(Error(JSON.stringify(error)));
  else resolve(result);
};
function rpc(method, params = {}) {
  return new Promise((resolve, reject) => {
    if (socket.readyState !== WebSocket.OPEN) throw Error('VM service disconnected');
    const id = ++serial;
    const timeout = setTimeout(() => {
      pending.delete(id);
      reject(Error('Timeout. Keep the Flutter benchmark window visible.'));
    }, 120000);
    pending.set(id, {
      resolve: (data) => {
        clearTimeout(timeout);
        resolve(data);
      },
      reject: (error) => {
        clearTimeout(timeout);
        reject(error);
      },
    });
    socket.send(JSON.stringify({ jsonrpc: '2.0', id, method, params }));
  });
}
const log = (record) => console.log(JSON.stringify(record));
const { isolates } = await rpc('getVM');
const isolateId = isolates.find((i) => i.name === 'main')?.id ?? isolates[0].id;
const bench = (args) => rpc('ext.fastlottie.bench', { isolateId, ...args });
const properties = ['properties', 'stress', 'stress-nocache', 'stress-control', 'properties-raster', 'soak'].includes(suite);
const info = await bench({ action: properties ? 'propertiesInfo' : 'info' });
log({ info, suite });
if (!info.profile) throw Error('Run with --profile');
async function memory() {
  const { memoryUsage, members } = await rpc('getAllocationProfile', {
    isolateId,
    gc: true,
  });
  const counts = {};
  for (const m of members ?? []) {
    const name = m.class.name;
    if (
      [
        'FastLottieComposition',
        'FastLottiePlayer',
        '_Style',
        '_Compiler',
        'Track',
        '_ColorSlot',
        '_PropertyIndex',
        'LottieValue',
        'FastLottieStyle',
        '_RasterEntry',
      ].includes(name)
    ) {
      counts[name] = (counts[name] ?? 0) + m.instancesCurrent;
    }
  }
  const { heapUsage, externalUsage } = memoryUsage;
  return {
    heapUsage,
    externalUsage,
    counts,
    ...(await bench({ action: 'memory' })),
  };
}
async function run(method, slots, frames, source = 0, mode = 'vector', extra = {}) {
  const test = {
    method,
    slots: String(slots),
    frames: String(frames),
    source: String(source),
    mode,
    ...extra,
  };
  const result = await bench(test);
  log({ test, ...result, postGC: await memory() });
  if (result.timings !== frames || result.uniqueIds !== frames)
    throw Error('Incomplete frame timing sample');
  if (method === 'properties') {
    const idle = ['none', 'indexed'].includes(extra.change);
    if (result.accepted !== (idle ? 0 : frames))
      throw Error('Unexpected number of applied styles');
    const index = !['none', 'color'].includes(extra.change);
    if ((result.bindings > 0) !== index)
      throw Error('Unexpected property index');
  }
}
async function clear() {
  await bench({ action: 'clear' });
  log({ cleared: await memory() });
}
await clear();
if (properties) {
  const source = suite.startsWith('stress') ? 1 : 0;
  const mode = suite === 'properties-raster' ? 'raster'
    : suite === 'stress-nocache' ? 'vector-nocache' : 'vector';
  const variants = ['none', 'indexed', 'color', 'opacity', 'scale', 'combined'];
  const order = suite === 'stress-control' ? ['none'] :
    suite === 'soak' ? ['none', 'combined'] :
    mode === 'raster' ? variants.filter(v => v !== 'indexed') : variants;
  const frames = suite === 'soak' ? 3600 : 900;
  for (const change of order) {
    const play = (ticks, phase) =>
      run('properties', 0, ticks, source, mode, { change, phase });
    await play(120, 'warmup');
    await play(frames, 'measure');
    if (suite !== 'soak') await play(frames, 'repeat');
    await delay(1000);
    log({ change, idle: await memory() });
    await clear();
  }
}
if (suite === 'stages') {
  for (const source of ['0', '1']) {
    log({ source, stagesUs: await bench({ action: 'stages', source }) });
    for (const mode of ['vector', 'vector-nocache']) {
      for (const change of ['color', 'opacity', 'scale', 'combined']) {
        const result = await bench({ action: 'stages', source, mode, change });
        log({ source, mode, change, ...result });
      }
    }
  }
}
if (suite === 'smoke') {
  await run('live', 1, 60);
  await run('pool', 0, 60);
}
if (suite === 'all' || suite === 'timing') {
  for (const source of [0, 1]) {
    await run('live', 1, 60, source);
    await run('pool', 0, 60, source);
    await run('playback', 0, 240, source);
    for (const slots of [0, 1, 4]) {
      const order =
        slots === 1 ? ['sync', 'pool', 'live'] : ['live', 'pool', 'sync'];
      for (const method of order) await run(method, slots, 240, source);
    }
    await clear();
  }
}
if (suite === 'all' || suite === 'memory') {
  for (const [method, mode, source] of [
    ['live', 'vector', 0],
    ['pool', 'vector', 0],
    ['live', 'vector', 1],
    ['live', 'raster', 0],
  ]) {
    await run(method, 4, 120, source, mode);
    for (let i = 0; i < 4; i++) await run(method, 4, 600, source, mode);
    await delay(5000);
    log({ idle: await memory() });
    await clear();
  }
}
async function continuous(method, mode, source) {
  // No forced collections or VM RPCs during 3600 ticks (~30 s at 120 Hz).
  const slots = method === 'playback' ? 0 : 4;
  await run(method, slots, 120, source, mode);
  await run(method, slots, 3600, source, mode);
  await delay(5000);
  log({ idle: await memory() });
  await clear();
}
if (suite === 'all' || suite === 'continuous') {
  await continuous('live', 'vector', 0);
  await continuous('live', 'vector', 1);
  await continuous('live', 'raster', 0);
}
if (suite === 'vector') {
  for (const source of [0, 1]) {
    await run('live', 4, 120, source);
    for (let i = 0; i < 3; i++) {
      for (const slots of [0, 1, 4]) await run('live', slots, 240, source);
    }
    await continuous('live', 'vector', source);
  }
}
if (suite === 'all' || suite === 'control') {
  await continuous('pool', 'vector', 0);
  await continuous('pool', 'vector', 1);
  await continuous('playback', 'vector', 1);
  await continuous('playback', 'raster', 0);
}
socket.close();
