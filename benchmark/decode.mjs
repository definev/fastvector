// Node 22+. Run with the local service URL printed by flutter run --profile.
import { once } from 'node:events';
import { setTimeout as delay } from 'node:timers/promises';

const url = new URL(process.argv[2]);
if (!['localhost', '127.0.0.1', '[::1]'].includes(url.hostname))
  throw Error('Expected the localhost VM service URL');
url.protocol = 'ws:';
url.pathname = url.pathname.replace(/\/?$/, '/ws');
const ws = new WebSocket(url);
await once(ws, 'open');
let serial = 0;
async function rpc(method, params = {}) {
  const id = ++serial;
  ws.send(JSON.stringify({ jsonrpc: '2.0', id, method, params }));
  const signal = AbortSignal.timeout(30000);
  while (true) {
    const [event] = await once(ws, 'message', { signal });
    const response = JSON.parse(event.data);
    if (response.id !== id) continue;
    if (response.error) throw Error(JSON.stringify(response.error));
    return response.result;
  }
}

const { isolates } = await rpc('getVM');
const isolateId = isolates.find((i) => i.name === 'main').id;
const call = (action, args = {}) =>
  rpc('ext.fastlottie.decode', { isolateId, action, ...args });
const log = (record) => console.log(JSON.stringify(record));
const info = await call('info');
if (!info.profile) throw Error('Run in profile mode');
log({ info });
const snapshot = async () => {
  const { memoryUsage } = await rpc('getAllocationProfile', {
    isolateId, gc: true,
  });
  const { heapUsage, externalUsage } = memoryUsage;
  return { heapUsage, externalUsage };
};

const mode = process.argv[3] ?? 'time';
if (!['time', 'memory'].includes(mode)) throw Error('Expected time or memory');
const suite = process.argv[4] ?? 'original';
const methods = {
  original: ['archive', 'codec', 'filter'],
  threshold: ['archive', 'filter'],
  hybrid: ['archive', 'hybrid'],
}[suite];
if (!methods) throw Error('Expected original, threshold or hybrid');
const original = ['cosmos', 'morph', 'phoenix', 'phoenix4', 'phoenix12'];
const files = suite === 'original' ? original : Object.keys(info.files)
  .filter((file) => suite !== 'threshold' || !['cosmos', 'morph', 'phoenix12'].includes(file));
const counts = { cosmos: 450, morph: 160, phoenix: 60, phoenix4: 18, phoenix12: 8 };
const bursts = { cosmos: 150, morph: 50, phoenix: 20, phoenix4: 10, phoenix12: 6 };
const rounds = 6;
await call('clear');
for (let round = 0; round < rounds; round++) {
  const order = round % 2 ? [...files].reverse() : files;
  for (const file of order) {
    const index = files.indexOf(file);
    await call('status', { message: 'dotLottie • ' + mode + ' ' + (round+1) + '/' + rounds + '\n' + file });
    await delay(100);
    const first = (round + index) % methods.length;
    const sequence = [...methods.slice(first), ...methods.slice(0, first)];
    if (methods.length === 3 && round >= 3) sequence.reverse();
    for (const method of sequence) {
      const test = { file, method };
      const run = (action, count) => call(action, { ...test, count: String(count) });
      if (mode === 'time') {
        const count = counts[file] ?? 24;
        await run('warm', Math.ceil(count / 8));
        log({ ...test, round, ...await run('time', count) });
      } else {
        const count = bursts[file] ?? 12;
        const before = await snapshot();
        const rss = await run('memory', count);
        if (!rss.readings) throw Error("No RSS samples");
        await run('hold', 1);
        const held = await snapshot();
        const { released } = await call('clear');
        if (released !== info.files[file].json) throw Error('Unexpected length');
        const cleared = await snapshot();
        log({ ...test, round, count, ...rss, before, held, cleared });
      }
    }
  }
}
await call('status', { message: 'dotLottie • ' + mode + ' complete' });
ws.close();
