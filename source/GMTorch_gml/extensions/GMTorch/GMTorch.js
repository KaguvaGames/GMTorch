/* GMTorch for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js, tools/web/browser.js or the C++ sources, not GMTorch.js.
 *
 * GameMaker's functions pass numbers, strings, and ArrayBuffers (buffer_get_address). Numbers go straight in. Arguments
 * packed by extgen are copied into WebAssembly's memory, results out of it.
 */
var GMTorch_wasm = (function () {
    'use strict';
    var RET = 1024; // bytes copied back for a returned struct: more than the largest one
    var E = null, u8 = null, dv = null, error = '';
    var events = 0, eventsSize = 0;
    var args = 0, argsSize = 0, ret = 0, texts = [];
    var pool = [], queued = 0; // [address, capacity, ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    // What the module needs from JavaScript
    function runtime(memory, hooks) {
        var dec = new TextDecoder('utf-8');
        function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }
        var known = {
            emscripten_get_now: clock,
            clock_time_get: function (id, precision, out) { new DataView(memory()).setBigUint64(out, BigInt(Math.round(clock() * 1e6)), true); return 0; },
            fd_write: function (fd, iov, n, out) {
                var m = memory(), dv = new DataView(m), s = '', total = 0;
                for (var i = 0; i < n; i++) { var p = dv.getUint32(iov + i * 8, true), l = dv.getUint32(iov + i * 8 + 4, true); s += dec.decode(new Uint8Array(m, p, l)); total += l; }
                dv.setUint32(out, total, true); if (s.trim() !== '') console.log('GMTorch: ' + s); return 0;
            },
            proc_exit: function (c) { throw new Error('GMTorch: the WebAssembly module stopped with code ' + c); }
        };
        for (var k in hooks) known[k] = hooks[k];
        // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
        return function (module) {
            var o = {};
            WebAssembly.Module.imports(module).forEach(function (i) {
                if (!o[i.module]) o[i.module] = {};
                if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
            });
            return o;
        };
    }
    var imports = runtime(function () { return E.memory.buffer; }, {
        emscripten_notify_memory_growth: function () { u8 = null; }
    });
    function start(instance) {
        E = instance.exports;
        if (E._initialize) E._initialize();
        ret = E.malloc(8192);
        if (typeof GMTorch_browser !== "undefined") GMTorch_browser.start(E);
    }
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMTorch: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function load(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)));
        } catch (e) {
            // Some browsers refuse to compile on the main thread: torch_is_ready() turns true a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(start); }).catch(failed);
        }
    }

    return {
        load: load,
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            size = Math.min(size, ab.byteLength);
            var r = pool[queued];
            if (!r) r = pool[queued] = [0, 0, null, 0];
            if (r[1] < size || r[0] === 0) {
                if (r[0]) E.free(r[0]);
                r[1] = Math.max(size + (size >> 1), 4096);
                r[0] = E.malloc(r[1]);
            }
            r[2] = ab; r[3] = size;
            queued++;
            E.__EXT_NATIVE__GMTorch_queue_buffer(r[0], size);
            return 1;
        },
        // f(args, length[, result, length]): a packed call
        packed: function (f, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            try {
                var v = rab ? f(args, n, ret, rn) : f(args, n);
                if (rab) this.result(rab, rn);
                return v;
            } finally {
                while (queued > 0) pool[--queued][2] = null;
            }
        },
        // the callbacks that wait: n bytes, or less than 0 when they need a larger buffer
        events: function (ab, size) {
            if (E === null) return 0;
            if (typeof GMTorch_browser !== "undefined") GMTorch_browser.frame(E);
            if (size > eventsSize) { if (events) E.free(events); eventsSize = size; events = E.malloc(size); }
            var n = E.__EXT_NATIVE__GMTorch_invocation_handler(events, size);
            if (n > 0) new Uint8Array(ab, 0, n).set(mem().subarray(events, events + n));
            return n;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        // k: which argument it is. Each has memory of its own, so one call can take several texts
        text: function (s, k) {
            var b = enc.encode(s === undefined || s === null ? '' : String(s)), x = texts[k] || (texts[k] = { p: 0, size: 0 });
            if (x.size <= b.length) { if (x.p) E.free(x.p); x.size = b.length * 2 + 64; x.p = E.malloc(x.size); }
            var m = mem(); m.set(b, x.p); m[x.p + b.length] = 0;
            return x.p;
        }
    };
})();

function __EXT_NATIVE__GMTorch_invocation_handler(b, n) { return GMTorch_wasm.events(b, n); }
function __EXT_NATIVE__torch_get_version() { if (!GMTorch_wasm.ready()) return ''; return GMTorch_wasm.string(GMTorch_wasm.exports().__EXT_NATIVE__torch_get_version()); }
function __EXT_NATIVE__torch_is_supported() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_is_supported(); }
function __EXT_NATIVE__torch_get_info(a, b) { if (!GMTorch_wasm.ready()) return 0; var v = GMTorch_wasm.exports().__EXT_NATIVE__torch_get_info(GMTorch_wasm.ret(), b); GMTorch_wasm.result(a, b); return v; }
function __EXT_NATIVE__torch_last_error() { if (!GMTorch_wasm.ready()) return ''; return GMTorch_wasm.string(GMTorch_wasm.exports().__EXT_NATIVE__torch_last_error()); }
function __EXT_NATIVE__torch_set_callback(b, n) { var e = GMTorch_wasm.exports(); return e === null ? 0 : GMTorch_wasm.packed(e.__EXT_NATIVE__torch_set_callback, b, n); }
function __EXT_NATIVE__torch_clear_callback() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_clear_callback(); }
function __EXT_NATIVE__torch_on() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_on(); }
function __EXT_NATIVE__torch_off() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_off(); }
function __EXT_NATIVE__torch_set_level(a) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_set_level(GMTorch_wasm.num(a)); }
function __EXT_NATIVE__torch_get_level() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_get_level(); }
function __EXT_NATIVE__torch_get_state() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_get_state(); }
function __EXT_NATIVE__torch_is_lit() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_is_lit(); }
function __EXT_NATIVE__torch_play_blink(a, b, c) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_play_blink(GMTorch_wasm.num(a), GMTorch_wasm.num(b), GMTorch_wasm.num(c)); }
function __EXT_NATIVE__torch_play_beat(a, b, c) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_play_beat(GMTorch_wasm.num(a), GMTorch_wasm.num(b), GMTorch_wasm.num(c)); }
function __EXT_NATIVE__torch_sync() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_sync(); }
function __EXT_NATIVE__torch_play_sos(a) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_play_sos(GMTorch_wasm.num(a)); }
function __EXT_NATIVE__torch_play_morse(a, b, c) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_play_morse(GMTorch_wasm.text(a, 0), GMTorch_wasm.num(b), GMTorch_wasm.num(c)); }
function __EXT_NATIVE__torch_play_pattern(b, n) { var e = GMTorch_wasm.exports(); return e === null ? 0 : GMTorch_wasm.packed(e.__EXT_NATIVE__torch_play_pattern, b, n); }
function __EXT_NATIVE__torch_allow_fast_flashes(a) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_allow_fast_flashes(GMTorch_wasm.num(a)); }
function __EXT_NATIVE__torch_shutdown() { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_shutdown(); }
function __EXT_NATIVE__torch_test_light(a) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_test_light(GMTorch_wasm.num(a)); }
function __EXT_NATIVE__torch_test_event(a) { if (!GMTorch_wasm.ready()) return 0; return GMTorch_wasm.exports().__EXT_NATIVE__torch_test_event(GMTorch_wasm.num(a)); }
function __EXT_NATIVE__torch_test_get_changes(a, b) { if (!GMTorch_wasm.ready()) return 0; var v = GMTorch_wasm.exports().__EXT_NATIVE__torch_test_get_changes(GMTorch_wasm.ret(), b); GMTorch_wasm.result(a, b); return v; }
/* The light in a browser belongs to a camera track: it is opened when the light is wanted and closed as soon as it isn't, so the
 * browser's camera sign goes away. The C++ side (src/platform/gto_web.cpp) says every frame what it wants.
 */
var GMTorch_browser = (function () {
    'use strict';
    var NOT_SUPPORTED = -1, IN_USE = -4, DENIED = -6, FAILED = -7;
    var track = null, opening = false, busy = false, lit = false, turn = 0, timer = 0;

    // Desktop browsers also say that they know "torch": only phones and tablets have one
    function phone() {
        var n = navigator;
        if (n.userAgentData && typeof n.userAgentData.mobile === 'boolean' && n.userAgentData.mobile) return true;
        return /Android|iPhone|iPad|iPod/.test(n.userAgent) || (/Macintosh/.test(n.userAgent) && n.maxTouchPoints > 1);
    }
    function supported() {
        try {
            var md = typeof navigator !== 'undefined' && navigator.mediaDevices;
            return !!md && typeof md.getUserMedia === 'function' && phone() && !!md.getSupportedConstraints().torch;
        } catch (e) { return false; }
    }
    function hasLight(t) { try { return !!t && !!t.getCapabilities && !!t.getCapabilities().torch; } catch (e) { return false; } }
    function get(video) { return navigator.mediaDevices.getUserMedia({ audio: false, video: video }).then(function (s) { return s.getVideoTracks()[0]; }); }
    // Phones have several cameras at the back, and only one of them has the light
    function find() {
        return get({ facingMode: { ideal: 'environment' }, width: { ideal: 320 } }).then(function (first) {
            if (hasLight(first)) return first;
            var tried = first.getSettings ? first.getSettings().deviceId : '';
            first.stop();
            return navigator.mediaDevices.enumerateDevices().then(function (list) {
                var rest = list.filter(function (d) { return d.kind === 'videoinput' && d.deviceId && d.deviceId !== tried && !/front|user/i.test(d.label); });
                function next() {
                    if (!rest.length) return null;
                    return get({ deviceId: { exact: rest.shift().deviceId } }).then(function (t) { if (hasLight(t)) return t; t.stop(); return next(); });
                }
                return next();
            });
        });
    }
    function code(e) {
        var n = e && e.name;
        return n === 'NotAllowedError' || n === 'SecurityError' ? DENIED : n === 'NotReadableError' || n === 'AbortError' ? IN_USE : n === 'NotFoundError' || n === 'OverconstrainedError' ? NOT_SUPPORTED : FAILED;
    }
    function light(on) { return track.applyConstraints({ advanced: [{ torch: on }] }); }
    function close(E) {
        turn++;
        opening = busy = lit = false;
        if (track) { track.onended = null; try { track.stop(); } catch (e) { /* gone already */ } }
        track = null;
        E.gto_web_closed();
    }
    function open(E) {
        var mine = ++turn;
        opening = true;
        find().then(function (t) {
            if (mine !== turn) { if (t) t.stop(); return; }
            if (!t) { opening = false; E.gto_web_answer(NOT_SUPPORTED); return; }
            track = t;
            t.onended = function () { if (track === t) { close(E); E.gto_web_lost(); } };
            return light(true).then(function () { if (mine === turn) { opening = false; lit = true; E.gto_web_answer(0); } });
        }).catch(function (e) {
            if (mine !== turn) return;
            close(E);
            E.gto_web_answer(code(e));
        });
    }
    // A light that is on is looked at more often than the game draws, so that a slow frame doesn't swallow a flash
    function look(E) {
        var want = E.gto_web_frame(), on = want === 2, mine = turn;
        if (want !== 0 && !timer) timer = setInterval(function () { look(E); }, 10);
        if (want === 0 && timer) { clearInterval(timer); timer = 0; }
        if (want === 0 || want === 3) { if (track || opening) close(E); return; } // 3: the made-up light
        if (!track && !opening) { open(E); return; }
        if (!track || opening || busy || on === lit) return;
        busy = true;
        function done() { if (mine === turn) { lit = on; busy = false; } }
        light(on).then(done, done);
    }
    return {
        start: function (E) {
            E.gto_web_supported(supported() ? 1 : 0);
            if (typeof document !== 'undefined') document.addEventListener('visibilitychange', function () {
                if (document.hidden) { E.gto_web_left(); if (track || opening) close(E); } // no frames come any more
            });
        },
        frame: look
    };
})();



GMTorch_wasm.load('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', 44850);
