/**
 * @function_partial torch_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial torch_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial torch_get_info
 * @returns {Struct.TorchInfo}
 * @function_end
 */

/**
 * @function_partial torch_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial torch_set_callback
 * @param {Function} callback
 * @function_end
 */

/**
 * @function_partial torch_clear_callback
 * @function_end
 */

/**
 * @function_partial torch_on
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_off
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_set_level
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_get_level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_get_state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_is_lit
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial torch_play_blink
 * @param {Real} on_ms
 * @param {Real} off_ms
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_play_beat
 * @param {Real} bpm
 * @param {Real} flash_ms
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_sync
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_play_sos
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_play_morse
 * @param {String} text
 * @param {Real} unit_ms
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_play_pattern
 * @param {Array[Real]} times
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_allow_fast_flashes
 * @param {Bool} allow
 * @function_end
 */

/**
 * @function_partial torch_shutdown
 * @function_end
 */

/**
 * @function_partial torch_test_light
 * @param {Real} light
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_test_event
 * @param {Real} event
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial torch_test_get_changes
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @struct_partial TorchInfo
 * @member {Bool} supported
 * @member {Bool} available
 * @member {Bool} has_levels
 * @member {Real} level_count
 * @member {Bool} needs_permission
 * @member {String} backend
 * @struct_end
 */

/**
 * @struct_partial TorchEvent
 * @member {Enum.TorchEventType} type
 * @member {Enum.TorchReason} reason
 * @member {Real} error
 * @member {String} message
 * @member {Bool} available
 * @struct_end
 */

/**
 * @enum_partial TorchError
 * @member Ok
 * @member NotSupported
 * @member InvalidArgument
 * @member TooFast
 * @member InUse
 * @member Unavailable
 * @member PermissionDenied
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial TorchState
 * @member Off
 * @member On
 * @member Pattern
 * @enum_end
 */

/**
 * @enum_partial TorchEventType
 * @member TurnedOn
 * @member TurnedOff
 * @member PatternStarted
 * @member PatternEnded
 * @member Failed
 * @member AvailableChanged
 * @enum_end
 */

/**
 * @enum_partial TorchReason
 * @member Game
 * @member Finished
 * @member AppLeft
 * @member InUse
 * @member Unavailable
 * @member System
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial TorchTestLight
 * @member None
 * @member OnOff
 * @member Levels
 * @enum_end
 */

/**
 * @enum_partial TorchTestEvent
 * @member AppLeft
 * @member SwitchedOff
 * @member TakenByCamera
 * @member TooHot
 * @member Available
 * @member Broken
 * @enum_end
 */

