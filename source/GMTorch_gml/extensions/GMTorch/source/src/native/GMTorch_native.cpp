// GMTorch extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMTorch_native.h"
#include "gto_core.h"

using gto::Engine;
using gto::Pattern;

std::string torch_get_version() { return "1.0.0"; }
bool torch_is_supported() { return Engine::get().caps().supported; }
gm_structs::TorchInfo torch_get_info() {
    const gto::Caps c = Engine::get().caps();
    gm_structs::TorchInfo i{};
    i.supported = c.supported;
    i.available = Engine::get().available();
    i.has_levels = c.supported && c.levels != 1;
    i.level_count = c.supported ? c.levels : 0;
    i.needs_permission = c.asks;
    i.backend = c.backend;
    return i;
}
std::string torch_last_error() { return Engine::get().last_error(); }

void torch_set_callback(const gm::wire::GMFunction& callback) {
    Engine::get().listen([cb = callback](const gto::Event& e) {
        gm_structs::TorchEvent g{};
        g.type = static_cast<gm_enums::TorchEventType>(e.type);
        g.reason = static_cast<gm_enums::TorchReason>(e.reason);
        g.error = e.error;
        g.message = e.message;
        g.available = e.available;
        cb.call(g);
    });
}
void torch_clear_callback() { Engine::get().listen(nullptr); }

std::int32_t torch_on() { return Engine::get().on(); }
std::int32_t torch_off() { return Engine::get().off(); }
std::int32_t torch_set_level(double level) { return Engine::get().set_level(level); }
double torch_get_level() { return Engine::get().level(); }
std::int32_t torch_get_state() { return Engine::get().state(); }
bool torch_is_lit() { return Engine::get().lit(); }

std::int32_t torch_play_blink(double on_ms, double off_ms, std::int32_t count) { return Engine::get().play({{on_ms, off_ms}, count}); }
std::int32_t torch_play_beat(double bpm, double flash_ms, std::int32_t count) {
    if (!(bpm >= 1 && bpm <= 1200)) return Engine::get().play({}, {gto::InvalidArgument, "bpm goes from 1 to 1200"});
    const double beat = 60000 / bpm;
    if (!(flash_ms >= gto::kShortest && flash_ms <= beat - gto::kShortest))
        return Engine::get().play({}, {gto::InvalidArgument, "flash_ms: at least 20, and at least 20 less than a beat"});
    return Engine::get().play({{flash_ms, beat - flash_ms}, count});
}
std::int32_t torch_sync() { return Engine::get().sync(); }
std::int32_t torch_play_sos(std::int32_t count) {
    // sent as one sign: no longer pauses between its letters
    Pattern p;
    for (int i = 0; i < 9; ++i) {
        p.ms.push_back(i / 3 == 1 ? 600 : 200);
        p.ms.push_back(i == 8 ? 1400 : 200);
    }
    p.count = count;
    return Engine::get().play(p);
}
std::int32_t torch_play_morse(std::string_view text, double unit_ms, std::int32_t count) {
    Pattern p;
    const gto::Result r = gto::morse(std::string(text), unit_ms, p);
    p.count = count;
    return Engine::get().play(p, r);
}
std::int32_t torch_play_pattern(const std::vector<double>& times, std::int32_t count) { return Engine::get().play({times, count}); }
void torch_allow_fast_flashes(bool allow) { Engine::get().allow_fast(allow); }
void torch_shutdown() { Engine::get().shutdown(); }

std::int32_t torch_test_light(std::int32_t light) { return Engine::get().test_light(light); }
std::int32_t torch_test_event(std::int32_t event) { return Engine::get().test_event(event); }
std::vector<double> torch_test_get_changes() { return Engine::get().test_changes(); }
