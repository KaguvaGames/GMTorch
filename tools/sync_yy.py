"""Puts back into GMTorch.yy what extgen's output lacks (run by tools/mac/extgen.sh; twice does no harm):
the iOS frameworks, the text for App Review, and the HTML5 file. Android needs no permission for the light."""
import json, pathlib, re, subprocess, sys, uuid
ROOT = pathlib.Path(__file__).resolve().parents[1]
F = ROOT / 'source/GMTorch_gml/extensions/GMTorch/GMTorch.yy'
d = json.loads(re.sub(r',(\s*[}\]])', r'\1', F.read_text(encoding='utf-8')))


def framework(n):
    return {"$GMExtensionFrameworkEntry": "", "%Name": n, "embed": 0, "name": n, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0",
            "weakReference": False}


def option(name, kind, value, title, text):
    return {"$GMExtensionOption": "", "%Name": name, "defaultValue": value, "description": text, "displayName": title, "exportToINI": False, "extensionId": None,
            "guid": str(uuid.uuid5(uuid.NAMESPACE_URL, 'gmtorch-option-' + name)), "hidden": False, "listItems": [], "name": name, "optType": kind,
            "resourceType": "GMExtensionOption", "resourceVersion": "2.0"}


d['androidPermissions'] = []
d['androidcodeinjection'] = ('\r\n<YYAndroidManifestManifestInject>\r\n<uses-feature android:name="android.hardware.camera.flash" android:required="false" />\r\n'
                             '</YYAndroidManifestManifestInject>\r\n')
d['iosSystemFrameworkEntries'] = [framework(n + '.framework') for n in ('AVFoundation', 'Foundation', 'UIKit')]
d['iosThirdPartyFrameworkEntries'] = [framework('GMTorch.xcframework')]
d['options'] = [
    option('ios_camera', 0, 'True', 'iOS: add the camera text', 'Adds NSCameraUsageDescription to Info.plist. The player never sees a question for the light, but the '
           'light belongs to the camera functions, and App Store Connect can ask for this text. Turn it off when another extension (GMCamera) already adds it.'),
    option('ios_camera_text', 2, 'This game uses the light of the camera.', 'iOS: camera text', 'Why the game uses the light')]
d['ioscodeinjection'] = ("\r\n<YYIosPlist>\r\n<toExpand condition='${YYEXTOPT_GMTorch_ios_camera}'>\r\n<key>NSCameraUsageDescription</key>\r\n"
                         "<string>${YYEXTOPT_GMTorch_ios_camera_text}</string>\r\n</toExpand>\r\n</YYIosPlist>\r\n")
F.write_text(json.dumps(d, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
subprocess.check_call([sys.executable, str(ROOT / 'tools/web/make_web.py'), '--yy'])
print('GMTorch.yy: frameworks, options, HTML5 file;', len(d['files'][0]['functions']), 'functions')
