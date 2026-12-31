// Walks through a page in Chrome and saves what it really looks like, so design work is judged by eye.
// Usage: node capture.mjs --url <address or file> --steps <steps.json> --out <folder> [--only desktop,laptop,phone] [--weak true]
// Needs Node 18+ and Google Chrome, no packages. Set CHROME_PATH when Chrome is installed elsewhere.
//
// steps.json: { "mocks": [{ "url": "/api/save", "status": 200, "json": {} }], "steps": [ ... ] }
// A step has a "name" and any of these, applied in this order:
//   reload: true                goto: "#hash or address"    click: "selector"
//   clickAt: [0.05, 0.5] (fractions of the screen)          hover: "selector"
//   fill: ["selector", "text"]  key: "Escape", times: 3
//   eval: "js"                  wait: ms                    expect: "js that must be true"
//   frames: 6, every: 120       a burst of pictures of a motion; one picture when left out
//
// --weak true imitates an old office computer: no graphics card and a slow processor. It measures how smoothly
// each step moves and reports the ones that stutter. The graphics part is only an estimate, not a real old computer.
//
// Without --weak it reports restingLoadPercent: the processor time the page takes when nobody touches it after the
// last step, where 100 is one full core. A page that keeps computers busy while idle needs lighter drawing.
//
// The page gets a synthetic microphone and camera, so no permission prompt appears and nobody is recorded.
// Requests that could change data (anything but GET and HEAD) are blocked unless a mock answers them.
import { spawn } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, "")] = process.argv[i + 1];
if (!args.url || !args.steps || !args.out) {
	console.error("Usage: node capture.mjs --url <address or file> --steps <steps.json> --out <folder> [--only desktop,laptop,phone]");
	process.exit(2);
}
const url = /^[a-z]+:\/\//i.test(args.url) ? args.url : pathToFileURL(resolve(args.url)).href;
const { steps, mocks = [] } = JSON.parse(readFileSync(args.steps, "utf8"));
const outDir = resolve(args.out);
const VIEWPORTS = {
	desktop: { width: 1440, height: 900, thumb: 480, columns: 4 },
	laptop: { width: 1280, height: 680, thumb: 480, columns: 4 },
	phone: { width: 390, height: 844, thumb: 230, columns: 8, mobile: true },
};
const wanted = (args.only || Object.keys(VIEWPORTS).join(",")).split(",");
const unknown = wanted.filter(name => !VIEWPORTS[name]);
if (unknown.length) {
	console.error(`Unknown screen: ${unknown.join(", ")}. Choose from ${Object.keys(VIEWPORTS).join(", ")}.`);
	process.exit(2);
}
const KEYS = { Escape: 27, Tab: 9, Enter: 13, ArrowLeft: 37, ArrowRight: 39, ArrowUp: 38, ArrowDown: 40 };
const CHROME = process.env.CHROME_PATH || {
	darwin: "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
	win32: "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
}[process.platform] || "google-chrome";
const WEAK = args.weak === "true";
const SMOOTH_FPS = 30;
const ANSWER_MS = WEAK ? 30000 : 10000;
const sleep = ms => new Promise(done => setTimeout(done, ms));

// Talks to Chrome through a pipe, so no debugging port is opened.
function launch() {
	const profile = mkdtempSync(join(tmpdir(), "capture-"));
	const chrome = spawn(CHROME, [
		"--headless=new", "--remote-debugging-pipe", `--user-data-dir=${profile}`, "--no-first-run", "--hide-scrollbars", "--mute-audio",
		"--use-fake-ui-for-media-stream", "--use-fake-device-for-media-stream",
		...(WEAK ? ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--disable-gpu-rasterization"] : []), "about:blank",
	], { stdio: ["ignore", "ignore", "ignore", "pipe", "pipe"] });
	const pending = new Map();
	const listeners = [];
	let nextId = 0;
	let rest = "";
	chrome.on("error", error => {
		console.error(`Chrome did not start: ${error.message}. Set CHROME_PATH.`);
		process.exit(1);
	});
	chrome.stdio[4].setEncoding("utf8").on("data", chunk => {
		const parts = (rest + chunk).split("\0");
		rest = parts.pop();
		for (const message of parts.map(part => JSON.parse(part))) {
			if (!message.id) listeners.forEach(listen => listen(message));
			else {
				const waiting = pending.get(message.id);
				pending.delete(message.id);
				if (message.error) waiting?.fail(new Error(message.error.message));
				else waiting?.done(message.result);
			}
		}
	});
	return {
		send: (method, params = {}, sessionId) => new Promise((done, fail) => {
			const id = ++nextId;
			// A step that hangs must be named, not waited for.
			const timer = setTimeout(() => {
				pending.delete(id);
				fail(new Error(`${method} did not answer within ${ANSWER_MS / 1000}s`));
			}, ANSWER_MS);
			pending.set(id, {
				done: result => { clearTimeout(timer); done(result); },
				fail: error => { clearTimeout(timer); fail(error); },
			});
			chrome.stdio[3].write(`${JSON.stringify({ id, method, params, sessionId })}\0`);
		}),
		listen: listener => listeners.push(listener),
		close: async () => {
			const gone = new Promise(done => chrome.once("exit", done));
			chrome.kill();
			await gone;
			rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
		},
	};
}

async function openPage(browser, view) {
	const { targetId } = await browser.send("Target.createTarget", { url: "about:blank" });
	const { sessionId } = await browser.send("Target.attachToTarget", { targetId, flatten: true });
	const send = (method, params) => browser.send(method, params, sessionId);
	const problems = [];
	browser.listen(({ sessionId: from, method, params }) => {
		if (from !== sessionId) return;
		if (method === "Runtime.exceptionThrown") problems.push(`error: ${params.exceptionDetails.exception?.description || params.exceptionDetails.text}`);
		if (method === "Runtime.consoleAPICalled" && params.type === "error") problems.push(`console: ${params.args.map(arg => arg.value ?? arg.description).join(" ")}`);
		if (method === "Fetch.requestPaused") answer(params);
	});

	function answer({ requestId, request }) {
		const header = name => Object.entries(request.headers).find(([key]) => key.toLowerCase() === name)?.[1];
		const allowed = [
			{ name: "Access-Control-Allow-Origin", value: header("origin") || "*" },
			{ name: "Access-Control-Allow-Credentials", value: "true" },
		];
		// Approve the browser's own question first, so the request behind it is mocked or reported too.
		if (request.method === "OPTIONS") {
			send("Fetch.fulfillRequest", {
				requestId,
				responseCode: 204,
				responseHeaders: [
					...allowed,
					{ name: "Access-Control-Allow-Methods", value: header("access-control-request-method") || "*" },
					{ name: "Access-Control-Allow-Headers", value: header("access-control-request-headers") || "*" },
				],
			}).catch(() => {});
			return;
		}
		const mock = mocks.find(item => request.url.includes(item.url) && (!item.method || item.method === request.method));
		if (mock) {
			const body = mock.file ? readFileSync(mock.file) : Buffer.from(JSON.stringify(mock.json ?? {}));
			const type = mock.type || (mock.file ? "application/octet-stream" : "application/json");
			setTimeout(() => send("Fetch.fulfillRequest", {
				requestId,
				responseCode: mock.status || 200,
				responseHeaders: [{ name: "Content-Type", value: type }, ...allowed],
				body: body.toString("base64"),
			}).catch(() => {}), mock.delay || 0);
		} else if (["GET", "HEAD"].includes(request.method)) {
			send("Fetch.continueRequest", { requestId }).catch(() => {});
		} else {
			problems.push(`blocked: ${request.method} ${request.url} (add a mock)`);
			send("Fetch.failRequest", { requestId, errorReason: "BlockedByClient" }).catch(() => {});
		}
	}

	await Promise.all(["Page.enable", "Runtime.enable"].map(method => send(method)));
	await send("Fetch.enable", { patterns: [{ urlPattern: "http*" }] });
	await send("Emulation.setDeviceMetricsOverride", { width: view.width, height: view.height, deviceScaleFactor: 1, mobile: Boolean(view.mobile) });
	// Only one tab is in front, and a page in the background would stop animating.
	await send("Emulation.setFocusEmulationEnabled", { enabled: true });

	const evaluate = async expression => {
		const { result, exceptionDetails } = await send("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true, userGesture: true });
		if (exceptionDetails) throw new Error(exceptionDetails.exception?.description || exceptionDetails.text);
		return result.value;
	};
	// Pictures are impossible until the new page has replaced the old one.
	const load = async (method, params) => {
		const ready = new Promise(done => browser.listen(event => {
			if (event.sessionId === sessionId && event.method === "Page.domContentEventFired") done();
		}));
		const { errorText } = await send(method, params);
		if (errorText) throw new Error(`the page did not open: ${errorText}`);
		await Promise.race([ready, sleep(ANSWER_MS)]);
	};
	const shoot = async () => (await send("Page.captureScreenshot", { format: "jpeg", quality: 88 })).data;
	return { send, evaluate, load, shoot, problems };
}

async function act(page, view, step) {
	const { send, evaluate, load } = page;
	const point = async selector => {
		const spot = await evaluate(`(() => {
			const el = document.querySelector(${JSON.stringify(selector)});
			if (!el) return null;
			el.scrollIntoView({ block: "nearest" });
			const box = el.getBoundingClientRect();
			return box.width ? [box.left + box.width / 2, box.top + box.height / 2] : null;
		})()`);
		if (!spot) throw new Error(`nothing visible matches ${selector}`);
		return spot;
	};
	const press = async ([x, y]) => {
		await send("Input.dispatchMouseEvent", { type: "mouseMoved", x, y });
		for (const type of ["mousePressed", "mouseReleased"]) await send("Input.dispatchMouseEvent", { type, x, y, button: "left", clickCount: 1 });
	};
	if (step.reload) await load("Page.reload");
	if (step.goto?.startsWith("#")) await evaluate(`void (location.hash = ${JSON.stringify(step.goto)})`);
	else if (step.goto) await load("Page.navigate", { url: new URL(step.goto, url).href });
	if (step.click) await press(await point(step.click));
	if (step.clickAt) await press([step.clickAt[0] * view.width, step.clickAt[1] * view.height]);
	if (step.hover) {
		const [x, y] = await point(step.hover);
		await send("Input.dispatchMouseEvent", { type: "mouseMoved", x, y });
	}
	if (step.fill) {
		await press(await point(step.fill[0]));
		await evaluate("document.activeElement.select?.()");
		if (step.fill[1]) await send("Input.insertText", { text: step.fill[1] });
		else for (const type of ["keyDown", "keyUp"]) await send("Input.dispatchKeyEvent", { type, key: "Backspace", code: "Backspace", windowsVirtualKeyCode: 8 });
	}
	for (let i = 0; step.key && i < (step.times || 1); i++) {
		for (const type of ["keyDown", "keyUp"]) await send("Input.dispatchKeyEvent", { type, key: step.key, code: step.key, windowsVirtualKeyCode: KEYS[step.key] });
	}
	if (step.eval) await evaluate(step.eval);
}

// Frames per second and the longest standstill over the next moment.
const measure = (page, ms = 1200) => page.evaluate(`new Promise(done => {
	let frames = 0, longest = 0, last = performance.now(); const from = last;
	const tick = now => { frames++; longest = Math.max(longest, now - last); last = now; if (now - from < ${ms}) requestAnimationFrame(tick); else done({ fps: Math.round(frames * 1000 / (now - from)), longestMs: Math.round(longest) }); };
	requestAnimationFrame(tick);
})`);

// Processor time of every Chrome process while the page is left alone.
async function restingLoad(browser, ms = 3000) {
	const total = async () => (await browser.send("SystemInfo.getProcessInfo")).processInfo.reduce((sum, process) => sum + process.cpuTime, 0);
	await sleep(2000);
	const before = await total(), from = Date.now();
	await sleep(ms);
	return Math.round((await total() - before) * 100000 / (Date.now() - from));
}

// Puts every picture of one screen size on a single sheet, which is quicker to look through.
async function makeSheet(browser, view, shots) {
	const { targetId } = await browser.send("Target.createTarget", { url: "about:blank" });
	const { sessionId } = await browser.send("Target.attachToTarget", { targetId, flatten: true });
	const send = (method, params) => browser.send(method, params, sessionId);
	const columns = Math.min(view.columns, shots.length);
	const html = `<body style="margin:0;padding:8px;background:#777;display:grid;grid-template-columns:repeat(${columns},${view.thumb}px);gap:8px;font:14px sans-serif;color:#fff">${
		shots.map(shot => `<div><div style="overflow:hidden;white-space:nowrap">${shot.file.replace(/[&<]/g, "")}</div><img style="display:block;width:100%" src="data:image/jpeg;base64,${shot.data}"></div>`).join("")}</body>`;
	const { frameTree } = await send("Page.getFrameTree");
	await send("Page.setDocumentContent", { frameId: frameTree.frame.id, html });
	await send("Runtime.evaluate", { expression: "Promise.all([...document.images].map(img => img.decode()))", awaitPromise: true });
	const { cssContentSize } = await send("Page.getLayoutMetrics");
	const clip = { x: 0, y: 0, width: columns * (view.thumb + 8) + 8, height: cssContentSize.height, scale: 1 };
	return (await send("Page.captureScreenshot", { format: "jpeg", quality: 88, clip, captureBeyondViewport: true })).data;
}

async function walk(name) {
	const view = VIEWPORTS[name];
	const browser = launch();
	const report = { screen: name, problems: [] };
	try {
		const page = await openPage(browser, view);
		report.problems = page.problems;
		if (WEAK) await page.send("Emulation.setCPUThrottlingRate", { rate: 4 });
		if (WEAK) report.motion = {};
		await page.load("Page.navigate", { url });
		await sleep(400);
		const shots = [];
		for (const [index, step] of steps.entries()) {
			const label = `${String(index + 1).padStart(2, "0")}-${step.name}`;
			try {
				await act(page, view, step);
			} catch (error) {
				report.problems.push(`${label}: ${error.message}`);
			}
			if (WEAK) {
				const motion = report.motion[label] = await measure(page);
				if (motion.fps < SMOOTH_FPS) report.problems.push(`${label}: stutters on a weak computer, ${motion.fps} frames per second, longest standstill ${motion.longestMs} ms`);
			}
			await sleep(step.wait ?? 0);
			const startedAt = Date.now();
			for (let frame = 0; frame < (WEAK ? 1 : step.frames || 1); frame++) {
				await sleep(Math.max(0, startedAt + frame * (step.every || 120) - Date.now()));
				const at = Date.now() - startedAt;
				shots.push({ file: `${label}${step.frames ? `-${String(at).padStart(4, "0")}ms` : ""}.jpg`, data: await page.shoot() });
			}
			if (step.expect && !(await page.evaluate(`Boolean(${step.expect})`))) report.problems.push(`${label}: expected ${step.expect}`);
			const extra = await page.evaluate("document.documentElement.scrollWidth - innerWidth");
			if (extra > 0) report.problems.push(`${label}: ${extra}px wider than the screen`);
		}
		if (!WEAK) report.restingLoadPercent = await restingLoad(browser);
		report.framesPerSecond = (await measure(page, 1000)).fps;
		const folder = join(outDir, name);
		mkdirSync(folder, { recursive: true });
		shots.forEach(shot => writeFileSync(join(folder, shot.file), Buffer.from(shot.data, "base64")));
		report.sheet = join(outDir, `${name}.jpg`);
		writeFileSync(report.sheet, Buffer.from(await makeSheet(browser, view, shots), "base64"));
	} catch (error) {
		report.problems.push(`stopped: ${error.message}`);
	} finally {
		await browser.close();
	}
	return report;
}

const reports = await Promise.all(wanted.map(walk));
console.log(JSON.stringify(reports, null, 2));
process.exitCode = reports.some(report => report.problems.length) ? 1 : 0;
