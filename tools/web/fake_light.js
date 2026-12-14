// Stands in for a phone's camera with a light (QUERY='?autotest=1&fakelight=1' PLAN=tools/web/plan_fakelight.json). Runs before the page.
// The first camera has no light, the second has one; the third question is refused.
(() => {
    const say = t => console.log('FAKE: ' + t);
    let asked = 0, open = 0;
    const track = (id, torch) => ({
        kind: 'video', readyState: 'live', onended: null,
        getCapabilities: () => (torch ? { torch: true } : {}),
        getSettings: () => ({ deviceId: id }),
        applyConstraints(c) { const on = c.advanced[0].torch; return new Promise(r => setTimeout(() => { say('torch ' + on); r(); }, 15)); },
        stop() { if (this.readyState === 'live') { this.readyState = 'ended'; open--; say('closed ' + id + ', open ' + open); } }
    });
    const md = {
        getSupportedConstraints: () => ({ torch: true }),
        enumerateDevices: () => Promise.resolve([{ kind: 'audioinput', deviceId: 'mic', label: '' }, { kind: 'videoinput', deviceId: 'wide', label: 'back wide' }, { kind: 'videoinput', deviceId: 'main', label: 'back main' }]),
        getUserMedia(c) {
            const exact = c.video.deviceId && c.video.deviceId.exact;
            if (!exact) asked++;
            if (asked === 3) return Promise.reject(Object.assign(new Error('no'), { name: 'NotAllowedError' }));
            const id = exact || 'wide';
            open++; say('opened ' + id + ', open ' + open);
            const t = track(id, id === 'main'); window.fakeTrack = t;
            return new Promise(r => setTimeout(() => r({ getVideoTracks: () => [t] }), 120));
        }
    };
    Object.defineProperty(navigator, 'mediaDevices', { value: md });
    Object.defineProperty(navigator, 'userAgent', { value: 'Mozilla/5.0 (Linux; Android 15) Chrome/140 Mobile' });
})();
