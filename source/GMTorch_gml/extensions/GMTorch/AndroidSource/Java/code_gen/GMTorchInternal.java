package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMTorchBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMTorchInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMTorch_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMTorch_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__torch_get_version()
    {
        return __EXT_JNI__torch_get_version();
    }
    public double __EXT_NATIVE__torch_is_supported()
    {
        return __EXT_JNI__torch_is_supported();
    }
    public double __EXT_NATIVE__torch_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__torch_get_info(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__torch_last_error()
    {
        return __EXT_JNI__torch_last_error();
    }
    public double __EXT_NATIVE__torch_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__torch_set_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__torch_clear_callback()
    {
        return __EXT_JNI__torch_clear_callback();
    }
    public double __EXT_NATIVE__torch_on()
    {
        return __EXT_JNI__torch_on();
    }
    public double __EXT_NATIVE__torch_off()
    {
        return __EXT_JNI__torch_off();
    }
    public double __EXT_NATIVE__torch_set_level(double level)
    {
        return __EXT_JNI__torch_set_level(level);
    }
    public double __EXT_NATIVE__torch_get_level()
    {
        return __EXT_JNI__torch_get_level();
    }
    public double __EXT_NATIVE__torch_get_state()
    {
        return __EXT_JNI__torch_get_state();
    }
    public double __EXT_NATIVE__torch_is_lit()
    {
        return __EXT_JNI__torch_is_lit();
    }
    public double __EXT_NATIVE__torch_play_blink(double on_ms, double off_ms, double count)
    {
        return __EXT_JNI__torch_play_blink(on_ms, off_ms, count);
    }
    public double __EXT_NATIVE__torch_play_beat(double bpm, double flash_ms, double count)
    {
        return __EXT_JNI__torch_play_beat(bpm, flash_ms, count);
    }
    public double __EXT_NATIVE__torch_sync()
    {
        return __EXT_JNI__torch_sync();
    }
    public double __EXT_NATIVE__torch_play_sos(double count)
    {
        return __EXT_JNI__torch_play_sos(count);
    }
    public double __EXT_NATIVE__torch_play_morse(String text, double unit_ms, double count)
    {
        return __EXT_JNI__torch_play_morse(text, unit_ms, count);
    }
    public double __EXT_NATIVE__torch_play_pattern(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__torch_play_pattern(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__torch_allow_fast_flashes(double allow)
    {
        return __EXT_JNI__torch_allow_fast_flashes(allow);
    }
    public double __EXT_NATIVE__torch_shutdown()
    {
        return __EXT_JNI__torch_shutdown();
    }
    public double __EXT_NATIVE__torch_test_light(double light)
    {
        return __EXT_JNI__torch_test_light(light);
    }
    public double __EXT_NATIVE__torch_test_event(double event)
    {
        return __EXT_JNI__torch_test_event(event);
    }
    public double __EXT_NATIVE__torch_test_get_changes(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__torch_test_get_changes(__ret_buffer, __ret_buffer_length);
    }
}