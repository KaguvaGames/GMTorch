// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class TorchError : std::int32_t
    {
        Ok = 0,
        NotSupported = -1,
        InvalidArgument = -2,
        TooFast = -3,
        InUse = -4,
        Unavailable = -5,
        PermissionDenied = -6,
        Failed = -7
    };

    enum class TorchState : std::int32_t
    {
        Off = 0,
        On = 1,
        Pattern = 2
    };

    enum class TorchEventType : std::int32_t
    {
        TurnedOn = 0,
        TurnedOff = 1,
        PatternStarted = 2,
        PatternEnded = 3,
        Failed = 4,
        AvailableChanged = 5
    };

    enum class TorchReason : std::int32_t
    {
        Game = 0,
        Finished = 1,
        AppLeft = 2,
        InUse = 3,
        Unavailable = 4,
        System = 5,
        Error = 6
    };

    enum class TorchTestLight : std::int32_t
    {
        None = 0,
        OnOff = 1,
        Levels = 2
    };

    enum class TorchTestEvent : std::int32_t
    {
        AppLeft = 0,
        SwitchedOff = 1,
        TakenByCamera = 2,
        TooHot = 3,
        Available = 4,
        Broken = 5
    };

}


namespace gm_structs
{
    struct TorchInfo;
    struct TorchEvent;

    struct TorchInfo
    {
        bool supported;
        bool available;
        bool has_levels;
        std::int32_t level_count;
        bool needs_permission;
        std::string backend;
    };

    struct TorchEvent
    {
        gm_enums::TorchEventType type;
        gm_enums::TorchReason reason;
        std::int32_t error;
        std::string message;
        bool available;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::TorchInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::TorchInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.supported);
        gm::wire::codec::writeValue(_buf, obj.available);
        gm::wire::codec::writeValue(_buf, obj.has_levels);
        gm::wire::codec::writeValue(_buf, obj.level_count);
        gm::wire::codec::writeValue(_buf, obj.needs_permission);
        gm::wire::codec::writeValue(_buf, obj.backend);
    }

    template<>
    inline gm_structs::TorchInfo readValue<gm_structs::TorchInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TorchInfo obj;
        obj.supported = gm::wire::codec::readValue<bool>(_buf);
        obj.available = gm::wire::codec::readValue<bool>(_buf);
        obj.has_levels = gm::wire::codec::readValue<bool>(_buf);
        obj.level_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.needs_permission = gm::wire::codec::readValue<bool>(_buf);
        obj.backend = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::TorchEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::TorchEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.reason);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.available);
    }

    template<>
    inline gm_structs::TorchEvent readValue<gm_structs::TorchEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::TorchEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::TorchEventType>(_buf);
        obj.reason = gm::wire::codec::readValue<gm_enums::TorchReason>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.available = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::TorchInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::TorchEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::string torch_get_version();
bool torch_is_supported();
gm_structs::TorchInfo torch_get_info();
std::string torch_last_error();
void torch_set_callback(const gm::wire::GMFunction& callback);
void torch_clear_callback();
std::int32_t torch_on();
std::int32_t torch_off();
std::int32_t torch_set_level(double level);
double torch_get_level();
std::int32_t torch_get_state();
bool torch_is_lit();
std::int32_t torch_play_blink(double on_ms, double off_ms, std::int32_t count);
std::int32_t torch_play_beat(double bpm, double flash_ms, std::int32_t count);
std::int32_t torch_sync();
std::int32_t torch_play_sos(std::int32_t count);
std::int32_t torch_play_morse(std::string_view text, double unit_ms, std::int32_t count);
std::int32_t torch_play_pattern(const std::vector<double>& times, std::int32_t count);
void torch_allow_fast_flashes(bool allow);
void torch_shutdown();
std::int32_t torch_test_light(std::int32_t light);
std::int32_t torch_test_event(std::int32_t event);
std::vector<double> torch_test_get_changes();
