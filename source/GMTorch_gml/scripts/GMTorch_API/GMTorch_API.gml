// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum TorchError
{
    Ok = 0,
    NotSupported = -1,
    InvalidArgument = -2,
    TooFast = -3,
    InUse = -4,
    Unavailable = -5,
    PermissionDenied = -6,
    Failed = -7
}

enum TorchState
{
    Off = 0,
    On = 1,
    Pattern = 2
}

enum TorchEventType
{
    TurnedOn = 0,
    TurnedOff = 1,
    PatternStarted = 2,
    PatternEnded = 3,
    Failed = 4,
    AvailableChanged = 5
}

enum TorchReason
{
    Game = 0,
    Finished = 1,
    AppLeft = 2,
    InUse = 3,
    Unavailable = 4,
    System = 5,
    Error = 6
}

enum TorchTestLight
{
    None = 0,
    OnOff = 1,
    Levels = 2
}

enum TorchTestEvent
{
    AppLeft = 0,
    SwitchedOff = 1,
    TakenByCamera = 2,
    TooHot = 3,
    Available = 4,
    Broken = 5
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.TorchInfo}
 */
function TorchInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1431273849;

    self.supported = undefined;
    self.available = undefined;
    self.has_levels = undefined;
    self.level_count = undefined;
    self.needs_permission = undefined;
    self.backend = undefined;

}

/**
 * @returns {Struct.TorchEvent}
 */
function TorchEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 854082555;

    self.type = undefined;
    self.reason = undefined;
    self.error = undefined;
    self.message = undefined;
    self.available = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __TorchInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TorchInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TorchInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: supported, type: Bool
        if (!is_bool(self.supported)) show_error($"{_where} :: self.supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.supported);

        // field: available, type: Bool
        if (!is_bool(self.available)) show_error($"{_where} :: self.available expected bool", true);
        buffer_write(_buffer, buffer_bool, self.available);

        // field: has_levels, type: Bool
        if (!is_bool(self.has_levels)) show_error($"{_where} :: self.has_levels expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_levels);

        // field: level_count, type: Int32
        if (!is_numeric(self.level_count)) show_error($"{_where} :: self.level_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.level_count);

        // field: needs_permission, type: Bool
        if (!is_bool(self.needs_permission)) show_error($"{_where} :: self.needs_permission expected bool", true);
        buffer_write(_buffer, buffer_bool, self.needs_permission);

        // field: backend, type: String
        if (!is_string(self.backend)) show_error($"{_where} :: self.backend expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.backend));
        buffer_write(_buffer, buffer_string, self.backend);

    }
}

/**
 * @func __TorchInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TorchInfo}
 * @ignore
 */
function __TorchInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TorchInfo();
    with (_inst)
    {
        // field: supported, type: Bool
        self.supported = bool(buffer_read(_buffer, buffer_bool));

        // field: available, type: Bool
        self.available = bool(buffer_read(_buffer, buffer_bool));

        // field: has_levels, type: Bool
        self.has_levels = bool(buffer_read(_buffer, buffer_bool));

        // field: level_count, type: Int32
        self.level_count = buffer_read(_buffer, buffer_s32);

        // field: needs_permission, type: Bool
        self.needs_permission = bool(buffer_read(_buffer, buffer_bool));

        // field: backend, type: String
        buffer_read(_buffer, buffer_u32);
        self.backend = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __TorchEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.TorchEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __TorchEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum TorchEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: reason, type: enum TorchReason

        if (!is_numeric(self.reason)) show_error($"{_where} :: self.reason expected number", true);
        buffer_write(_buffer, buffer_s32, self.reason);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: available, type: Bool
        if (!is_bool(self.available)) show_error($"{_where} :: self.available expected bool", true);
        buffer_write(_buffer, buffer_bool, self.available);

    }
}

/**
 * @func __TorchEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.TorchEvent}
 * @ignore
 */
function __TorchEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new TorchEvent();
    with (_inst)
    {
        // field: type, type: enum TorchEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: reason, type: enum TorchReason
        self.reason = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: available, type: Bool
        self.available = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function torch_get_version (no wrapper is required)


// Skipping function torch_is_supported (no wrapper is required)


/**
 * @returns {Struct.TorchInfo}
 */
function torch_get_info()
{
    var __available__ = __GMTorch_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __torch_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __TorchInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function torch_last_error (no wrapper is required)


/**
 * @param {Function} _callback
 */
function torch_set_callback(_callback)
{
    var __available__ = __GMTorch_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMTorch_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __torch_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function torch_clear_callback (no wrapper is required)


// Skipping function torch_on (no wrapper is required)


// Skipping function torch_off (no wrapper is required)


// Skipping function torch_set_level (no wrapper is required)


// Skipping function torch_get_level (no wrapper is required)


// Skipping function torch_get_state (no wrapper is required)


// Skipping function torch_is_lit (no wrapper is required)


// Skipping function torch_play_blink (no wrapper is required)


// Skipping function torch_play_beat (no wrapper is required)


// Skipping function torch_sync (no wrapper is required)


// Skipping function torch_play_sos (no wrapper is required)


// Skipping function torch_play_morse (no wrapper is required)


/**
 * @param {Array[Real]} _times
 * @param {Real} _count
 * @returns {Real}
 */
function torch_play_pattern(_times, _count)
{
    var __available__ = __GMTorch_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _times, type: Float64[]
    if (!is_array(_times)) show_error($"{_GMFUNCTION_} :: _times expected array", true);
    var __length__ = array_length(_times);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_times[_i])) show_error($"{_GMFUNCTION_} :: _times[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _times[_i]);
    }

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __torch_play_pattern(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function torch_allow_fast_flashes (no wrapper is required)


// Skipping function torch_shutdown (no wrapper is required)


// Skipping function torch_test_light (no wrapper is required)


// Skipping function torch_test_event (no wrapper is required)


/**
 * @returns {Array[Real]}
 */
function torch_test_get_changes()
{
    var __available__ = __GMTorch_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __torch_test_get_changes(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

/// @ignore
function __GMTorch_get_decoders()
{
    static __decoders__ = [
        __TorchInfo_decode,
        __TorchEvent_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMTorch_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMTorch_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMTorch_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMTorch_is_available()
{
    static __available__ = extension_exists("GMTorch");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export TorchError, TorchState, TorchEventType, TorchReason, TorchTestLight, TorchTestEvent, TorchInfo, TorchEvent, torch_get_info, torch_set_callback, torch_play_pattern, torch_test_get_changes
