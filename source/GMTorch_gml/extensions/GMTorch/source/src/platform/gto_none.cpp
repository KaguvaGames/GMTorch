// Windows, macOS, Linux: no light
#include "../core/gto_core.h"
namespace gto {
namespace {
struct NoLight : Light {
    Caps caps() override { return {false, 1, false, "none"}; }
    Result set(double) override { return {NotSupported, "no light here that a game can use"}; }
};
} // namespace
std::shared_ptr<Light> make_light() { return std::make_shared<NoLight>(); }
} // namespace gto
