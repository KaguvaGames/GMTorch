package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMTorchBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMTorch");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMTorch_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__torch_get_version();
    public static native double __EXT_JNI__torch_is_supported();
    public static native double __EXT_JNI__torch_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__torch_last_error();
    public static native double __EXT_JNI__torch_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__torch_clear_callback();
    public static native double __EXT_JNI__torch_on();
    public static native double __EXT_JNI__torch_off();
    public static native double __EXT_JNI__torch_set_level(double level);
    public static native double __EXT_JNI__torch_get_level();
    public static native double __EXT_JNI__torch_get_state();
    public static native double __EXT_JNI__torch_is_lit();
    public static native double __EXT_JNI__torch_play_blink(double on_ms, double off_ms, double count);
    public static native double __EXT_JNI__torch_play_beat(double bpm, double flash_ms, double count);
    public static native double __EXT_JNI__torch_sync();
    public static native double __EXT_JNI__torch_play_sos(double count);
    public static native double __EXT_JNI__torch_play_morse(String text, double unit_ms, double count);
    public static native double __EXT_JNI__torch_play_pattern(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__torch_allow_fast_flashes(double allow);
    public static native double __EXT_JNI__torch_shutdown();
    public static native double __EXT_JNI__torch_test_light(double light);
    public static native double __EXT_JNI__torch_test_event(double event);
    public static native double __EXT_JNI__torch_test_get_changes(ByteBuffer __ret_buffer, double __ret_buffer_length);
}