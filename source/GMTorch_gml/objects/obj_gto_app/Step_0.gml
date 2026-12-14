if (page == 2) gt_step();
else if (turn < 0 && autotest) { frames++; if (frames > 30) { turn = 0; frames = 0; open_page(order[0]); } exit; } // let the window appear
else if (scene != undefined) scene.step();

if (!autotest)
{
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 60) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / 3), 0, 2));
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (page == 2 && !global.gt_state.done) { frames = 0; exit; }
if (page == 1 && frames == 30) torch_on();
if (frames == 75) shot = ["firefly", "light", "tests"][page];
if (frames < 78 + (os_browser == browser_not_a_browser ? 0 : 90)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
turn++;
if (turn < array_length(order)) { open_page(order[turn]); exit; }
var _t = global.gt_state, _text = $"GMTorch {torch_get_version()}, on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 && _t.passed > 100 ? "PASS" : "FAIL";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
write_log(_text + $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n");
show_debug_message($"GTO: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
turn = 0;
autotest = false;
torch_off();
if (os_browser == browser_not_a_browser) game_end();
