#!/usr/bin/env python3
"""Generate native Flutter runners and apply the minimum camera permission text.
Run from the project root after installing Flutter stable.
"""
from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]

def run(*args: str) -> None:
    subprocess.run(args, cwd=ROOT, check=True)


def configure_android() -> None:
    path = ROOT / 'android/app/src/main/AndroidManifest.xml'
    if not path.exists():
        raise FileNotFoundError(f'Flutter did not generate {path.relative_to(ROOT)}')
    tree = ET.parse(path)
    root = tree.getroot()
    android = '{http://schemas.android.com/apk/res/android}'
    exists = any(node.tag == 'uses-permission' and node.get(android + 'name') == 'android.permission.CAMERA' for node in root)
    if not exists:
        permission = ET.Element('uses-permission')
        permission.set(android + 'name', 'android.permission.CAMERA')
        root.insert(0, permission)
        tree.write(path, encoding='utf-8', xml_declaration=True)


def configure_ios() -> None:
    path = ROOT / 'ios/Runner/Info.plist'
    if not path.exists():
        raise FileNotFoundError(f'Flutter did not generate {path.relative_to(ROOT)}')
    try:
        import plistlib
    except ImportError as exc:
        raise RuntimeError('Python plistlib is required (normally included with Python).') from exc
    with path.open('rb') as handle:
        values = plistlib.load(handle)
    values.setdefault('NSCameraUsageDescription', 'Wiremit uses the camera to capture your identity document for this local verification demo.')
    with path.open('wb') as handle:
        plistlib.dump(values, handle)


def main() -> int:
    if subprocess.run(['flutter', '--version'], cwd=ROOT, capture_output=True).returncode:
        print('Flutter is not installed or is not on PATH. Install Flutter stable first.', file=sys.stderr)
        return 2
    run('flutter', 'create', '.', '--platforms=android,ios')
    configure_android()
    configure_ios()
    run('flutter', 'pub', 'get')
    print('\nNative runners generated and camera permission descriptions applied.')
    print('Next: run dart format ., flutter analyze, flutter test, then build on a device/emulator.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
