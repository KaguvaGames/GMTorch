package ${YYAndroidPackageName};

import com.gamemaker.GMTorch.GMTorchLight;

public final class GMTorch extends GMTorchInternal {
    public GMTorch() {
        __EXT_NATIVE__torch_get_version(); // loads the library
        GMTorchLight.attach(RunnerActivity.CurrentActivity);
    }

    // Not onPause: that is also a question of the system in front of the game
    @Override
    public void onStop() { GMTorchLight.left(); }
}
