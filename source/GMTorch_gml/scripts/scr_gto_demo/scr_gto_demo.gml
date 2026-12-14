// The demo's pages: Firefly, a tiny game with the phone's light, and the light with all its buttons. obj_gto_app shows one at a time.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro DEMO_BACK #101821
#macro DEMO_PANEL #1f2833
#macro DEMO_TEXT #dce6f0
#macro DEMO_SOFT #8fa3b8
#macro DEMO_HOT #ffd166
#macro DEMO_GOOD #81c995

function demo_text(_x, _y, _text, _color = DEMO_TEXT, _scale = 1, _align = fa_left)
{
    draw_set_halign(_align);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_color(c_white);
}
/// A button on the screen: true when it was clicked or touched just now
function demo_click(_x, _y, _w, _h, _text, _on = true)
{
    var _over = _on && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    demo_box(_x, _y, _w, _h, _over && mouse_check_button(mb_left) ? #3f5f80 : #2b3b4d);
    demo_text(_x + _w / 2, _y + _h / 2 - 13, _text, _on ? DEMO_TEXT : #566577, 1.6, fa_center);
    return _over && mouse_check_button_pressed(mb_left);
}
/// A light with a glow, strong from 0 to 1
function demo_glow(_x, _y, _r, _strong, _color)
{
    gpu_set_blendmode(bm_add);
    for (var _i = 8; _i > 0; _i--)
    {
        draw_set_alpha(0.07 * _strong);
        draw_circle_color(_x, _y, _r * (1 + _i * 0.45), _color, c_black, false);
    }
    gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);
    draw_circle_color(_x, _y, _r, merge_color(#3a4632, _color, _strong), merge_color(#232b20, _color, _strong), false);
}
/// Without a real light the demo uses the made-up one: the same calls, and the screen shows what it does
function demo_stand_in()
{
    if (!torch_is_supported()) torch_test_light(TorchTestLight.Levels);
}

// ------------------------------------------------------------------------------------------------ Firefly

#macro FF_SHORT 200
#macro FF_LONG 650
#macro FF_GAP 300
#macro FF_BORDER 400 // a press this long counts as long

/// The firefly blinks short and long with the phone's light; the player answers with a finger, and the light answers back
function DemoFirefly() constructor
{
    demo_stand_in();
    sequence = [];
    answer = [];
    best = 0;
    state = "wait"; // wait, show, listen, right, wrong
    timer = 60;
    pressed_at = -1;
    glow = 0;

    static show = function()
    {
        var _times = [];
        for (var _i = 0; _i < array_length(sequence); _i++) array_push(_times, sequence[_i] ? FF_LONG : FF_SHORT, FF_GAP);
        torch_play_pattern(_times, 1);
        answer = [];
        state = "show";
        timer = 20;
    };
    static step = function()
    {
        glow = lerp(glow, torch_is_lit(), 0.35);
        timer--;
        switch (state)
        {
            case "wait":
                if (timer > 0) break;
                if (array_length(sequence) == 0) repeat (2) array_push(sequence, irandom(1));
                show();
                break;
            case "show": // the pattern ends by itself
                if (timer <= 0 && torch_get_state() == TorchState.Off) { state = "listen"; pressed_at = -1; }
                break;
            case "listen":
                if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60) { pressed_at = current_time; torch_on(); }
                if (pressed_at >= 0 && !mouse_check_button(mb_left))
                {
                    var _long = current_time - pressed_at > FF_BORDER;
                    pressed_at = -1;
                    torch_off();
                    array_push(answer, _long);
                    var _n = array_length(answer);
                    if (sequence[_n - 1] != _long) { state = "wrong"; timer = 70; }
                    else if (_n == array_length(sequence)) { best = max(best, _n); array_push(sequence, irandom(1)); state = "right"; timer = 60; }
                }
                break;
            case "right": case "wrong": // nobody loses: the firefly says it again
                if (timer <= 0) show();
                break;
        }
    };
    static draw = function()
    {
        demo_glow(DEMO_W / 2, 300, 70, glow, state == "listen" ? #7fd1ff : DEMO_HOT);
        draw_set_color(#0b1017);
        draw_ellipse(DEMO_W / 2 - 34, 205, DEMO_W / 2 + 34, 250, false);
        draw_line_width(DEMO_W / 2 - 14, 212, DEMO_W / 2 - 34, 176, 4);
        draw_line_width(DEMO_W / 2 + 14, 212, DEMO_W / 2 + 34, 176, 4);
        draw_set_color(c_white);
        var _say = { wait: "", show: "Look at the light...", listen: "Say it back: short and long presses, anywhere", right: "Yes!", wrong: "Almost. Look again" };
        demo_text(DEMO_W / 2, 470, _say[$ state], state == "right" ? DEMO_GOOD : DEMO_TEXT, 2.4, fa_center);
        var _n = array_length(sequence), _shown = state == "right" ? _n - 1 : _n, _x = DEMO_W / 2 - _shown * 30;
        for (var _i = 0; _i < _shown; _i++)
        {
            var _done = _i < array_length(answer) && answer[_i] == sequence[_i], _w = _done ? (sequence[_i] ? 44 : 14) : 14;
            demo_box(_x + _i * 60 + 30 - _w / 2, 550, _w, 14, _done ? DEMO_GOOD : #33414f);
        }
        demo_text(DEMO_W / 2, 600, best > 0 ? $"Longest: {best}" : "", DEMO_SOFT, 1.6, fa_center);
    };
    static clean = function() { torch_off(); };
}

// ------------------------------------------------------------------------------------------------ the light with its buttons

function DemoLight() constructor
{
    demo_stand_in();
    note = "";
    glow = 0;
    static act = function(_code, _what) { note = _code == TorchError.Ok ? _what : $"{_what}: {torch_last_error()}"; };
    static step = function() { glow = lerp(glow, torch_is_lit() ? max(0.25, torch_get_level()) : 0, 0.4); };
    static draw = function()
    {
        var _info = torch_get_info();
        demo_glow(220, 250, 70, glow, DEMO_HOT);
        demo_text(420, 90, _info.backend == "test" ? "No light here: the made-up one stands in" : $"Light: {_info.backend}", DEMO_TEXT, 1.6);
        demo_text(420, 125, $"{_info.available ? "free" : "not free"}, {_info.level_count == 1 ? "one brightness" : (_info.level_count == 0 ? "any brightness" : string(_info.level_count) + " levels")}", DEMO_SOFT, 1.4);
        if (demo_click(420, 180, 180, 70, "On")) act(torch_on(), "On");
        if (demo_click(620, 180, 180, 70, "Off")) act(torch_off(), "Off");
        for (var _i = 1; _i <= 4; _i++) if (demo_click(420 + (_i - 1) * 200, 270, 180, 70, $"{_i * 25}%", _info.has_levels)) act(torch_set_level(_i / 4), $"Brightness {_i * 25}%");
        if (demo_click(420, 360, 180, 70, "Blink")) act(torch_play_blink(250, 250, 0), "Blink until off");
        if (demo_click(620, 360, 180, 70, "SOS")) act(torch_play_sos(0), "SOS until off");
        if (demo_click(820, 360, 180, 70, "Hello")) act(torch_play_morse("HELLO", 200, 1), "HELLO in Morse code");
        if (demo_click(1020, 360, 180, 70, "3 x")) act(torch_play_pattern([600, 200, 200, 200, 200], 1), "Long, short, short");
        if (demo_click(420, 450, 180, 70, "Beat 120")) act(torch_play_beat(120, 70, 0), "120 beats per minute");
        if (demo_click(620, 450, 180, 70, "Beat 170")) act(torch_play_beat(170, 70, 0), "170 beats per minute");
        if (demo_click(820, 450, 180, 70, "Beat is now")) act(torch_sync(), "In line with your finger");
        demo_text(420, 560, note, DEMO_TEXT, 1.6);
        demo_text(60, 605, "Don't look into the light, and don't shine it into eyes. Flashing light can cause seizures.", DEMO_SOFT, 1.4);
    };
    static clean = function() { torch_off(); };
}
