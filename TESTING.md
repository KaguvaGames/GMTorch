# What was tested, and what still needs a phone

## The autotest

`GMTORCH_AUTOTEST=1` (browsers: `?autotest=1`) runs 23 parts with a made-up light that writes down when it was switched: steady
light, brightness, wrong arguments, the limit on flashes, each kind of pattern and its timing, a game that stands still for half
a second, leaving the app, a camera that takes the light, heat, the system's switch, a light that fails, events, shutdown.

Changes of the light were at most 15 ms from their time on macOS, 10 ms on Linux and 25 ms in the iOS simulator.

On Android and iOS it also switches the real light on and lets it flash three times, when there is one. That ran on the Android
emulator's made-up light, an iPhone 13 (2026-12-13, 263 of 263) and a Pixel 9 (Android 17, 2026-12-22, 263 of 263, 21 levels).
On the phones nobody pressed anything: the autotest switched the light by itself.

`tools/web/plan_fakelight.json` with `tools/web/fake_light.js` plays a phone's browser: two cameras, only one with a light, a
track that the browser ends, a player who says no. All 259 checks pass. On a very busy laptop one earlier run lost a flash of
125 ms (2 checks failed): a browser's timers can stand still, so keep flashes there long.

## Never tried by a person: the demo's buttons on a real light. The list for a person with a phone

Open the demo, page "The light".

1. On, Off. The light follows at once, and the log at the bottom says "light on", "light off".
2. 25% to 100%: four brightnesses (Android below 13, or a phone with one level: the buttons are off).
3. Blink, SOS, Hello, 3 x, Beat 120: steady time, also while you press other buttons.
4. Beat on, go to the home screen: the light goes out. Come back: it stays out, the log says "(you left)".
5. Light on, then switch it off in the quick settings / Control Centre: "light off (switched off outside)". On iOS the light
   must survive just opening Control Centre.
6. Leave it on for five minutes at 100%: does the phone take it away, and is there an event?
7. Firefly: three rounds.
8. Chrome on Android: the question for the camera, then the light; the camera sign goes away after Off.
9. In a game with GMCamera: open a camera, then `torch_on()`. Android should answer `InUse`; after closing the camera,
   "available changed". iOS: what happens when both switch the light.
