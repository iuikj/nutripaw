import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const taskDir = resolve(
  '.trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation',
);
const outputDir = join(taskDir, 'screenshots/web');
const baseUrl = process.env.WEB_PARITY_BASE_URL || 'http://127.0.0.1:5173';
const debugPort = Number(process.env.WEB_PARITY_DEBUG_PORT || 9227);
const viewport = { width: 390, height: 844, deviceScaleFactor: 1 };

mkdirSync(outputDir, { recursive: true });

const chrome = launchChrome();
try {
  await waitForChrome();
  const page = await createPage();
  const cdp = await connectCdp(page.webSocketDebuggerUrl);
  await cdp.send('Page.enable');
  await cdp.send('Runtime.enable');
  await cdp.send('Emulation.setDeviceMetricsOverride', {
    width: viewport.width,
    height: viewport.height,
    deviceScaleFactor: viewport.deviceScaleFactor,
    mobile: true,
  });
  await cdp.send('Page.addScriptToEvaluateOnNewDocument', {
    source: freezeDateSource(),
  });

  await captureAuthenticated(cdp, '/', 'home-initial');
  await captureAuthenticated(cdp, '/calendar', 'calendar-initial');

  await prepareStorage(cdp, true);
  await navigate(cdp, '/recipes');
  await clickByText(cdp, '食材库');
  await delay(500);
  await clickByText(cdp, '新增自定义');
  await delay(900);
  await screenshot(cdp, 'recipes-ingredient-sheet');

  await prepareStorage(cdp, false);
  await navigate(cdp, '/');
  await clickByText(cdp, '日历', { occurrence: 'last' });
  await delay(900);
  await screenshot(cdp, 'auth-drawer');

  await cdp.close();
} finally {
  chrome.kill();
}

function launchChrome() {
  const executable = chromeExecutable();
  const userDataDir = join(taskDir, '.tmp/chrome-web-parity');
  rmSync(userDataDir, { recursive: true, force: true });
  mkdirSync(userDataDir, { recursive: true });

  return spawn(
    executable,
    [
      `--remote-debugging-port=${debugPort}`,
      `--user-data-dir=${userDataDir}`,
      '--headless=new',
      '--disable-gpu',
      '--hide-scrollbars',
      '--no-first-run',
      '--no-default-browser-check',
      'about:blank',
    ],
    { stdio: 'ignore' },
  );
}

function chromeExecutable() {
  const candidates = [
    process.env.CHROME_PATH,
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
    'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  ].filter(Boolean);

  for (const candidate of candidates) {
    if (existsSync(candidate)) {
      return candidate;
    }
  }
  throw new Error('Chrome or Edge executable was not found.');
}

async function waitForChrome() {
  const deadline = Date.now() + 12000;
  while (Date.now() < deadline) {
    try {
      const response = await fetch(`http://127.0.0.1:${debugPort}/json/version`);
      if (response.ok) {
        return;
      }
    } catch {
      // Chrome is still starting.
    }
    await delay(150);
  }
  throw new Error('Timed out waiting for Chrome DevTools.');
}

async function createPage() {
  const response = await fetch(
    `http://127.0.0.1:${debugPort}/json/new?about:blank`,
    { method: 'PUT' },
  );
  if (!response.ok) {
    throw new Error(`Failed to create DevTools page: ${response.status}`);
  }
  return response.json();
}

async function connectCdp(url) {
  const socket = new WebSocket(url);
  const pending = new Map();
  let id = 0;

  await new Promise((resolveOpen, rejectOpen) => {
    socket.addEventListener('open', resolveOpen, { once: true });
    socket.addEventListener('error', rejectOpen, { once: true });
  });

  socket.addEventListener('message', (event) => {
    const payload = JSON.parse(event.data);
    if (!payload.id) {
      return;
    }
    const waiter = pending.get(payload.id);
    if (!waiter) {
      return;
    }
    pending.delete(payload.id);
    if (payload.error) {
      waiter.reject(new Error(payload.error.message));
    } else {
      waiter.resolve(payload.result);
    }
  });

  return {
    send(method, params = {}) {
      const messageId = ++id;
      socket.send(JSON.stringify({ id: messageId, method, params }));
      return new Promise((resolveSend, rejectSend) => {
        pending.set(messageId, { resolve: resolveSend, reject: rejectSend });
      });
    },
    close() {
      socket.close();
    },
  };
}

async function captureAuthenticated(cdp, path, name) {
  await prepareStorage(cdp, true);
  await navigate(cdp, path);
  await screenshot(cdp, name);
}

async function prepareStorage(cdp, authenticated) {
  await navigate(cdp, '/');
  await cdp.send('Runtime.evaluate', {
    expression: `
      localStorage.setItem('pet_app_mock_override', 'true');
      localStorage.setItem('pet_app_mock_mode', 'true');
      localStorage.removeItem('selectedPetMap');
      ${authenticated
        ? `
          localStorage.setItem('access_token', 'mock-access-token-xxxxx');
          localStorage.setItem('refresh_token', 'mock-refresh-token-xxxxx');
        `
        : `
          localStorage.removeItem('access_token');
          localStorage.removeItem('refresh_token');
        `}
      true;
    `,
    awaitPromise: true,
  });
}

async function navigate(cdp, path) {
  const url = `${baseUrl}${path}`;
  await cdp.send('Page.navigate', { url });
  await delay(1500);
  await cdp.send('Runtime.evaluate', {
    expression: 'document.fonts ? document.fonts.ready.then(() => true) : true',
    awaitPromise: true,
  });
  await delay(300);
}

async function clickByText(cdp, text, { occurrence = 'first' } = {}) {
  const expression = `
    (() => {
      const elements = Array.from(document.querySelectorAll('button,a,[role="button"]'));
      const matches = elements.filter((element) =>
        (element.innerText || element.textContent || '').includes(${JSON.stringify(text)})
      );
      const target = ${JSON.stringify(occurrence)} === 'last'
        ? matches[matches.length - 1]
        : matches[0];
      if (!target) return false;
      target.scrollIntoView({ block: 'center', inline: 'center' });
      target.click();
      return true;
    })()
  `;
  const result = await cdp.send('Runtime.evaluate', {
    expression,
    returnByValue: true,
  });
  if (!result.result?.value) {
    throw new Error(`Could not click element containing text: ${text}`);
  }
}

async function screenshot(cdp, name) {
  await delay(500);
  const result = await cdp.send('Page.captureScreenshot', {
    format: 'png',
    fromSurface: true,
    captureBeyondViewport: false,
  });
  writeFileSync(join(outputDir, `${name}.png`), Buffer.from(result.data, 'base64'));
  console.log(`captured ${name}`);
}

function freezeDateSource() {
  return `
    (() => {
      const fixed = new Date('2026-06-20T09:00:00+08:00').valueOf();
      const NativeDate = Date;
      function MockDate(...args) {
        if (this instanceof MockDate) {
          return args.length === 0 ? new NativeDate(fixed) : new NativeDate(...args);
        }
        return args.length === 0
          ? NativeDate(fixed).toString()
          : NativeDate(...args).toString();
      }
      MockDate.UTC = NativeDate.UTC;
      MockDate.parse = NativeDate.parse;
      MockDate.now = () => fixed;
      MockDate.prototype = NativeDate.prototype;
      Object.setPrototypeOf(MockDate, NativeDate);
      globalThis.Date = MockDate;
    })();
  `;
}

function delay(ms) {
  return new Promise((resolveDelay) => setTimeout(resolveDelay, ms));
}
