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

