# GMTorch

The phone's light for GameMaker, without a camera picture: on, off, brightness, and patterns (blink, beat, SOS, Morse, your
own) that keep their time even when a frame of the game is slow. Functions start with **`torch_`**.

| Platform | How | State on 2026-12-13 |
|---|---|---|
| iOS 15+ | AVFoundation; any brightness. No question to the player | autotest **267 of 267** in the iOS simulator, which has no light. Also **263 of 263 on an iPhone 13** (2026-12-13), its light seen on and flashing |
| Android 6+ (arm64, armv7, x86_64) | CameraManager; brightness from Android 13 on, where the phone has it. No permission | autotest **263 of 263** on the emulator (Android 15), with its made-up light of 10 levels. Also **263 of 263 on a Pixel 9** (Android 17, 2026-12-22): its real light with 21 levels, on and three flashes |
| HTML5 | the light of a camera track. The browser asks the player for the camera, and shows its camera sign while the light is on | autotest **257 of 257** in headless Edge, **259 of 259** with a made-up phone browser. **Never run on a phone.** Chrome on Android has it; other browsers answer NotSupported when they can't |
| Windows, macOS, Linux | no light: everything answers `NotSupported` | autotests pass: 268 of 268 each |

## When to use it

**A good choice for:**

- Phone games that use the real light: a flashlight, Morse messages, or a flash on the beat.
- Light patterns that keep their time even when a frame of the game is slow.

**Better with something else:**

- Games that already show the camera with GMCamera: use its own torch function, because the camera owns the light.
- Flashes as a visual effect: draw them on the screen, which works on every device and doesn't heat the phone.
- Fast flashing: it can cause seizures. More than three flashes a second are refused unless you allow them and warn players.

## Quick start

```gml
if (torch_is_supported()) torch_on();
torch_off();

torch_play_blink(200, 400, 5);          // 200 ms on, 400 ms off, five times
torch_play_beat(120, 70, 0);            // a short flash on every beat, until torch_off()
torch_sync();                           // "the beat is now": brings it in line with your music
torch_play_morse("HELLO", 200, 1);
torch_play_sos(0);
torch_play_pattern([600, 200, 200, 200, 200], 1);   // [on, off, on, off...] in ms

torch_set_level(0.3);                   // also while a pattern runs; NotSupported when the light has one brightness

// in step with the light: a picture, a sound
glow = lerp(glow, torch_is_lit(), 0.3);
```

What really happened comes as events:

```gml
torch_set_callback(function(_e)         // a TorchEvent
{
    if (_e.type == TorchEventType.TurnedOff && _e.reason == TorchReason.AppLeft) show_debug_message("the player went away");
    if (_e.type == TorchEventType.Failed) show_debug_message(_e.message);
});
```

Functions that change something return a `TorchError` at once (`Ok` is 0); `torch_last_error()` has the words. The light
itself can still fail a moment later, and then a `Failed` event comes.

## Flashing light can cause seizures

More than three flashes in a second are refused (`TooFast`). After a warning to your players, and with a way to switch
the flashes off, `torch_allow_fast_flashes(true)` allows them. Also tell players not to shine the light into eyes.

## Good to know

- **The light goes out when the player leaves the app**, and doesn't come back by itself: an `AppLeft` event says so. On iOS,
  opening Control Centre is not leaving.
- **Heat:** phones take the light away when they get hot (`Unavailable`). Short flashes at a low level last longest.
- **With GMCamera in the same game:** while a camera is open on Android, the light belongs to it. `torch_on()` then answers
  `InUse`; use `device_camera_set_torch(camera, true)`. When the camera closes, an `AvailableChanged` event comes. On iOS both
  switch the same light, so use only one of them at a time.
- **Browsers:** call `torch_on()` from a tap. The first time the player is asked for the camera, and the light comes after the
  yes. A busy page can miss very short flashes: keep them at 100 ms or more.
- **iOS, App Store:** the light belongs to the camera functions, so the extension adds a camera text to Info.plist. Turn the
  option "iOS: add the camera text" off when GMCamera is there too, which adds its own.
- **No light on your computer?** `torch_test_light(TorchTestLight.Levels)` puts a made-up one in its place on every
  platform, and `torch_test_event` switches it off from outside, makes it too hot, and so on.

## Demo

`source/GMTorch_gml`: **Firefly**, a tiny game where a firefly blinks short and long with the phone's light and you answer with
your finger; **The light**, a button for everything; **Tests**.

## Building

`source/GMTorch_gml/extensions/GMTorch/source/spec.gmidl` is the API; `src/` is ours; everything in `code_gen` and
`scripts/GMTorch_API` is made by extgen (`bash tools/mac/extgen.sh`). Windows `tools/windows/gto_build.ps1`, Linux
`tools/linux/gto_build.sh`, macOS `tools/mac/gto_run_mac.sh`, Android `tools/windows/gto_android.ps1` and `gto_apk.ps1`, iOS
`tools/mac/gto_ios_build.sh`, browsers `tools/web/build_wasm.sh`.

GMTorch: free to use, also in games you sell. Your game's credits must say "Uses GMTorch by Kaguva Games". See [LICENSE](LICENSE). No third-party code.

## Support

GMTorch is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.
