// Browsers: tools/web/bridge.js owns the camera track that the light belongs to. It asks every frame what to do
// (gto_web_frame) and says how it went (gto_web_answer).
#include "../core/gto_core.h"
#include <emscripten/emscripten.h>

namespace gto {
namespace {
bool g_supported = false, g_open = false;
double g_want = 0;
struct WebLight : Light {
    Caps caps() override { return {g_supported, 1, true, "browser camera track"}; }
    Result set(double level) override {
        g_want = level;
        if (level > 0 && !g_open) return {Waiting, ""};
        return {};
    }
};
} // namespace
std::shared_ptr<Light> make_light() { return std::make_shared<WebLight>(); }
} // namespace gto

using gto::Engine;
extern "C" {
EMSCRIPTEN_KEEPALIVE void gto_web_supported(int yes) { gto::g_supported = yes != 0; }
// 0 = nothing on, 1 = a pattern's dark moment, 2 = light, 3 = the made-up light is on
EMSCRIPTEN_KEEPALIVE int gto_web_frame() {
    Engine::get().tick();
    if (Engine::get().state() == gto::Off) return 0;
    if (Engine::get().caps().backend == "test") return 3;
    return gto::g_want > 0 ? 2 : 1;
}
// The camera track is there and lit (code 0), or can't be had
EMSCRIPTEN_KEEPALIVE void gto_web_answer(int code) {
    static const char* const words[] = {"", "this device's cameras have no light that the browser can use", "", "", "another program has the camera",
                                        "the browser ended the camera", "the player did not allow the camera", "the browser could not open the camera"};
    gto::g_open = code == 0;
    Engine::get().answered(code, words[code <= 0 && code >= -7 ? -code : 7]);
    if (code == gto::NotSupported) gto::g_supported = false;
}
// The browser ended the track while the light was on
EMSCRIPTEN_KEEPALIVE void gto_web_lost() {
    gto::g_open = false;
    Engine::get().off(gto::BySystem);
}
EMSCRIPTEN_KEEPALIVE void gto_web_closed() { gto::g_open = false; }
EMSCRIPTEN_KEEPALIVE void gto_web_left() { Engine::get().app_left(); }
}
