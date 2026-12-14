// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMTorchInternal_native.h"
#include "GMTorchInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMTorch_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT char* __EXT_NATIVE__torch_get_version()
{
    static std::string __result;
    __result = torch_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__torch_is_supported()
{
    auto&& __result = torch_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = torch_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct TorchInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__torch_last_error()
{
    static std::string __result;
    __result = torch_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__torch_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    torch_set_callback(callback);
    return 0;
}

GMEXPORT double __EXT_NATIVE__torch_clear_callback()
{
    torch_clear_callback();
    return 0;
}

GMEXPORT double __EXT_NATIVE__torch_on()
{
    auto&& __result = torch_on();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_off()
{
    auto&& __result = torch_off();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_set_level(double level)
{
    auto&& __result = torch_set_level(static_cast<double>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_get_level()
{
    auto&& __result = torch_get_level();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_get_state()
{
    auto&& __result = torch_get_state();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_is_lit()
{
    auto&& __result = torch_is_lit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_play_blink(double on_ms, double off_ms, double count)
{
    auto&& __result = torch_play_blink(static_cast<double>(on_ms), static_cast<double>(off_ms), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_play_beat(double bpm, double flash_ms, double count)
{
    auto&& __result = torch_play_beat(static_cast<double>(bpm), static_cast<double>(flash_ms), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_sync()
{
    auto&& __result = torch_sync();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_play_sos(double count)
{
    auto&& __result = torch_play_sos(static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_play_morse(char* text, double unit_ms, double count)
{
    auto&& __result = torch_play_morse(text, static_cast<double>(unit_ms), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_play_pattern(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: times, type: Float64[]
    std::vector<double> times = gm::wire::codec::readVector<double>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = torch_play_pattern(times, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_allow_fast_flashes(double allow)
{
    torch_allow_fast_flashes(static_cast<bool>(allow));
    return 0;
}

GMEXPORT double __EXT_NATIVE__torch_shutdown()
{
    torch_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__torch_test_light(double light)
{
    auto&& __result = torch_test_light(static_cast<std::int32_t>(light));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_test_event(double event)
{
    auto&& __result = torch_test_event(static_cast<std::int32_t>(event));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__torch_test_get_changes(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = torch_test_get_changes();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

