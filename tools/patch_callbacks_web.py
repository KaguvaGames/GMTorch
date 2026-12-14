"""Run after every extgen run (tools/mac/extgen.sh does): callbacks on HTML5.

GMTorch_API.gml gives ExtensionCore the extension function __GMTorch_invocation_handler as a value, which is undefined in a browser,
and strings that JavaScript wrote read as "" because GameMaker's used size of the buffer never moved."""
import pathlib

p = pathlib.Path(__file__).resolve().parents[1] / 'source/GMTorch_gml/scripts/GMTorch_API/GMTorch_API.gml'
t = p.read_text(encoding='utf-8')
old = 'new __GMNativeFunctionDispatcher(__GMTorch_invocation_handler, __GMTorch_get_decoders());'
new = '''new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMTorch_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMTorch_get_decoders());'''
if old in t:
    p.write_text(t.replace(old, new), encoding='utf-8', newline='\n')
    print('patched: GMTorch_API.gml')
elif 'patch_callbacks_web' not in t:
    raise SystemExit('extgen changed the code this patches')

# A returned struct: JavaScript writes into the return buffer behind the runner's back, so its used size stays 1 and
# buffer_read(buffer_string) gives "" there without moving on. In a browser the whole buffer counts as used.
core = pathlib.Path(__file__).resolve().parents[1] / 'source/GMTorch_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml'
text = core.read_text(encoding='utf-8')
if 'the whole buffer counts' not in text:
    old = '\tbuffer_poke(__internal_ret, 0, buffer_u8, EXT_CORE_GM_TYPE_UNDEFINED);\n\treturn __internal_ret;'
    assert text.count(old) == 1, 'patch_callbacks_web: __ext_core_get_ret_buffer has changed'
    text = text.replace(old, '\tbuffer_poke(__internal_ret, 0, buffer_u8, EXT_CORE_GM_TYPE_UNDEFINED);\n'
                             '\tif (os_browser != browser_not_a_browser) buffer_set_used_size(__internal_ret, buffer_get_size(__internal_ret)); // the whole buffer counts: tools/patch_callbacks_web.py\n'
                             '\treturn __internal_ret;')
    core.write_text(text, encoding='utf-8', newline='\n')
    print('ExtensionCore_api: return buffer in browsers')
