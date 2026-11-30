import assert from 'node:assert/strict';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

// 连接专用的临时测试浏览器，不读取用户日常浏览器的标签页。
const directory = fileURLToPath(new URL('.', import.meta.url));
const welcomeFile = 'sulijoystart.html';
const pages = [welcomeFile, 'sulijoyCommunity.html'];
const targets = await (await fetch('http://127.0.0.1:9337/json/list')).json();
const target = targets.find(item => item.type === 'page');
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise(resolve => socket.addEventListener('open', resolve, { once: true }));
let sequence = 0;
const requests = new Map();
const errors = [];
const externalRequests = [];
socket.addEventListener('message', event => {
  const message = JSON.parse(event.data);
  if (message.id) {
    const request = requests.get(message.id);
    requests.delete(message.id);
    if (message.error) request.reject(new Error(JSON.stringify(message.error)));
    else request.resolve(message.result);
  }
  if (message.method === 'Runtime.exceptionThrown') errors.push(message.params.exceptionDetails.text);
  if (message.method === 'Log.entryAdded' && message.params.entry.level === 'error') errors.push(message.params.entry.text);
  if (message.method === 'Network.requestWillBeSent' && /^https?:/.test(message.params.request.url)) externalRequests.push(message.params.request.url);
});

function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++sequence;
    requests.set(id, { resolve, reject });
    socket.send(JSON.stringify({ id, method, params }));
  });
}

async function evaluate(expression) {
  const result = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
  if (result.exceptionDetails) throw new Error(JSON.stringify(result.exceptionDetails));
  return result.result.value;
}

await send('Page.enable');
await send('Runtime.enable');
await send('Log.enable');
await send('Network.enable');
await send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
await mkdir(`${directory}preview`, { recursive: true });

async function load(file, width, height, insets = [0, 0, 0, 0]) {
  await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 2, mobile: true });
  await send('Page.navigate', { url: new URL(file, import.meta.url).href });
  for (let attempt = 0; attempt < 100; attempt++) {
    if (await evaluate(`document.readyState === 'complete' && !!document.getElementById('sulijoy-continue')`)) break;
    await new Promise(resolve => setTimeout(resolve, 40));
  }
  await evaluate(`(() => {
    const insets = ${JSON.stringify(insets)};
    ['top', 'right', 'bottom', 'left'].forEach((side, index) => {
      document.documentElement.style.setProperty('--sulijoy-safe-' + side, insets[index] + 'px');
    });
    return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
  })()`);
}

const sizes = [
  ['SE-small', 320, 568, [0, 0, 0, 0]],
  ['SE', 375, 667, [0, 0, 0, 0]],
  ['reference', 375, 812, [44, 0, 34, 0]],
  ['notch', 390, 844, [47, 0, 34, 0]],
  ['Pro-Max', 430, 932, [59, 0, 34, 0]],
  ['landscape-SE', 667, 375, [0, 0, 0, 0]],
  ['landscape-notch', 812, 375, [0, 44, 21, 44]],
  ['landscape-Max', 932, 430, [0, 59, 21, 59]],
  ['desktop', 1440, 900, [0, 0, 0, 0]],
];
const checks = [];
for (const file of pages) {
  for (const [name, width, height, insets] of sizes) {
    await load(file, width, height, insets);
    const layout = await evaluate(`(() => {
      const button = document.getElementById('sulijoy-continue');
      const rect = button.getBoundingClientRect();
      const rules = document.getElementById('sulijoy-rules-body');
      const portrait = document.querySelector('.sulijoy-portrait');
      const copy = document.querySelector('.sulijoy-welcome-copy');
      const header = document.querySelector('.sulijoy-community-header');
      const card = document.querySelector('.sulijoy-rules-card');
      return {
        width: innerWidth, height: innerHeight,
        documentWidth: document.documentElement.scrollWidth,
        documentHeight: document.documentElement.scrollHeight,
        button: { x: rect.x, y: rect.y, width: rect.width, height: rect.height, bottom: rect.bottom, right: rect.right },
        buttonVisible: document.elementFromPoint(rect.x + rect.width / 2, rect.y + rect.height / 2)?.closest('button') === button,
        rulesCanScroll: rules ? rules.scrollHeight > rules.clientHeight : false,
        contentClipped: copy ? copy.scrollWidth > copy.clientWidth + 1 : false,
        headerOverlap: header && card ? header.getBoundingClientRect().bottom > card.getBoundingClientRect().top + 1 && innerWidth < innerHeight : false,
        photoHeight: portrait?.clientHeight,
        links: document.querySelectorAll('a').length,
      };
    })()`);
    assert.equal(layout.width, width);
    assert.equal(layout.documentWidth, width, `${file} ${name}: 横向溢出`);
    assert.equal(layout.documentHeight, height, `${file} ${name}: 页面外层溢出`);
    assert.ok(layout.buttonVisible, `${file} ${name}: 按钮被遮挡`);
    assert.ok(layout.button.height >= 44);
    assert.ok(layout.button.bottom <= height - insets[2]);
    assert.ok(layout.button.y >= insets[0]);
    assert.ok(layout.button.x >= insets[3] && layout.button.right <= width - insets[1]);
    assert.equal(layout.contentClipped, false, `${file} ${name}: 文案裁切`);
    assert.equal(layout.headerOverlap, false);
    assert.equal(layout.links, 0);
    checks.push({ file, size: name, ...layout });
    if (['reference', 'SE-small', 'landscape-notch'].includes(name)) {
      const screenshot = await send('Page.captureScreenshot', { format: 'png' });
      await writeFile(`${directory}preview/${file === welcomeFile ? 'welcome' : 'community'}-${name}.png`, Buffer.from(screenshot.data, 'base64'));
    }
  }
}

// 模拟真实宿主接收，验证消息名、载荷、防重入和失败后的显式恢复。
const mock = await send('Page.addScriptToEvaluateOnNewDocument', { source: `
  window.sulijoyTestMessages = [];
  window.webkit = { messageHandlers: {
    sulijoyWelcome: { postMessage(payload) { window.sulijoyTestMessages.push({ handler: 'sulijoyWelcome', payload }); } },
    sulijoyCommunityRules: { postMessage(payload) { window.sulijoyTestMessages.push({ handler: 'sulijoyCommunityRules', payload }); } }
  } };
` });
for (const file of pages) {
  await load(file, 375, 812, [44, 0, 34, 0]);
  const result = await evaluate(`(() => {
    const button = document.getElementById('sulijoy-continue');
    for (let i = 0; i < 10; i++) button.click();
    return { messages: window.sulijoyTestMessages, disabled: button.disabled, busy: button.getAttribute('aria-busy') };
  })()`);
  assert.equal(result.messages.length, 1);
  assert.equal(result.disabled, true);
  assert.equal(result.busy, 'true');
  assert.deepEqual(result.messages[0], file === welcomeFile
    ? { handler: 'sulijoyWelcome', payload: { action: 'Sure', source: 'sulijoyWelcome' } }
    : { handler: 'sulijoyCommunityRules', payload: { action: 'Sure', source: 'sulijoyCommunity' } });
  assert.equal(await evaluate(`window.dispatchEvent(new Event('sulijoy:navigation-failed')); document.getElementById('sulijoy-continue').disabled`), false);
  await evaluate(`window.webkit.messageHandlers.${file === welcomeFile ? 'sulijoyWelcome' : 'sulijoyCommunityRules'}.postMessage = () => { throw new Error('模拟宿主失败'); }; document.getElementById('sulijoy-continue').click();`);
  assert.equal(await evaluate(`document.getElementById('sulijoy-continue').disabled`), false);
}
await send('Page.removeScriptToEvaluateOnNewDocument', { identifier: mock.identifier });

// 断网下以文件方式加载，验证单文件交付、浏览器预览及不写入账号数据。
await send('Network.emulateNetworkConditions', { offline: true, latency: 0, downloadThroughput: 0, uploadThroughput: 0 });
for (const file of pages) {
  await load(file, 375, 812, [44, 0, 34, 0]);
  const preview = await evaluate(`(() => {
    const before = JSON.stringify(localStorage);
    document.getElementById('sulijoy-continue').click();
    return { visible: document.getElementById('sulijoy-status').dataset.visible, text: document.getElementById('sulijoy-status').textContent, storageUnchanged: before === JSON.stringify(localStorage), path: location.pathname };
  })()`);
  assert.equal(preview.visible, 'true');
  assert.ok(preview.text.length > 0);
  assert.equal(preview.storageUnchanged, true);
  assert.ok(preview.path.endsWith(file));
  await evaluate(`new Promise(resolve => setTimeout(resolve, 1000))`);
  assert.equal(await evaluate(`document.getElementById('sulijoy-continue').disabled`), false);
  const restrictions = await evaluate(`(() => {
    const names = ['contextmenu', 'dblclick', 'selectstart', 'dragstart', 'gesturestart'];
    return names.map(name => { const event = new Event(name, { bubbles: true, cancelable: true }); document.body.dispatchEvent(event); return event.defaultPrevented; });
  })()`);
  assert.ok(restrictions.every(Boolean));
  const rect = await evaluate(`(() => { const r = document.getElementById('sulijoy-continue').getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; })()`);
  await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ ...rect, id: 1 }] });
  await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  assert.equal(await evaluate(`document.getElementById('sulijoy-continue').disabled`), true, '手势限制破坏了真实触摸点击');
}

// 用真实触摸手势验证内部滚动，不让正文带动外层与底部按钮。
await load('sulijoyCommunity.html', 320, 568);
const positions = await evaluate(`(() => {
  const rules = document.getElementById('sulijoy-rules-body');
  const rect = rules.getBoundingClientRect();
  return { x: rect.x + rect.width / 2, y: rect.y + rect.height - 40, buttonY: document.getElementById('sulijoy-continue').getBoundingClientRect().y };
})()`);
await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: positions.x, y: positions.y, id: 1 }] });
for (let step = 1; step <= 8; step++) {
  await send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: positions.x, y: positions.y - step * 20, id: 1 }] });
}
await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
await evaluate(`new Promise(resolve => setTimeout(resolve, 250))`);
const scrolling = await evaluate(`({ top: document.getElementById('sulijoy-rules-body').scrollTop, outer: scrollY, buttonY: document.getElementById('sulijoy-continue').getBoundingClientRect().y })`);
assert.ok(scrolling.top > 0, '规则正文无法触摸滚动');
assert.equal(scrolling.outer, 0);
assert.equal(scrolling.buttonY, positions.buttonY);
await load(welcomeFile, 320, 568);
await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: 150, y: 350, id: 1 }] });
await send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: 150, y: 150, id: 1 }] });
await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
assert.equal(await evaluate('scrollY'), 0);

assert.deepEqual(errors, []);
assert.deepEqual(externalRequests, []);
await writeFile(`${directory}preview/sulijoy-verification.json`, JSON.stringify({
  passed: true, engine: 'Chromium', sizes: checks,
  bridgePayloads: 'passed', duplicateClick: 'passed', bridgeFailureRetry: 'passed',
  offline: 'passed', touchClick: 'passed', internalScroll: scrolling,
  externalRequests, errors,
  limitations: '安全区域使用对应机型的 CSS 注入值模拟；iOS 真机、WKWebView 容器和新登录首页路由需要接入后验证。',
}, null, 2));
console.log(`通过：${checks.length} 个页面尺寸组合、两组消息桥、真实触摸点击、内部滚动、离线单文件、异常恢复；无外部请求或控制台错误。`);
socket.close();
