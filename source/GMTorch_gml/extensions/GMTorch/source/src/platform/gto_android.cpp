// Android: CameraManager's torch mode, by AndroidSource/Java/GMTorchLight.java. No camera is opened and no permission needed.
#include "../core/gto_core.h"
#include <jni.h>

namespace gto {
namespace {

JavaVM* g_vm = nullptr;
jclass g_class = nullptr;
bool g_found = false;
int g_levels = 1;

JNIEnv* env() {
    if (!g_vm) return nullptr;
    JNIEnv* e = nullptr;
    if (g_vm->GetEnv(reinterpret_cast<void**>(&e), JNI_VERSION_1_6) == JNI_OK) return e;
    struct Detach { bool on = false; ~Detach() { if (on) g_vm->DetachCurrentThread(); } };
    thread_local Detach d;
    if (g_vm->AttachCurrentThread(&e, nullptr) != JNI_OK) return nullptr;
    d.on = true;
    return e;
}

struct PhoneLight : Light {
    Caps caps() override { return {g_found, g_levels, false, "Android CameraManager"}; }
    Result set(double level) override {
        JNIEnv* e = env();
        if (!e || !g_class) return {NotSupported, "the game has not started yet"};
        jmethodID m = e->GetStaticMethodID(g_class, "set", "(D)Ljava/lang/String;"); // null, or "-4 words"
        auto s = m ? static_cast<jstring>(e->CallStaticObjectMethod(g_class, m, static_cast<jdouble>(level))) : nullptr;
        if (e->ExceptionCheck()) {
            e->ExceptionDescribe();
            e->ExceptionClear();
            return {Failed, "Java error, see logcat"};
        }
        if (!s) return {};
        const char* c = e->GetStringUTFChars(s, nullptr);
        const std::string t = c ? c : "";
        if (c) e->ReleaseStringUTFChars(s, c);
        e->DeleteLocalRef(s);
        if (t.size() < 4) return {Failed, t};
        return {'0' - t[1], t.substr(3)};
    }
};

} // namespace
std::shared_ptr<Light> make_light() { return std::make_shared<PhoneLight>(); }
} // namespace gto

#define GTO_JNI(name) extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_GMTorch_GMTorchLight_##name
GTO_JNI(nativeInit)(JNIEnv* e, jclass c, jboolean found, jint levels) {
    if (!gto::g_class) {
        e->GetJavaVM(&gto::g_vm);
        gto::g_class = static_cast<jclass>(e->NewGlobalRef(c));
    }
    gto::g_levels = levels;
    gto::g_found = found;
}
GTO_JNI(nativeLit)(JNIEnv*, jclass, jboolean on) {
    gto::Engine::get().set_available(true, gto::ByGame, "");
    gto::Engine::get().outside(on);
}
GTO_JNI(nativeTaken)(JNIEnv*, jclass) { gto::Engine::get().set_available(false, gto::ByCamera, "a camera took the light"); }
GTO_JNI(nativeLeft)(JNIEnv*, jclass) { gto::Engine::get().app_left(); }
