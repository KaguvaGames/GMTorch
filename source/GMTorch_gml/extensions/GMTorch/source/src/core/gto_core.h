// The light and its patterns: the same on every platform. The platform only switches a light (Light).
#pragma once
#include <chrono>
#include <condition_variable>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace gto {

// The values of spec.gmidl
enum Code { Ok = 0, NotSupported = -1, InvalidArgument = -2, TooFast = -3, InUse = -4, Unavailable = -5, PermissionDenied = -6, Failed = -7, Waiting = 1 };
enum State { Off = 0, On = 1, Playing = 2 };
enum EventType { TurnedOn, TurnedOff, PatternStarted, PatternEnded, EventFailed, AvailableChanged };
enum Reason { ByGame, Finished, AppLeft, ByCamera, ByHeat, BySystem, ByError };

struct Event { EventType type; Reason reason = ByGame; int error = Ok; std::string message; bool available = true; };
struct Result { int code = Ok; std::string message; };
struct Caps { bool supported = false; int levels = 1; bool asks = false; std::string backend; }; // levels: 0 = any value

struct Light {
    virtual ~Light() = default;
    virtual Caps caps() = 0;
    // 0 = off. Called on the engine's thread, one at a time. Waiting: Engine::answered comes later (browsers)
    virtual Result set(double level) = 0;
};
std::shared_ptr<Light> make_light(); // the platform's: src/platform

// Light and dark in turns, starting with light
struct Pattern {
    std::vector<double> ms;
    int count = 0; // 0 = for ever
    struct At { bool lit = false, done = false; double next = 0; }; // next: ms until it changes
    At at(double t) const;
};
Result check(const Pattern& p, bool fast); // is it one that can be played?
Result morse(const std::string& text, double unit, Pattern& out);
constexpr double kShortest = 20, kLongest = 3600000;

class Engine {
public:
    static Engine& get();
    Caps caps();
    bool available();
    int on();
    int off(Reason why = ByGame);
    int set_level(double v);
    double level();
    int state();
    bool lit();
    int play(const Pattern& p, const Result& made = {});
    int sync();
    void allow_fast(bool a);
    void listen(std::function<void(const Event&)> f);
    std::string last_error();
    void shutdown();

    // the platform's news, from any thread
    void app_left() { off(AppLeft); }
    void outside(bool on); // the light's real state, as the system tells it
    void set_available(bool yes, Reason why, const std::string& message);
    void answered(int code, const std::string& message); // after Waiting

    int test_light(int kind);
    int test_event(int what);
    std::vector<double> test_changes();

    double tick(); // browsers: every frame instead of the thread. Returns ms until something changes

private:
    using Clock = std::chrono::steady_clock;
    struct TestLight;
    std::mutex m;
    std::condition_variable cv;
    std::thread th;
    bool quit = false, woken = false;
    std::shared_ptr<Light> real, light;
    std::shared_ptr<TestLight> test;

    State st = Off;
    bool announced = false; // the game knows that it started
    Pattern pattern;
    double start = 0, bright = 1, applied = 0, applied_at = 0; // applied: -1 = unknown
    unsigned wish = 0; // counts what the game asked for
    bool waiting = false;
    bool usable = true;
    Reason unusable = ByHeat;
    bool seen_on = true;
    double seen_at = 0;
    bool fast = false;
    std::string error;
    std::function<void(const Event&)> listener;
    const Clock::time_point zero = Clock::now();

    // all of these with m held
    double now() const { return std::chrono::duration<double, std::milli>(Clock::now() - zero).count(); }
    Light& current();
    int fail(int code, const std::string& why);
    int ready();
    void begun();
    void end(State next, Reason why);
    void tell(Event e);
    void wake();
    double step(std::unique_lock<std::mutex>& l);
    void forget(std::unique_lock<std::mutex>& l);
    void run();
};

} // namespace gto
