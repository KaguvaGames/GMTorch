draw_clear(DEMO_BACK);
if (scene != undefined) scene.draw();
for (var _i = 0; _i < 3; _i++)
{
    var _w = DEMO_W / 3;
    demo_box(_i * _w + 3, 4, _w - 6, 50, _i == page ? #2f6f8f : #26313d);
    demo_text((_i + 0.5) * _w, 15, names[_i], c_white, 1.6, fa_center);
}
if (page == 2)
{
    var _t = global.gt_state, _n = array_length(_t.lines);
    demo_text(24, 70, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : #e07a5f, 1.6);
    for (var _i = max(0, _n - 26); _i < _n; _i++) demo_text(24, 110 + (_i - max(0, _n - 26)) * 22, _t.lines[_i]);
}
else for (var _i = 0; _i < array_length(news); _i++) demo_text(24, 690 - _i * 22, news[_i], merge_color(DEMO_SOFT, DEMO_BACK, _i * 0.25), 1.2);
