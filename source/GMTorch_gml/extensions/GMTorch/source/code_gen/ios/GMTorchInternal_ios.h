// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMTorchInternal : NSObject
- (char*)__EXT_NATIVE__torch_get_version;
- (double)__EXT_NATIVE__torch_is_supported;
- (double)__EXT_NATIVE__torch_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__torch_last_error;
- (double)__EXT_NATIVE__torch_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__torch_clear_callback;
- (double)__EXT_NATIVE__torch_on;
- (double)__EXT_NATIVE__torch_off;
- (double)__EXT_NATIVE__torch_set_level:(double)level;
- (double)__EXT_NATIVE__torch_get_level;
- (double)__EXT_NATIVE__torch_get_state;
- (double)__EXT_NATIVE__torch_is_lit;
- (double)__EXT_NATIVE__torch_play_blink:(double)on_ms arg1:(double)off_ms arg2:(double)count;
- (double)__EXT_NATIVE__torch_play_beat:(double)bpm arg1:(double)flash_ms arg2:(double)count;
- (double)__EXT_NATIVE__torch_sync;
- (double)__EXT_NATIVE__torch_play_sos:(double)count;
- (double)__EXT_NATIVE__torch_play_morse:(char*)text arg1:(double)unit_ms arg2:(double)count;
- (double)__EXT_NATIVE__torch_play_pattern:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__torch_allow_fast_flashes:(double)allow;
- (double)__EXT_NATIVE__torch_shutdown;
- (double)__EXT_NATIVE__torch_test_light:(double)light;
- (double)__EXT_NATIVE__torch_test_event:(double)event;
- (double)__EXT_NATIVE__torch_test_get_changes:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMTorch_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end

