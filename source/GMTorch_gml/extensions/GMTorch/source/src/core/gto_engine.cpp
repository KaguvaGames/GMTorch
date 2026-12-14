#include "gto_core.h"
#include <algorithm>
#include <cmath>

namespace gto {

namespace {
constexpr double kNever = 3600000;
constexpr double kSettle = 300; // the system's news about the light come late: believe what is still true after this
constexpr const char* kNoLight = "no light here that a game can use";
Reason reason_of(int code) { return code == InUse ? ByCamera : code == Unavailable ? ByHeat : ByError; }
}

// A light that only remembers
struct Engine::TestLight : Light {
    int levels;
    bool broken = false;
    Clock::time_point begin = Clock::now();
    std::mutex lock;
    std::vector<double> changes;
    explicit TestLight(int n) : levels(n) {}
    Caps caps() override { return {true, levels, false, "test"}; }
    Result set(double level) override {
        std::lock_guard<std::mutex> g(lock);
        if (broken && level > 0) { broken = false; return {Failed, "the test light is broken"}; }
        if (level > 0) level = std::clamp(std::ceil(level * levels), 1.0, static_cast<double>(levels)) / levels;
        if (changes.size() >= 2000) changes.erase(changes.begin(), changes.begin() + 2);
        changes.push_back(std::chrono::duration<double, std::milli>(Clock::now() - begin).count());
        changes.push_back(level);
        return {};
    }
};

Engine& Engine::get() { static Engine* e = new Engine(); return *e; } // never destroyed: the system's news may come late

Light& Engine::current() {
    if (!real) real = make_light();
    if (!light) light = real;
    return *light;
}
Caps Engine::caps() { std::lock_guard<std::mutex> g(m); return current().caps(); }
bool Engine::available() { std::lock_guard<std::mutex> g(m); return current().caps().supported && usable; }
double Engine::level() { std::lock_guard<std::mutex> g(m); return bright; }
int Engine::state() { std::lock_guard<std::mutex> g(m); return st; }
bool Engine::lit() { std::lock_guard<std::mutex> g(m); return st != Off && !waiting && applied > 0; }
std::string Engine::last_error() { std::lock_guard<std::mutex> g(m); return error; }
void Engine::allow_fast(bool a) { std::lock_guard<std::mutex> g(m); fast = a; }
void Engine::listen(std::function<void(const Event&)> f) { std::lock_guard<std::mutex> g(m); listener = std::move(f); }

int Engine::fail(int code, const std::string& why) { error = why; return code; }
void Engine::tell(Event e) {
    e.available = usable && current().caps().supported;
    if (listener) listener(e); // only puts it into ExtensionCore's queue
}

// Can the light be switched on now?
int Engine::ready() {
    if (!current().caps().supported) return fail(NotSupported, kNoLight);
    if (!usable) return unusable == ByCamera ? fail(InUse, "a camera has the light") : fail(Unavailable, "the system holds the light back: the phone may be too hot");
    return Ok;
}

void Engine::begun() {
    announced = true;
    tell({st == On ? TurnedOn : PatternStarted, ByGame, Ok, "", true});
}

// Leaves the state it is in. The thread then does the rest
void Engine::end(State next, Reason why) {
    if (announced) tell({st == On ? TurnedOff : PatternEnded, why, Ok, "", true});
    announced = false;
    st = next;
    ++wish;
    if (waiting) { waiting = false; applied = -1; }
}

void Engine::wake() {
    woken = true;
#ifndef GTO_WEB
    if (!th.joinable()) th = std::thread([this] { run(); });
#endif
    cv.notify_all();
}

int Engine::on() {
    std::lock_guard<std::mutex> g(m);
    if (int e = ready()) return e;
    error.clear();
    if (st == On) return Ok;
    end(On, ByGame);
    wake();
    return Ok;
}
int Engine::off(Reason why) {
    std::lock_guard<std::mutex> g(m);
    if (why == ByGame) {
        if (!current().caps().supported) return fail(NotSupported, kNoLight);
        error.clear();
    }
    if (st == Off) return Ok;
    end(Off, why);
    wake();
    return Ok;
}
int Engine::set_level(double v) {
    std::lock_guard<std::mutex> g(m);
    if (!(v >= 0 && v <= 1)) return fail(InvalidArgument, "level goes from 0 to 1");
    const Caps c = current().caps();
    if (!c.supported) return fail(NotSupported, kNoLight);
    if (c.levels == 1) return fail(NotSupported, "this light has only one brightness");
    error.clear();
    bright = v;
    if (st != Off) wake();
    return Ok;
}
int Engine::play(const Pattern& p, const Result& made) {
    std::lock_guard<std::mutex> g(m);
    if (made.code) return fail(made.code, made.message);
    const Result r = check(p, fast);
    if (r.code) return fail(r.code, r.message);
    if (int e = ready()) return e;
    error.clear();
    end(Playing, ByGame);
    pattern = p;
    start = now();
    wake();
    return Ok;
}
int Engine::sync() {
    std::lock_guard<std::mutex> g(m);
    if (!current().caps().supported) return fail(NotSupported, kNoLight);
    if (st != Playing) return fail(InvalidArgument, "no pattern is running");
    error.clear();
    start = now();
    wake();
    return Ok;
}

void Engine::outside(bool on) {
    std::lock_guard<std::mutex> g(m);
    seen_on = on;
    seen_at = now();
    if (!on && st == On) wake();
}
void Engine::set_available(bool yes, Reason why, const std::string& message) {
    std::lock_guard<std::mutex> g(m);
    if (yes == usable) return;
    usable = yes;
    unusable = why;
    if (!yes && st != Off) {
        end(Off, why);
        wake();
    }
    tell({AvailableChanged, yes ? ByGame : why, yes ? Ok : why == ByCamera ? InUse : Unavailable, message, yes});
}
void Engine::answered(int code, const std::string& message) {
    std::lock_guard<std::mutex> g(m);
    if (!waiting) return;
    waiting = false;
    if (code == Ok) {
        applied_at = now();
        seen_on = true;
        if (st == Playing && !announced) start = applied_at; // the player needed time to say yes
        if (!announced) begun();
    } else {
        st = Off;
        announced = false;
        applied = -1;
        error = message;
        tell({EventFailed, ByError, code, message, true});
    }
    wake();
}

void Engine::run() {
    std::unique_lock<std::mutex> l(m);
    while (!quit) {
        woken = false;
        const double wait = step(l);
        if (wait > 0 && !woken && !quit)
            cv.wait_for(l, std::chrono::duration<double, std::milli>(wait), [this] { return woken || quit; });
    }
}
double Engine::tick() {
    std::unique_lock<std::mutex> l(m);
    double wait = 0;
    for (int i = 0; i < 4 && wait <= 0; ++i) wait = step(l);
    return wait;
}

// One look at what the light should do now. m is held, except while the light is switched. Returns ms until the next look
double Engine::step(std::unique_lock<std::mutex>& l) {
    if (waiting) return kNever;
    const double t = now(), lit_level = std::max(bright, 0.001); // level 0 is the weakest light, not darkness
    double want = 0, next = kNever;
    if (st == On) {
        want = lit_level;
        if (announced && !seen_on) { // the system says it is dark
            const double since = std::max(seen_at, applied_at) + kSettle;
            if (t >= since) {
                end(Off, BySystem);
                applied = 0;
                return 0;
            }
            next = since - t;
        }
    } else if (st == Playing) {
        const Pattern::At a = pattern.at(t - start);
        if (a.done) {
            end(Off, Finished);
            return 0;
        }
        want = a.lit ? lit_level : 0;
        next = std::max(a.next, 0.5);
    }
    if (want == applied) {
        if (want > 0 && !announced) begun(); // it shone already, for the pattern before or for another level
        return next;
    }

    const unsigned asked = wish;
    current();
    const std::shared_ptr<Light> lamp = light;
    l.unlock();
    const Result r = lamp->set(want);
    l.lock();
    if (lamp != light) return 0; // another light since then
    if (r.code == Waiting) {
        waiting = wish == asked;
        applied = waiting ? want : -1;
        return 0;
    }
    if (r.code == Ok) {
        applied = want;
        applied_at = now();
        if (want > 0) {
            seen_on = true;
            if (asked == wish && !announced) begun();
        }
        return 0;
    }
    applied = 0; // dark, or nothing more to try
    if (want > 0 && asked == wish) {
        end(Off, reason_of(r.code));
        error = r.message;
        tell({EventFailed, reason_of(r.code), r.code, r.message, true});
    }
    return 0;
}

// Light out and thread gone
void Engine::forget(std::unique_lock<std::mutex>& l) {
    if (st != Off) end(Off, ByGame);
    quit = true;
    cv.notify_all();
    std::thread t = std::move(th);
    l.unlock();
    if (t.joinable()) t.join();
    l.lock();
    quit = false;
    if (applied != 0 && light) light->set(0);
    applied = 0;
    waiting = false;
    seen_on = true;
}
void Engine::shutdown() {
    std::unique_lock<std::mutex> l(m);
    listener = nullptr;
    forget(l);
    if (test) { test.reset(); light = real; usable = true; }
    bright = 1;
    fast = false;
    error.clear();
}

int Engine::test_light(int kind) {
    std::unique_lock<std::mutex> l(m);
    if (kind < 0 || kind > 2) return fail(InvalidArgument, "light is a TorchTestLight");
    current();
    forget(l);
    test = kind ? std::make_shared<TestLight>(kind == 1 ? 1 : 5) : nullptr;
    if (test) light = test;
    else light = real;
    usable = true; // the real light's news come again with its next change
    bright = 1;
    error.clear();
    return Ok;
}
int Engine::test_event(int what) {
    {
        std::lock_guard<std::mutex> g(m);
        if (!test) return fail(InvalidArgument, "torch_test_light first");
        if (what < 0 || what > 5) return fail(InvalidArgument, "event is a TorchTestEvent");
        error.clear();
        if (what == 5) {
            std::lock_guard<std::mutex> t(test->lock);
            test->broken = true;
        }
    }
    if (what == 0) app_left();
    if (what == 1) outside(false);
    if (what == 2) set_available(false, ByCamera, "a camera took the light");
    if (what == 3) set_available(false, ByHeat, "the phone is too hot");
    if (what == 4) set_available(true, ByGame, "");
    return Ok;
}
std::vector<double> Engine::test_changes() {
    std::shared_ptr<TestLight> t;
    {
        std::lock_guard<std::mutex> g(m);
        t = test;
    }
    if (!t) return {};
    std::lock_guard<std::mutex> g(t->lock);
    return t->changes;
}

} // namespace gto
