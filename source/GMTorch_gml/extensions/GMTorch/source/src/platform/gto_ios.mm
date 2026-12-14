// iPhone: the light of AVCaptureDevice. Needs no camera session and no permission.
#include "../core/gto_core.h"
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

static const char* const kHot = "iOS holds the light back: the phone may be too hot";

// Tells the engine what the system does with the light
@interface GTOTorchWatcher : NSObject
@end
@implementation GTOTorchWatcher
- (void)observeValueForKeyPath:(NSString*)path ofObject:(id)object change:(NSDictionary*)change context:(void*)context {
    AVCaptureDevice* d = object;
    const bool active = d.torchActive, free = d.torchAvailable, light = [path isEqualToString:@"torchActive"];
    // on another queue: iOS may call this from inside our own change of the light
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        if (light) gto::Engine::get().outside(active);
        else gto::Engine::get().set_available(free, gto::ByHeat, free ? "" : kHot);
    });
}
@end

namespace gto {
namespace {

struct PhoneLight : Light {
    AVCaptureDevice* device = nil;
    GTOTorchWatcher* watcher = nil;

    PhoneLight() {
        for (NSNumber* where in @[ @(AVCaptureDevicePositionBack), @(AVCaptureDevicePositionFront) ])
            for (AVCaptureDevice* d in [AVCaptureDeviceDiscoverySession discoverySessionWithDeviceTypes:@[ AVCaptureDeviceTypeBuiltInWideAngleCamera ]
                                                                                              mediaType:AVMediaTypeVideo
                                                                                               position:(AVCaptureDevicePosition)where.integerValue].devices)
                if (!device && d.hasTorch) device = d;
        if (!device) return;
        watcher = [GTOTorchWatcher new];
        [device addObserver:watcher forKeyPath:@"torchActive" options:NSKeyValueObservingOptionNew context:nil];
        [device addObserver:watcher forKeyPath:@"torchAvailable" options:NSKeyValueObservingOptionNew context:nil];
        // Control Centre only makes the app inactive: that is not leaving
        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil queue:nil
                                                      usingBlock:^(NSNotification*) { Engine::get().app_left(); }];
    }
    Caps caps() override { return {device != nil, 0, false, "AVFoundation"}; }
    static std::string words(NSError* e) { return e.localizedDescription ? std::string(e.localizedDescription.UTF8String) : "iOS refused the light"; }
    Result set(double level) override {
        if (!device) return {NotSupported, "no light here that a game can use"};
        @autoreleasepool {
            NSError* e = nil;
            if (![device lockForConfiguration:&e]) return {InUse, words(e)};
            Result r;
            @try {
                if (level <= 0) device.torchMode = AVCaptureTorchModeOff;
                else if (!device.torchAvailable) r = {Unavailable, kHot};
                else if (![device setTorchModeOnWithLevel:level >= 1 ? AVCaptureMaxAvailableTorchLevel : (float)level error:&e]) r = {Failed, words(e)};
            } @catch (NSException* x) {
                r = {Failed, x.reason ? std::string(x.reason.UTF8String) : "iOS refused the light"};
            }
            [device unlockForConfiguration];
            return r;
        }
    }
};

} // namespace
std::shared_ptr<Light> make_light() { return std::make_shared<PhoneLight>(); } // once: the engine keeps it
} // namespace gto
