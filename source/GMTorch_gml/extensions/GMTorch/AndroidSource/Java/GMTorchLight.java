package com.gamemaker.GMTorch;

import android.content.Context;
import android.hardware.camera2.CameraAccessException;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CameraManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

/** The phone's light through CameraManager, for GMTorch's C++ (src/platform/gto_android.cpp). */
public final class GMTorchLight {

    static { System.loadLibrary("GMTorch"); }

    private static CameraManager manager;
    private static volatile String camera;      // the one with the light
    private static volatile int levels = 1;

    /** levels: steps of brightness, 1 = only on and off. */
    private static native void nativeInit(boolean found, int levels);
    private static native void nativeLit(boolean on);
    private static native void nativeTaken();
    private static native void nativeLeft();

    private GMTorchLight() { }

    public static void attach(Context context) {
        if (context == null || manager != null) return;
        String any = null;
        try {
            manager = (CameraManager) context.getApplicationContext().getSystemService(Context.CAMERA_SERVICE);
            for (String id : manager.getCameraIdList()) {
                CameraCharacteristics c = manager.getCameraCharacteristics(id);
                if (!Boolean.TRUE.equals(c.get(CameraCharacteristics.FLASH_INFO_AVAILABLE))) continue;
                if (any == null) any = id;
                Integer facing = c.get(CameraCharacteristics.LENS_FACING);
                if (facing != null && facing == CameraCharacteristics.LENS_FACING_BACK) { any = id; break; }
            }
            if (any != null && Build.VERSION.SDK_INT >= 33) {
                Integer max = manager.getCameraCharacteristics(any).get(CameraCharacteristics.FLASH_INFO_STRENGTH_MAXIMUM_LEVEL);
                if (max != null && max > 1) levels = max;
            }
        } catch (Exception e) { // CameraAccessException, and what some makers' phones throw
            Log.w("GMTorch", "no list of cameras: " + e);
        }
        camera = any;
        nativeInit(any != null, levels);
        if (any == null) return;
        manager.registerTorchCallback(new CameraManager.TorchCallback() {
            @Override public void onTorchModeChanged(String id, boolean on) { if (id.equals(camera)) nativeLit(on); }
            @Override public void onTorchModeUnavailable(String id) { if (id.equals(camera)) nativeTaken(); }
        }, new Handler(Looper.getMainLooper()));
    }

    public static void left() { nativeLeft(); }

    /** Called from C++. null = done, otherwise a TorchError and the reason: "-4 a camera has the light". */
    static String set(double level) {
        String id = camera;
        if (id == null) return "-1 this phone has no light";
        try {
            if (level <= 0) manager.setTorchMode(id, false);
            else if (Build.VERSION.SDK_INT >= 33 && levels > 1)
                manager.turnOnTorchWithStrengthLevel(id, (int) Math.max(1, Math.min(levels, Math.round(level * levels))));
            else manager.setTorchMode(id, true);
            return null;
        } catch (CameraAccessException e) {
            int why = e.getReason();
            if (why == CameraAccessException.CAMERA_IN_USE || why == CameraAccessException.MAX_CAMERAS_IN_USE) return "-4 a camera has the light";
            return (why == CameraAccessException.CAMERA_DISABLED ? "-5 " : "-7 ") + e.getMessage();
        } catch (Exception e) {
            return "-7 " + e;
        }
    }
}
