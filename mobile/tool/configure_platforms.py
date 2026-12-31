from pathlib import Path
import re
import shutil
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
android_gradle = root / 'android/app/build.gradle.kts'
android_groovy = root / 'android/app/build.gradle'
gradle = android_gradle if android_gradle.exists() else android_groovy
if not gradle.exists():
    raise SystemExit('Run flutter create --platforms=android,ios first.')

text = gradle.read_text(encoding='utf-8')
if gradle.suffix == '.kts':
    text = re.sub(r'compileSdk\s*=\s*flutter\.compileSdkVersion', 'compileSdk = 36', text)
    text = re.sub(r'targetSdk\s*=\s*flutter\.targetSdkVersion', 'targetSdk = 36', text)
    text = re.sub(r'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24', text)
    if 'keyPropertiesFile' not in text:
        text = 'import java.util.Properties\n\n' + text
        text = text.replace('\nandroid {', '\nval keyProperties = Properties()\nval keyPropertiesFile = rootProject.file("key.properties")\nif (keyPropertiesFile.exists()) keyProperties.load(keyPropertiesFile.inputStream())\n\nandroid {', 1)
        signing = '''\n    signingConfigs {
        create("release") {
            keyAlias = keyProperties.getProperty("keyAlias")
            keyPassword = keyProperties.getProperty("keyPassword")
            storeFile = keyProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keyProperties.getProperty("storePassword")
        }
    }
'''
        text = text.replace('\nandroid {', '\nandroid {' + signing, 1)
    release = re.compile(r'(buildTypes\s*\{\s*release\s*\{)(.*?)(\n\s*\})', re.DOTALL)
    def set_kts_release_signing(match):
        assignment = 'signingConfig = signingConfigs.getByName("release")'
        lines = match.group(2).splitlines()
        body_lines = []
        found = False
        for line in lines:
            if re.match(r'^\s*signingConfig\s*=', line):
                if not found:
                    body_lines.append('            ' + assignment)
                    found = True
            else:
                body_lines.append(line)
        if not found:
            body_lines.append('            ' + assignment)
        body = '\n'.join(body_lines)
        return match.group(1) + body + match.group(3)
    text, count = release.subn(set_kts_release_signing, text, count=1)
    if count == 0:
        raise SystemExit('Could not configure Android release signing.')
else:
    text = re.sub(r'compileSdkVersion\s+flutter\.compileSdkVersion', 'compileSdkVersion 36', text)
    text = re.sub(r'targetSdkVersion\s+flutter\.targetSdkVersion', 'targetSdkVersion 36', text)
    text = re.sub(r'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 24', text)
    if 'keyPropertiesFile' not in text:
        text = "import java.util.Properties\n\n" + text
        text = text.replace('\nandroid {', '\n\ndef keyProperties = new Properties()\ndef keyPropertiesFile = rootProject.file("key.properties")\nif (keyPropertiesFile.exists()) keyProperties.load(new FileInputStream(keyPropertiesFile))\n\nandroid {', 1)
        signing = '''\n    signingConfigs {
        release {
            keyAlias keyProperties['keyAlias']
            keyPassword keyProperties['keyPassword']
            storeFile keyProperties['storeFile'] ? file(keyProperties['storeFile']) : null
            storePassword keyProperties['storePassword']
        }
    }
'''
        text = text.replace('\nandroid {', '\nandroid {' + signing, 1)
    release = re.compile(r'(buildTypes\s*\{\s*release\s*\{)(.*?)(\n\s*\})', re.DOTALL)
    def set_groovy_release_signing(match):
        assignment = 'signingConfig signingConfigs.release'
        lines = match.group(2).splitlines()
        body_lines = []
        found = False
        for line in lines:
            if re.match(r'^\s*signingConfig\s+', line):
                if not found:
                    body_lines.append('            ' + assignment)
                    found = True
            else:
                body_lines.append(line)
        if not found:
            body_lines.append('            ' + assignment)
        body = '\n'.join(body_lines)
        return match.group(1) + body + match.group(3)
    text, count = release.subn(set_groovy_release_signing, text, count=1)
    if count == 0:
        raise SystemExit('Could not configure Android release signing.')
gradle.write_text(text, encoding='utf-8')

root_build_kts = root / 'android/build.gradle.kts'
root_build_groovy = root / 'android/build.gradle'
root_build = root_build_kts if root_build_kts.exists() else root_build_groovy
if root_build.exists():
    root_text = root_build.read_text(encoding='utf-8')
    if 'api.mapbox.com/downloads/v2/releases/maven' not in root_text:
        if root_build.suffix == '.kts':
            root_text = 'import org.gradle.authentication.http.BasicAuthentication\n\n' + root_text
            maven = '''\n        maven {
            url = uri("https://api.mapbox.com/downloads/v2/releases/maven")
            authentication { create<BasicAuthentication>("basic") }
            credentials {
                username = "mapbox"
                password = providers.gradleProperty("MAPBOX_DOWNLOADS_TOKEN").orNull ?: ""
            }
        }
'''
        else:
            root_text = 'import org.gradle.authentication.http.BasicAuthentication\n\n' + root_text
            maven = '''\n        maven {
            url "https://api.mapbox.com/downloads/v2/releases/maven"
            authentication { basic(BasicAuthentication) }
            credentials {
                username = "mapbox"
                password = providers.gradleProperty("MAPBOX_DOWNLOADS_TOKEN").orNull ?: ""
            }
        }
'''
        block = re.compile(r'(allprojects\s*\{\s*repositories\s*\{)(.*?)(\n\s*\}\s*\n\})', re.DOTALL)
        root_text, count = block.subn(lambda match: match.group(1) + match.group(2) + maven + match.group(3), root_text, count=1)
        if count == 0:
            raise SystemExit('Could not configure the Mapbox Maven repository in android/build.gradle.')
        root_build.write_text(root_text, encoding='utf-8')
else:
    raise SystemExit('Could not find android/build.gradle to configure the Mapbox Maven repository.')

manifest = root / 'android/app/src/main/AndroidManifest.xml'
if manifest.exists():
    manifest_text = manifest.read_text(encoding='utf-8')
    for permission in ('INTERNET', 'CAMERA', 'ACCESS_COARSE_LOCATION', 'ACCESS_FINE_LOCATION', 'RECORD_AUDIO'):
        declaration = f'<uses-permission android:name="android.permission.{permission}" />'
        if declaration not in manifest_text:
            manifest_text = manifest_text.replace('<application', f'    {declaration}\n    <application', 1)
    manifest_text = manifest_text.replace('<application', '<application android:usesCleartextTraffic="false" android:networkSecurityConfig="@xml/network_security_config"', 1)
    manifest_text = re.sub(r'android:label="[^"]*"', 'android:label="Turkey Traveler"', manifest_text, count=1)
    manifest.write_text(manifest_text, encoding='utf-8')

main_res = root / 'android/app/src/main/res/xml'
main_res.mkdir(parents=True, exist_ok=True)
(main_res / 'network_security_config.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false" />
</network-security-config>
''', encoding='utf-8')
debug_manifest = root / 'android/app/src/debug/AndroidManifest.xml'
debug_manifest.parent.mkdir(parents=True, exist_ok=True)
debug_manifest.write_text('''<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:usesCleartextTraffic="true" android:networkSecurityConfig="@xml/network_security_config" />
</manifest>
''', encoding='utf-8')
debug_res = root / 'android/app/src/debug/res/xml'
debug_res.mkdir(parents=True, exist_ok=True)
(debug_res / 'network_security_config.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="true" />
</network-security-config>
''', encoding='utf-8')

podfile = root / 'ios/Podfile'
if podfile.exists():
    pod = podfile.read_text(encoding='utf-8')
    pod = re.sub(r"^#?\s*platform :ios, ['\"]\d+(?:\.\d+)?['\"]\s*$", "platform :ios, '14.0'", pod, flags=re.MULTILINE)
    if not re.search(r"^platform :ios,", pod, flags=re.MULTILINE):
        pod = "platform :ios, '14.0'\n" + pod
    podfile.write_text(pod, encoding='utf-8')

project = root / 'ios/Runner.xcodeproj/project.pbxproj'
if project.exists():
    pbx = project.read_text(encoding='utf-8')
    pbx = re.sub(r'IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;', 'IPHONEOS_DEPLOYMENT_TARGET = 14.0;', pbx)
    project.write_text(pbx, encoding='utf-8')

info = root / 'ios/Runner/Info.plist'
if info.exists():
    tree = ET.parse(info)
    plist = tree.getroot().find('dict')
    existing = {plist[i].text for i in range(0, len(plist), 2) if plist[i].tag == 'key'}
    values = {
        'NSCameraUsageDescription': 'Take a photo to identify landmarks and read prices.',
        'NSLocationWhenInUseUsageDescription': 'Show nearby places and include your location when you request emergency help.',
        'NSMicrophoneUsageDescription': 'Capture speech for the live translator when you start listening.',
        'NSSpeechRecognitionUsageDescription': 'Turn speech into text for translation on this device.',
        'CFBundleDisplayName': 'Turkey Traveler',
    }
    for key, value in values.items():
        if key not in existing:
            ET.SubElement(plist, 'key').text = key
            ET.SubElement(plist, 'string').text = value
    tree.write(info, encoding='utf-8', xml_declaration=True)

privacy_template = root / 'tool/native_templates/PrivacyInfo.xcprivacy'
privacy_target = root / 'ios/Runner/PrivacyInfo.xcprivacy'
if privacy_template.exists():
    privacy_target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(privacy_template, privacy_target)
print('Android API 36 and iOS 14 release settings applied.')
