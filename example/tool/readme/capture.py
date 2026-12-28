"""Record scripted full-screen takes on a booted simulator or emulator."""

import argparse
from pathlib import Path
import re
import shutil
import signal
import subprocess as sp
import time

EXAMPLE = Path(__file__).resolve().parents[2]
MEDIA = EXAMPLE.parent / '0_docs/raw_media'
IOS = 'com.example.smartContextMenuExample'
ACTIVITY = 'com.example.smart_context_menu_example'
ANDROID = ACTIVITY + '.readme'
SCENES = {
    'ios': ['V2', 'V3', 'V4', 'V5', 'V8', 'V10'],
    'android': ['V1', 'V6', 'V7', 'V9', 'V11', 'V12'],
}


def video_directory(parser, override):
    if override is not None:
        return override
    # Release preparation starts before pubspec.yaml is bumped.
    changelog = EXAMPLE.parent / 'CHANGELOG.md'
    heading = re.search(r'^##[ \t]+(\S+)', changelog.read_text(), re.MULTILINE)
    if not heading or not re.fullmatch(r'\d+\.\d+\.\d+(?:[-+][\w.+-]+)?', heading[1]):
        parser.error('Cannot identify the first release in CHANGELOG.md. Pass --out DIR.')
    return MEDIA / heading[1] / 'videos'


def run(*args, **kwargs):
    sp.run(args, check=True, **kwargs)


def output(*args):
    return sp.check_output(args, text=True).strip()


def install_android(adb):
    # Use a distinct application ID so an existing demo signed on another
    # machine can stay installed. Only edit the disposable build copy.
    work = EXAMPLE / 'build/readme-android'
    work.mkdir(parents=True, exist_ok=True)
    for folder in ('android', 'assets', 'lib', 'tool'):
        shutil.copytree(EXAMPLE / folder, work / folder, dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns('.gradle', '.kotlin', 'build'))
    spec = (EXAMPLE / 'pubspec.yaml').read_text()
    (work / 'pubspec.yaml').write_text(spec.replace('path: ../', 'path: ../../../'))
    gradle = work / 'android/app/build.gradle.kts'
    gradle.write_text(gradle.read_text().replace(
        f'applicationId = "{ACTIVITY}"', f'applicationId = "{ANDROID}"'))
    run('flutter', 'pub', 'get', '--offline', cwd=work)
    run('flutter', 'build', 'apk', '--release', '--no-pub',
        '--target-platform', 'android-arm64', '-t', 'tool/readme/record.dart', cwd=work)
    run(*adb, 'install', '-r', work / 'build/app/outputs/flutter-apk/app-release.apk')


def wait_for(status, marker, scene):
    deadline = time.monotonic() + 30
    while time.monotonic() < deadline:
        message = status()
        if 'FAILED ' in message:
            raise RuntimeError(message)
        if f'{marker} {scene}' in message:
            print(message.splitlines()[-1], flush=True)
            return
        time.sleep(0.1)
    raise TimeoutError(f'{scene}: waiting for {marker}, last status {message!r}')


def iphone(device, scene, path):
    sim = ['xcrun', 'simctl']
    data = Path(output(*sim, 'get_app_container', device, IOS, 'data'))
    status = data / 'tmp/scm-video.txt'
    status.write_text(scene)
    run(*sim, 'launch', '--terminate-running-process', device, IOS)
    wait_for(status.read_text, 'READY', scene)
    with sp.Popen([*sim, 'io', device, 'recordVideo', '--codec=h264',
                   '--mask=ignored', '--force', path]) as camera:
        try:
            wait_for(status.read_text, 'DONE', scene)
        finally:
            camera.send_signal(signal.SIGINT)
    if camera.returncode:
        raise RuntimeError(f'simctl exited with {camera.returncode}')


def android(adb, scene, path):
    run(*adb, 'shell', 'am', 'start', '-S', '-W', '-n',
        f'{ANDROID}/{ACTIVITY}.MainActivity', '--es', 'route', f'/{scene}')
    pid = output(*adb, 'shell', 'pidof', ANDROID)

    def status():
        lines = output(*adb, 'logcat', '-d', '--pid', pid, '-s', 'flutter:I')
        return '\n'.join(line for line in lines.splitlines() if 'README ' in line)

    wait_for(status, 'READY', scene)
    remote = f'/data/local/tmp/scm-{scene}.mp4'
    with sp.Popen([*adb, 'shell', f'echo $$; exec screenrecord --bit-rate 24000000 '
                   f'--time-limit 35 {remote}'], stdout=sp.PIPE, text=True) as camera:
        recorder_pid = int(camera.stdout.readline())
        try:
            wait_for(status, 'DONE', scene)
        finally:
            if camera.poll() is None:
                run(*adb, 'shell', 'kill', '-2', str(recorder_pid))
    if camera.returncode:
        raise RuntimeError(f'screenrecord exited with {camera.returncode}')
    run(*adb, 'pull', remote, path)


def main():
    parser = argparse.ArgumentParser(
        description=__doc__,
        epilog='Available scenes by platform\n' + '\n'.join(
            f'  {platform}  {" ".join(ids)}' for platform, ids in SCENES.items()
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument('platform', choices=SCENES)
    parser.add_argument('device', help='Simulator UDID or emulator-NNNN')
    parser.add_argument('scenes', nargs='*', help='scene IDs (default: all for platform)')
    parser.add_argument('--installed', action='store_true', help='reuse recording build')
    parser.add_argument('--out', type=Path, metavar='DIR', help='override the release video directory')
    args = parser.parse_args()
    args.out = video_directory(parser, args.out)
    allowed = SCENES[args.platform]
    if set(args.scenes) - set(allowed):
        parser.error(f'choose from {allowed}')
    args.out.mkdir(parents=True, exist_ok=True)
    ios = args.platform == 'ios'
    adb = ['adb', '-s', args.device]
    if not ios and not args.device.startswith('emulator-'):
        parser.error('Android recording requires an emulator')
    if not args.installed:
        if ios:
            run('flutter', 'build', 'ios', '--simulator', '--debug', '--no-pub',
                '-t', 'tool/readme/record.dart', cwd=EXAMPLE)
            run('xcrun', 'simctl', 'install', args.device,
                EXAMPLE / 'build/ios/iphonesimulator/Runner.app')
        else:
            install_android(adb)

    failed = []
    for scene in args.scenes or allowed:
        print(f'Recording {scene}', flush=True)
        suffix = 'mov' if ios else 'mp4'
        path = args.out / f'{scene}.take.{suffix}'
        try:
            if ios:
                iphone(args.device, scene, path)
            else:
                android(adb, scene, path)
            run('ffprobe', '-v', 'error', '-select_streams', 'v:0',
                '-show_entries', 'stream=width,height,duration,nb_frames', path)
            path.replace(args.out / f'{scene}.{suffix}')
        except (RuntimeError, TimeoutError, sp.CalledProcessError) as error:
            failed.append(scene)
            print(error, flush=True)
    if failed:
        raise SystemExit(f'Failed: {failed}')


if __name__ == '__main__':
    main()
