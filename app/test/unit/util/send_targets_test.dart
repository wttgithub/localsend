import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/util/send_targets.dart';
import 'package:localsend_isolates/model/device.dart';

void main() {
  test('exposes one send target per HTTP endpoint while retaining the device identity', () {
    const wired = HttpChannel(host: '192.168.50.2', port: 53317, https: true);
    const wireless = HttpChannel(host: '192.168.1.2', port: 53318, https: false);
    final device = Device.empty.copyWith(
      fingerprint: 'peer',
      ip: wired.host,
      port: wired.port,
      https: wired.https,
      channels: [wired, wireless, wireless.copyWith(outbound: ChannelOutbound.reachable)],
    );

    final targets = device.sendTargets.toList();
    expect(targets.map((target) => target.sendTargetKey), [
      (fingerprint: 'peer', ip: wired.host, port: wired.port, https: wired.https),
      (fingerprint: 'peer', ip: wireless.host, port: wireless.port, https: wireless.https),
    ]);
    expect(targets.first.channels, [wired]);
    expect(targets.last.channels, [wireless]);
  });

  test('keeps a device with no HTTP channel as one send target', () {
    final device = Device.empty.copyWith(channels: [const SignalingChannel(signalingServer: 'server')]);
    expect(device.sendTargets.single, same(device));
  });
}
