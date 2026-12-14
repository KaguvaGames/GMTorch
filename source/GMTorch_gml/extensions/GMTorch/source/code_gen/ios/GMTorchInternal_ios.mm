// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMTorchInternal_ios.h"
#import "native/GMTorchInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMTorchInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMTorchInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__torch_get_version
{
    return __EXT_NATIVE__torch_get_version();
}
- (double)__EXT_NATIVE__torch_is_supported
{
    return __EXT_NATIVE__torch_is_supported();
}
- (double)__EXT_NATIVE__torch_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__torch_get_info(__ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__torch_last_error
{
    return __EXT_NATIVE__torch_last_error();
}
- (double)__EXT_NATIVE__torch_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__torch_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__torch_clear_callback
{
    return __EXT_NATIVE__torch_clear_callback();
}
- (double)__EXT_NATIVE__torch_on
{
    return __EXT_NATIVE__torch_on();
}
- (double)__EXT_NATIVE__torch_off
{
    return __EXT_NATIVE__torch_off();
}
- (double)__EXT_NATIVE__torch_set_level:(double)level
{
    return __EXT_NATIVE__torch_set_level(level);
}
- (double)__EXT_NATIVE__torch_get_level
{
    return __EXT_NATIVE__torch_get_level();
}
- (double)__EXT_NATIVE__torch_get_state
{
    return __EXT_NATIVE__torch_get_state();
}
- (double)__EXT_NATIVE__torch_is_lit
{
    return __EXT_NATIVE__torch_is_lit();
}
- (double)__EXT_NATIVE__torch_play_blink:(double)on_ms arg1:(double)off_ms arg2:(double)count
{
    return __EXT_NATIVE__torch_play_blink(on_ms, off_ms, count);
}
- (double)__EXT_NATIVE__torch_play_beat:(double)bpm arg1:(double)flash_ms arg2:(double)count
{
    return __EXT_NATIVE__torch_play_beat(bpm, flash_ms, count);
}
- (double)__EXT_NATIVE__torch_sync
{
    return __EXT_NATIVE__torch_sync();
}
- (double)__EXT_NATIVE__torch_play_sos:(double)count
{
    return __EXT_NATIVE__torch_play_sos(count);
}
- (double)__EXT_NATIVE__torch_play_morse:(char*)text arg1:(double)unit_ms arg2:(double)count
{
    return __EXT_NATIVE__torch_play_morse(text, unit_ms, count);
}
- (double)__EXT_NATIVE__torch_play_pattern:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__torch_play_pattern(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__torch_allow_fast_flashes:(double)allow
{
    return __EXT_NATIVE__torch_allow_fast_flashes(allow);
}
- (double)__EXT_NATIVE__torch_shutdown
{
    return __EXT_NATIVE__torch_shutdown();
}
- (double)__EXT_NATIVE__torch_test_light:(double)light
{
    return __EXT_NATIVE__torch_test_light(light);
}
- (double)__EXT_NATIVE__torch_test_event:(double)event
{
    return __EXT_NATIVE__torch_test_event(event);
}
- (double)__EXT_NATIVE__torch_test_get_changes:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__torch_test_get_changes(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMTorch_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMTorch_invocation_handler(__arg_buffer, __arg_buffer_length);
}
@end

