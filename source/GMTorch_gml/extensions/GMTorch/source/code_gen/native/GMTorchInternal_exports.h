// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMTorch_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT char* __EXT_NATIVE__torch_get_version();
GMEXPORT double __EXT_NATIVE__torch_is_supported();
GMEXPORT double __EXT_NATIVE__torch_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__torch_last_error();
GMEXPORT double __EXT_NATIVE__torch_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__torch_clear_callback();
GMEXPORT double __EXT_NATIVE__torch_on();
GMEXPORT double __EXT_NATIVE__torch_off();
GMEXPORT double __EXT_NATIVE__torch_set_level(double level);
GMEXPORT double __EXT_NATIVE__torch_get_level();
GMEXPORT double __EXT_NATIVE__torch_get_state();
GMEXPORT double __EXT_NATIVE__torch_is_lit();
GMEXPORT double __EXT_NATIVE__torch_play_blink(double on_ms, double off_ms, double count);
GMEXPORT double __EXT_NATIVE__torch_play_beat(double bpm, double flash_ms, double count);
GMEXPORT double __EXT_NATIVE__torch_sync();
GMEXPORT double __EXT_NATIVE__torch_play_sos(double count);
GMEXPORT double __EXT_NATIVE__torch_play_morse(char* text, double unit_ms, double count);
GMEXPORT double __EXT_NATIVE__torch_play_pattern(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__torch_allow_fast_flashes(double allow);
GMEXPORT double __EXT_NATIVE__torch_shutdown();
GMEXPORT double __EXT_NATIVE__torch_test_light(double light);
GMEXPORT double __EXT_NATIVE__torch_test_event(double event);
GMEXPORT double __EXT_NATIVE__torch_test_get_changes(char* __ret_buffer, double __ret_buffer_length);

