// The autotest. A made-up light (torch_test_light) writes down when it was switched, so the patterns are checked on every
// platform. The real light is only asked what it can do, and on a phone it shines for a moment.

function gt_start()
{
    global.gt_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], s: {}, events: [], real: false };
    array_push(global.gt_state.parts, ["the real light", gt_real], ["without a light", gt_none], ["on and off", gt_onoff], ["brightness", gt_levels], ["wrong arguments", gt_arguments],
        ["fast flashes", gt_fast], ["blinking", gt_blink], ["beat", gt_beat], ["SOS", gt_sos], ["Morse", gt_morse], ["own pattern", gt_own], ["for ever", gt_forever], ["slow game", gt_slow],
        ["replacing", gt_replace], ["leaving the app", gt_leave], ["a camera takes it", gt_taken], ["too hot", gt_hot], ["switched off outside", gt_outside], ["old news from outside", gt_stale],
        ["broken", gt_broken], ["callback", gt_callback], ["shutdown", gt_shutdown], ["shining", gt_shine]);
    if (gt_wants("fakelight")) array_push(global.gt_state.parts, ["a phone's browser", gt_browser]);
}
function gt_wants(_word)
{
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos(_word, parameter_string(_i)) > 0) return true;
    return false;
}

/// Call every frame until global.gt_state.done
function gt_step()
{
    var _t = global.gt_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (get_timer() - _t.time < 20000000) return;
            gt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) gt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    _t.frames = 0;
    if (_t.index >= array_length(_t.parts)) { _t.part = ""; _t.done = true; return; }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.s = {};
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}

function gt_log(_line) { array_push(global.gt_state.lines, _line); show_debug_message("GTO: " + _line); }
function gt_ok(_good, _what)
{
    if (_good) { global.gt_state.passed++; return true; }
    global.gt_state.failed++;
    if (global.gt_state.failed - global.gt_state.bad <= 12) gt_log($"  FAILED {global.gt_state.part}: {_what}   [{torch_last_error()}]");
    return false;
}
function gt_same(_value, _expected, _what) { return gt_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
/// A TorchError, with words in torch_last_error when it isn't Ok
function gt_code(_code, _expected, _what) { return gt_ok(_code == _expected && (torch_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }

/// A new made-up light, and the events into global.gt_state.events
function gt_light(_kind = TorchTestLight.OnOff)
{
    gt_code(torch_test_light(_kind), TorchError.Ok, "test_light");
    gt_listen();
}
/// The events go into a new list: late ones of the part before don't get in
function gt_listen()
{
    global.gt_state.events = [];
    torch_set_callback(method({ list: global.gt_state.events }, function(_e) { array_push(list, _e); }));
}
/// How many ms ago this part started
function gt_ms() { return (get_timer() - global.gt_state.time) / 1000; }
/// The events so far are exactly these: [[type, reason], ...]
function gt_heard(_expected, _what)
{
    var _e = global.gt_state.events, _good = array_length(_e) == array_length(_expected), _text = "";
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        _text += $"[{_e[_i].type},{_e[_i].reason}] ";
        if (_good && (_e[_i].type != _expected[_i][0] || _e[_i].reason != _expected[_i][1])) _good = false;
    }
    return gt_ok(_good, $"{_what}: events {_text}, expected {_expected}");
}
/// The made-up light was switched like this: lengths [on, off, on...] in ms, then dark (or still lit). Each change may be this late
function gt_played(_lengths, _what, _late = undefined)
{
    // a browser looks once a frame, and busy machines are late
    _late ??= os_browser == browser_not_a_browser ? 60 : 200;
    var _c = torch_test_get_changes(), _n = array_length(_c) div 2;
    if (!gt_ok(_n >= array_length(_lengths), $"{_what}: {_n} changes, expected {array_length(_lengths)} or more")) return;
    var _at = _c[0], _worst = 0;
    for (var _i = 0; _i < array_length(_lengths); _i++)
    {
        if (!gt_ok((_c[_i * 2 + 1] > 0) == (_i mod 2 == 0), $"{_what}: change {_i} is {_c[_i * 2 + 1]}")) return;
        if (_i > 0) _at += _lengths[_i - 1];
        _worst = max(_worst, abs(_c[_i * 2] - _at)); // always from the start: lateness must not add up
    }
    gt_ok(_worst <= _late, $"{_what}: a change was {_worst} ms away from its time");
    global.gt_state.s.worst = _worst;
}

// ------------------------------------------------------------------------------------------------ the parts

function gt_real()
{
    var _i = torch_get_info(), _phone = os_type == os_ios || os_type == os_android;
    gt_log($"  GMTorch {torch_get_version()}, {_i.backend}: supported {_i.supported}, available {_i.available}, levels {_i.level_count}, asks {_i.needs_permission}");
    gt_same(_i.supported, torch_is_supported(), "info and is_supported");
    gt_ok(_i.backend != "", "a backend has a name");
    if ((!_phone || os_browser != browser_not_a_browser) && !gt_wants("fakelight")) gt_ok(!_i.supported, "no light on a computer");
    gt_ok(_i.supported || !_i.available, "available without a light");
    gt_same(_i.needs_permission, os_browser != browser_not_a_browser, "only browsers ask");
    gt_same(torch_get_state(), TorchState.Off, "state at the start");
    gt_ok(!torch_is_lit(), "lit at the start");
    global.gt_state.real = _i.supported;
}
function gt_none()
{
    if (global.gt_state.real) return;
    gt_code(torch_on(), TorchError.NotSupported, "on");
    gt_code(torch_off(), TorchError.NotSupported, "off");
    gt_code(torch_set_level(0.5), TorchError.NotSupported, "set_level");
    gt_code(torch_play_blink(300, 300, 1), TorchError.NotSupported, "play_blink");
    gt_code(torch_play_sos(1), TorchError.NotSupported, "play_sos");
    gt_code(torch_sync(), TorchError.NotSupported, "sync");
    gt_code(torch_test_event(TorchTestEvent.AppLeft), TorchError.InvalidArgument, "test_event without a test light");
    gt_same(torch_get_state(), TorchState.Off, "state");
    gt_same(array_length(torch_test_get_changes()), 0, "changes without a test light");
}
function gt_onoff()
{
    gt_light();
    var _i = torch_get_info();
    gt_ok(_i.supported && _i.available && !_i.has_levels && _i.level_count == 1, "info of the test light");
    gt_code(torch_off(), TorchError.Ok, "off when off");
    gt_code(torch_on(), TorchError.Ok, "on");
    gt_code(torch_on(), TorchError.Ok, "on again");
    gt_same(torch_get_state(), TorchState.On, "state");
    return function()
    {
        var _s = global.gt_state.s;
        if (!variable_struct_exists(_s, "off"))
        {
            if (gt_ms() < 250) return false;
            gt_ok(torch_is_lit(), "lit");
            gt_heard([[TorchEventType.TurnedOn, TorchReason.Game]], "after on");
            gt_code(torch_off(), TorchError.Ok, "off");
            _s.off = true;
            return false;
        }
        if (gt_ms() < 500) return false;
        gt_ok(!torch_is_lit() && torch_get_state() == TorchState.Off, "dark");
        gt_heard([[TorchEventType.TurnedOn, TorchReason.Game], [TorchEventType.TurnedOff, TorchReason.Game]], "after off");
        gt_same(array_length(torch_test_get_changes()), 4, "switched twice");
        return true;
    };
}
function gt_levels()
{
    gt_light(TorchTestLight.OnOff);
    gt_code(torch_set_level(0.5), TorchError.NotSupported, "a light without levels");
    gt_light(TorchTestLight.Levels);
    var _i = torch_get_info();
    gt_ok(_i.has_levels && _i.level_count == 5, "five levels");
    gt_same(torch_get_level(), 1, "full at first");
    gt_code(torch_set_level(0.5), TorchError.Ok, "set_level");
    gt_same(torch_get_level(), 0.5, "get_level");
    gt_code(torch_set_level(-0.1), TorchError.InvalidArgument, "below 0");
    gt_code(torch_set_level(1.1), TorchError.InvalidArgument, "above 1");
    gt_code(torch_set_level(NaN), TorchError.InvalidArgument, "not a number");
    gt_same(torch_get_level(), 0.5, "wrong values change nothing");
    torch_on();
    return function()
    {
        var _s = global.gt_state.s, _wanted = [0, 1, 0.21];
        if (!variable_struct_exists(_s, "step")) { _s.step = 0; }
        if (gt_ms() < 200 * (_s.step + 1)) return false;
        if (_s.step < 3) { torch_set_level(_wanted[_s.step]); _s.step++; return false; }
        var _c = torch_test_get_changes();
        // 0.5 -> 3 of 5, 0 -> the weakest, 1 -> full, 0.21 -> 2 of 5
        if (gt_same(array_length(_c), 8, "four changes")) gt_ok(abs(_c[1] - 0.6) < 0.001 && abs(_c[3] - 0.2) < 0.001 && _c[5] == 1 && abs(_c[7] - 0.4) < 0.001, $"levels {_c}");
        gt_heard([[TorchEventType.TurnedOn, TorchReason.Game]], "another brightness is no event");
        torch_off();
        return true;
    };
}
function gt_arguments()
{
    gt_light();
    var _bad = TorchError.InvalidArgument;
    gt_code(torch_play_blink(19, 500, 1), _bad, "on too short");
    gt_code(torch_play_blink(500, 0, 1), _bad, "off 0");
    gt_code(torch_play_blink(-5, 500, 1), _bad, "negative");
    gt_code(torch_play_blink(NaN, 500, 1), _bad, "not a number");
    gt_code(torch_play_blink(500, infinity, 1), _bad, "infinity");
    gt_code(torch_play_blink(500, 500, -1), _bad, "count -1");
    gt_code(torch_play_beat(0, 50, 1), _bad, "0 beats");
    gt_code(torch_play_beat(60, 990, 1), _bad, "flash longer than the beat allows");
    gt_code(torch_play_beat(NaN, 50, 1), _bad, "bpm not a number");
    gt_code(torch_play_pattern([], 1), _bad, "empty pattern");
    gt_code(torch_play_pattern([500, 500, 500], 2), _bad, "odd pattern that repeats");
    gt_code(torch_play_pattern([500, 500, 500], 0), _bad, "odd pattern for ever");
    gt_code(torch_play_pattern([500, 5], 1), _bad, "a time too short");
    gt_code(torch_play_pattern(array_create(5000, 500), 1), _bad, "too many times");
    gt_code(torch_play_morse("", 200, 1), _bad, "no text");
    gt_code(torch_play_morse("   ", 200, 1), _bad, "only spaces");
    gt_code(torch_play_morse("a*b", 200, 1), _bad, "no code for *");
    gt_code(torch_play_morse("ñ", 200, 1), _bad, "no code for ñ");
    gt_code(torch_play_morse("😀", 200, 1), _bad, "no code for an emoji");
    gt_code(torch_play_morse("sos", 5, 1), _bad, "unit too short");
    gt_code(torch_play_morse(string_repeat("e", 401), 200, 1), _bad, "text too long");
    gt_code(torch_sync(), _bad, "sync without a pattern");
    gt_code(torch_test_event(77), _bad, "no such event");
    gt_code(torch_test_light(9), _bad, "no such light");
    gt_same(torch_get_state(), TorchState.Off, "nothing started");
    gt_same(array_length(torch_test_get_changes()), 0, "the light was left alone");
}
function gt_fast()
{
    gt_light();
    var _fast = TorchError.TooFast;
    gt_code(torch_play_blink(50, 50, 0), _fast, "10 times a second");
    gt_code(torch_play_blink(100, 200, 4), _fast, "4 flashes in 0.9 s");
    gt_code(torch_play_beat(200, 50, 0), _fast, "200 bpm");
    gt_code(torch_play_morse("5", 150, 1), _fast, "Morse with 150 ms");
    gt_code(torch_play_pattern([1000, 100, 100, 100, 100, 100, 100, 1000, 100, 1000], 1), TorchError.Ok, "a slow pattern with three quick ones");
    gt_code(torch_play_pattern([100, 100, 100, 100, 100, 100, 100, 5000], 0), _fast, "a slow pattern with four quick ones");
    gt_code(torch_play_pattern([100, 100, 100, 400], 0), _fast, "quick ones over the edge of two rounds");
    gt_code(torch_play_blink(100, 100, 3), TorchError.Ok, "only 3 flashes");
    gt_code(torch_play_blink(166, 167, 0), TorchError.Ok, "three a second");
    gt_code(torch_play_beat(180, 50, 0), TorchError.Ok, "180 bpm");
    gt_code(torch_play_morse("SOS 73", 200, 1), TorchError.Ok, "Morse with 200 ms");
    torch_allow_fast_flashes(true);
    gt_code(torch_play_blink(50, 50, 0), TorchError.Ok, "allowed");
    torch_allow_fast_flashes(false);
    gt_code(torch_play_blink(50, 50, 0), _fast, "not allowed any more");
    gt_code(torch_off(), TorchError.Ok, "off");
}
/// Waits for the end of a pattern and compares it
function gt_until_end(_lengths)
{
    global.gt_state.s.lengths = _lengths;
    return function()
    {
        if (torch_get_state() != TorchState.Off) return false;
        // one more look, so that the last event is here too
        if (!variable_struct_exists(global.gt_state.s, "ended")) { global.gt_state.s.ended = gt_ms(); return false; }
        if (gt_ms() < global.gt_state.s.ended + 150) return false;
        var _l = global.gt_state.s.lengths;
        gt_same(array_length(torch_test_get_changes()) div 2, array_length(_l), "number of changes");
        gt_played(_l, "times");
        gt_heard([[TorchEventType.PatternStarted, TorchReason.Game], [TorchEventType.PatternEnded, TorchReason.Finished]], "events");
        if (variable_struct_exists(global.gt_state.s, "worst")) gt_log($"  farthest from its time: {global.gt_state.s.worst} ms");
        return true;
    };
}
function gt_blink()
{
    gt_light();
    gt_code(torch_play_blink(100, 150, 3), TorchError.Ok, "play_blink");
    gt_same(torch_get_state(), TorchState.Pattern, "state");
    return gt_until_end([100, 150, 100, 150, 100, 150]);
}
function gt_beat()
{
    gt_light();
    gt_code(torch_play_beat(150, 80, 8), TorchError.Ok, "play_beat");
    var _l = [];
    repeat (8) array_push(_l, 80, 320);
    return gt_until_end(_l);
}
function gt_sos()
{
    gt_light();
    gt_code(torch_play_sos(1), TorchError.Ok, "play_sos");
    return gt_until_end([200, 200, 200, 200, 200, 200, 600, 200, 600, 200, 600, 200, 200, 200, 200, 200, 200, 1400]);
}
function gt_morse()
{
    gt_light();
    torch_allow_fast_flashes(true);
    var _u = os_browser == browser_not_a_browser ? 60 : 120; // the browser of the tests draws without a graphics card
    gt_code(torch_play_morse("a ?\nK1", _u, 1), TorchError.Ok, "play_morse");
    torch_allow_fast_flashes(false);
    // a = .-   ? = ..--..   k = -.-   1 = .----
    var _l = [1, 1, 3, 7, 1, 1, 1, 1, 3, 1, 3, 1, 1, 1, 1, 7, 3, 1, 1, 1, 3, 3, 1, 1, 3, 1, 3, 1, 3, 1, 3, 7];
    for (var _i = 0; _i < array_length(_l); _i++) _l[_i] *= _u;
    return gt_until_end(_l);
}
function gt_own()
{
    gt_light();
    gt_code(torch_play_pattern([120, 400, 300.5, 250, 80], 1), TorchError.Ok, "play_pattern, last off missing");
    return gt_until_end([120, 400, 300.5, 250, 80, 0]);
}
function gt_forever()
{
    gt_light();
    gt_code(torch_play_blink(70, 280, 0), TorchError.Ok, "play_blink for ever");
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 2600) return false;
        if (!variable_struct_exists(_s, "synced"))
        {
            gt_same(torch_get_state(), TorchState.Pattern, "still going");
            _s.before = array_length(torch_test_get_changes()) div 2;
            gt_ok(_s.before >= 14, $"{_s.before} changes in 2.6 s");
            gt_code(torch_sync(), TorchError.Ok, "sync");
            _s.synced = gt_ms();
            return false;
        }
        if (gt_ms() < _s.synced + 40 || (os_browser != browser_not_a_browser && gt_ms() < _s.synced + 60)) return false;
        if (!variable_struct_exists(_s, "seen")) { gt_ok(torch_is_lit() || gt_ms() > _s.synced + 70, "lit right after sync"); _s.seen = true; torch_off(); }
        if (gt_ms() < _s.synced + 400) return false;
        gt_heard([[TorchEventType.PatternStarted, TorchReason.Game], [TorchEventType.PatternEnded, TorchReason.Game]], "events");
        var _c = torch_test_get_changes();
        gt_same(_c[array_length(_c) - 1], 0, "dark at the end");
        return true;
    };
}
/// The game stands still for 700 ms: the light must not
function gt_slow()
{
    gt_light();
    if (os_browser != browser_not_a_browser) { torch_off(); return; } // a browser's light moves with the frames
    torch_play_blink(100, 250, 3);
    var _until = get_timer() + 800000;
    while (get_timer() < _until) {}
    gt_ok(array_length(torch_test_get_changes()) >= 10, "went on while the game stood still");
    return gt_until_end([100, 250, 100, 250, 100, 250]);
}
function gt_replace()
{
    gt_light();
    torch_on();
    return function()
    {
        var _s = global.gt_state.s;
        if (!variable_struct_exists(_s, "step")) _s.step = 0;
        if (gt_ms() < 200 * (_s.step + 1)) return false;
        var _step = _s.step++;
        switch (_step)
        {
            case 0: torch_play_blink(400, 400, 0); return false;
            case 1: torch_play_blink(500, 500, 0); return false;
            case 2: torch_on(); return false;
            // too quick for the light: nobody hears about what never shone
            case 3: torch_off(); return false;
        }
        var _g = TorchReason.Game;
        gt_heard([[TorchEventType.TurnedOn, _g], [TorchEventType.TurnedOff, _g], [TorchEventType.PatternStarted, _g], [TorchEventType.PatternEnded, _g], [TorchEventType.PatternStarted, _g],
            [TorchEventType.PatternEnded, _g], [TorchEventType.TurnedOn, _g], [TorchEventType.TurnedOff, _g]], "one after the other");
        return true;
    };
}
/// Pattern on, an event from outside, and what the game hears
function gt_interrupted(_event, _reason, _available)
{
    gt_light();
    var _s = global.gt_state.s;
    _s.event = _event;
    _s.reason = _reason;
    _s.available = _available;
    torch_play_blink(300, 300, 0);
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 200) return false;
        if (!variable_struct_exists(_s, "sent")) { gt_code(torch_test_event(_s.event), TorchError.Ok, "test_event"); _s.sent = true; return false; }
        if (gt_ms() < 400) return false;
        gt_same(torch_get_state(), TorchState.Off, "over");
        gt_ok(!torch_is_lit(), "dark");
        var _expected = [[TorchEventType.PatternStarted, TorchReason.Game], [TorchEventType.PatternEnded, _s.reason]];
        if (!_s.available) array_push(_expected, [TorchEventType.AvailableChanged, _s.reason]);
        gt_heard(_expected, "events");
        if (_s.available) { gt_code(torch_on(), TorchError.Ok, "on again"); torch_off(); return true; }
        var _code = _s.reason == TorchReason.InUse ? TorchError.InUse : TorchError.Unavailable, _last = global.gt_state.events[array_length(global.gt_state.events) - 1];
        gt_ok(_last.error == _code && _last.message != "" && !_last.available, "the event says why");
        gt_ok(torch_get_info().supported && !torch_get_info().available, "info");
        gt_code(torch_on(), _code, "on while it is away");
        gt_code(torch_play_sos(1), _code, "a pattern while it is away");
        gt_code(torch_off(), TorchError.Ok, "off is fine");
        torch_test_event(TorchTestEvent.Available);
        gt_ok(torch_get_info().available, "back");
        gt_code(torch_on(), TorchError.Ok, "on after that");
        torch_off();
        return true;
    };
}
function gt_leave() { return gt_interrupted(TorchTestEvent.AppLeft, TorchReason.AppLeft, true); }
function gt_taken() { return gt_interrupted(TorchTestEvent.TakenByCamera, TorchReason.InUse, false); }
function gt_hot() { return gt_interrupted(TorchTestEvent.TooHot, TorchReason.Unavailable, false); }
function gt_outside()
{
    gt_light();
    torch_on();
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 200) return false;
        if (!variable_struct_exists(_s, "sent")) { torch_test_event(TorchTestEvent.SwitchedOff); _s.sent = true; return false; }
        if (gt_ms() < 900) return false;
        gt_same(torch_get_state(), TorchState.Off, "state");
        gt_heard([[TorchEventType.TurnedOn, TorchReason.Game], [TorchEventType.TurnedOff, TorchReason.System]], "events");
        return true;
    };
}
/// The system's news come late: "off" from before must not switch off what the game has just switched on
function gt_stale()
{
    gt_light();
    torch_test_event(TorchTestEvent.SwitchedOff);
    torch_on();
    return function()
    {
        if (gt_ms() < 900) return false;
        gt_ok(torch_is_lit(), "still on");
        gt_heard([[TorchEventType.TurnedOn, TorchReason.Game]], "events");
        torch_off();
        return true;
    };
}
function gt_broken()
{
    gt_light();
    torch_test_event(TorchTestEvent.Broken);
    gt_ok(torch_on() == TorchError.Ok, "on is accepted")    // not gt_code: the light may already have failed on its own thread, which sets last_error;
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 250) return false;
        if (!variable_struct_exists(_s, "again"))
        {
            gt_same(torch_get_state(), TorchState.Off, "state");
            if (gt_heard([[TorchEventType.Failed, TorchReason.Error]], "one event"))
            {
                var _e = global.gt_state.events[0];
                gt_ok(_e.error == TorchError.Failed && string_pos("broken", _e.message) > 0, $"why: {_e.error} {_e.message}");
            }
            gt_ok(torch_last_error() != "", "last_error");
            gt_code(torch_on(), TorchError.Ok, "a second try");
            _s.again = true;
            return false;
        }
        if (gt_ms() < 500) return false;
        gt_ok(torch_is_lit(), "lit now");
        torch_off();
        return true;
    };
}
function gt_callback()
{
    gt_light();
    global.gt_state.s.other = 0;
    torch_set_callback(function(_e) { global.gt_state.s.other++; });
    torch_on();
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 200) return false;
        if (!variable_struct_exists(_s, "cleared"))
        {
            gt_same(_s.other, 1, "the new callback");
            gt_same(array_length(global.gt_state.events), 0, "the old callback");
            torch_clear_callback();
            torch_off();
            _s.cleared = true;
            return false;
        }
        if (gt_ms() < 400) return false;
        gt_same(_s.other, 1, "after clear_callback");
        return true;
    };
}
function gt_shutdown()
{
    gt_light(TorchTestLight.Levels);
    torch_set_level(0.4);
    torch_play_blink(400, 400, 0);
    torch_shutdown();
    gt_same(torch_get_state(), TorchState.Off, "state");
    gt_same(torch_get_info().supported, global.gt_state.real, "the real light again");
    gt_same(torch_get_level(), 1, "level as at the start");
    torch_shutdown(); // twice does no harm
    repeat (20) { torch_test_light(TorchTestLight.OnOff); torch_on(); torch_test_light(TorchTestLight.None); }
    gt_same(torch_get_state(), TorchState.Off, "many lights one after the other");
}
/// On a phone: the real light, half bright, then three flashes
function gt_shine()
{
    var _s = global.gt_state.s;
    if (!global.gt_state.real || os_browser != browser_not_a_browser) return;
    gt_listen();
    if (!torch_get_info().available) { gt_log("  the light can't be used now"); return; }
    if (torch_get_info().has_levels) gt_code(torch_set_level(0.5), TorchError.Ok, "set_level");
    gt_code(torch_on(), TorchError.Ok, "on");
    return function()
    {
        var _s = global.gt_state.s;
        if (gt_ms() < 1200) return false;
        if (!variable_struct_exists(_s, "step"))
        {
            gt_ok(torch_is_lit() && torch_get_state() == TorchState.On, "on after 1.2 seconds");
            gt_code(torch_play_blink(100, 300, 3), TorchError.Ok, "three flashes");
            _s.step = true;
            return false;
        }
        if (torch_get_state() != TorchState.Off || gt_ms() < 2800) return false;
        gt_heard([[TorchEventType.TurnedOn, TorchReason.Game], [TorchEventType.TurnedOff, TorchReason.Game], [TorchEventType.PatternStarted, TorchReason.Game], [TorchEventType.PatternEnded, TorchReason.Finished]],
            "events of the real light");
        return true;
    };
}

/// tools/web/fake_light.js pretends to be a phone: what a game in a phone's browser sees
function gt_browser()
{
    gt_ok(torch_get_info().needs_permission && !torch_get_info().has_levels, "info");
    gt_listen();
    gt_code(torch_on(), TorchError.Ok, "on");
    gt_ok(!torch_is_lit(), "not before the player said yes");
    return function()
    {
        var _s = global.gt_state.s, _g = TorchReason.Game;
        if (!variable_struct_exists(_s, "step")) _s.step = 0;
        if (gt_ms() < 900 * (_s.step + 1)) return false;
        var _step = _s.step++;
        switch (_step)
        {
            case 0:
                gt_ok(torch_is_lit(), "lit: the second camera has the light");
                gt_heard([[TorchEventType.TurnedOn, _g]], "on");
                torch_play_blink(150, 200, 2);
                return false;
            case 1:
                gt_same(torch_get_state(), TorchState.Off, "two flashes");
                gt_heard([[TorchEventType.TurnedOn, _g], [TorchEventType.TurnedOff, _g], [TorchEventType.PatternStarted, _g], [TorchEventType.PatternEnded, TorchReason.Finished]], "blink");
                gt_listen();
                torch_on();
                return false;
            case 2:
                gt_log("lose the track");
                return false;
            case 3:
                gt_same(torch_get_state(), TorchState.Off, "the browser took the camera away");
                gt_heard([[TorchEventType.TurnedOn, _g], [TorchEventType.TurnedOff, TorchReason.System]], "lost");
                gt_listen();
                torch_on();
                return false;
            case 4:
                gt_heard([[TorchEventType.Failed, TorchReason.Error]], "refused");
                if (array_length(global.gt_state.events) == 1) gt_same(global.gt_state.events[0].error, TorchError.PermissionDenied, "why");
                torch_on();
                torch_off(); // before the camera is open
                return false;
        }
        gt_ok(!torch_is_lit() && torch_get_state() == TorchState.Off, "off before it was open");
        return true;
    };
}
