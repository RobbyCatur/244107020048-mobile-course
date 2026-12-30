"""Record the same 10inch scenario against a running Flutter profile VM.

Requires Python's websocket-client package and Android SDK adb. The application
must already contain the same synthetic notes for both recordings.
"""

import argparse
import json
from pathlib import Path
import struct
import subprocess
import time

import websocket


class Vm:
    def __init__(self, uri):
        self.socket = websocket.create_connection(uri, timeout=60)
        self.sequence = 0
        self.heap_chunks = []
        self.heap_complete = False
        self.frames = []

    def receive(self):
        value = self.socket.recv()
        if isinstance(value, bytes):
            offset = struct.unpack_from('<I', value)[0]
            meta = json.loads(value[4:offset])
            if meta.get('params', {}).get('streamId') == 'HeapSnapshot':
                self.heap_chunks.append(value[offset:])
                self.heap_complete = meta['params']['event'].get('last', False)
            return {}
        message = json.loads(value)
        event = message.get('params', {}).get('event', {})
        if event.get('extensionKind') == 'Flutter.Frame':
            self.frames.append(event.get('extensionData', {}))
        return message

    def call(self, method, **params):
        self.sequence += 1
        request_id = str(self.sequence)
        self.socket.send(json.dumps(dict(jsonrpc='2.0', id=request_id,
                                         method=method, params=params)))
        while True:
            reply = self.receive()
            if reply.get('id') == request_id:
                if 'error' in reply:
                    raise RuntimeError(reply['error'])
                return reply['result']

    def heap(self, isolate, output):
        self.heap_chunks = []
        self.heap_complete = False
        self.call('requestHeapSnapshot', isolateId=isolate)
        while not self.heap_complete:
            self.receive()
        output.write_bytes(b''.join(self.heap_chunks))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--vm-uri', required=True)
    parser.add_argument('--label', required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--adb', default='D:/new/AndroidSDK/platform-tools/adb.exe')
    parser.add_argument('--device', default='emulator-5554')
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)

    def save(name, data):
        (args.output / f'{args.label}-{name}.json').write_text(
            json.dumps(data, indent=2), encoding='utf-8')

    def adb(*command):
        for attempt in range(3):
            try:
                return subprocess.check_output(
                    [args.adb, '-s', args.device, *command], timeout=45)
            except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
                if attempt == 2:
                    raise
                time.sleep(2)

    def tap(x, y):
        adb('shell', 'input', 'tap', str(x), str(y))

    vm = Vm(args.vm_uri)
    info = vm.call('getVM')
    isolate = next(x['id'] for x in info['isolates'] if not x.get('isSystemIsolate'))
    save('vm', info)
    vm.call('streamListen', streamId='HeapSnapshot')
    vm.call('streamListen', streamId='Extension')
    save('allocation-before', vm.call('getAllocationProfile', isolateId=isolate, gc=True))
    save('memory-before', vm.call('getMemoryUsage', isolateId=isolate))
    vm.heap(isolate, args.output / f'{args.label}-before.heapsnapshot')
    vm.call('setVMTimelineFlags', recordedStreams=['Dart', 'Embedder', 'GC'])
    vm.call('clearVMTimeline')
    vm.frames = []

    # Portrait 1080 x 1920, density 240: identical actions and delays for both.
    for _ in range(4):
        adb('shell', 'input', 'swipe', '540', '1550', '540', '600', '400')
    for _ in range(4):
        adb('shell', 'input', 'swipe', '540', '600', '540', '1550', '400')
    for query in ['Belanja', 'Tugas', 'zzz-tak-ada']:
        tap(250, 270)
        adb('shell', 'input', 'text', query)
        time.sleep(0.5)
        tap(1000, 275)
        time.sleep(0.5)
    # Clearing the field may restore keyboard focus. Open settings explicitly
    # and use its app-bar back button rather than Android's keyboard back key.
    navigation_checks = []
    for _ in range(5):
        tap(1044, 96)
        time.sleep(1)
        adb('shell', 'uiautomator', 'dump', '/sdcard/mobile-profile-window.xml')
        screen = adb('shell', 'cat', '/sdcard/mobile-profile-window.xml').decode('utf-8')
        assert 'Mode gelap' in screen, 'Settings route did not open'
        tap(40, 96)
        time.sleep(1)
        adb('shell', 'uiautomator', 'dump', '/sdcard/mobile-profile-window.xml')
        screen = adb('shell', 'cat', '/sdcard/mobile-profile-window.xml').decode('utf-8')
        assert 'Offline Notes' in screen, 'Notes route did not reopen'
        navigation_checks.append(True)
        vm.call('getMemoryUsage', isolateId=isolate)
        print(f'{args.label}: verified settings round trip {len(navigation_checks)}',
              flush=True)

    save('timeline', vm.call('getVMTimeline'))
    save('frames', vm.frames)
    vm.call('setVMTimelineFlags', recordedStreams=[])
    save('allocation-after', vm.call('getAllocationProfile', isolateId=isolate, gc=True))
    save('memory-after', vm.call('getMemoryUsage', isolateId=isolate))
    vm.heap(isolate, args.output / f'{args.label}-after.heapsnapshot')
    (args.output / f'{args.label}-app.png').write_bytes(adb('exec-out', 'screencap', '-p'))
    save('scenario', dict(device=args.device, avd='10inch', mode='profile',
                          scrolls=8, queries=['Belanja', 'Tugas', 'zzz-tak-ada'],
                          settings_round_trips=5,
                          navigation_checks=navigation_checks))
    vm.socket.close()
    print(f'Recorded {args.label}', flush=True)


if __name__ == '__main__':
    main()
