import 'package:localsend_isolates/model/device.dart';

extension SendTargets on Device {
  ({String fingerprint, String? ip, int port, bool https}) get sendTargetKey =>
      (fingerprint: fingerprint, ip: ip, port: port, https: https);

  Iterable<Device> get sendTargets sync* {
    final httpChannels = channels.whereType<HttpChannel>();
    if (httpChannels.isEmpty) {
      yield this;
      return;
    }

    final seen = <(String, int, bool)>{};
    for (final channel in httpChannels) {
      if (seen.add((channel.host, channel.port, channel.https))) {
        yield copyWith(ip: channel.host, port: channel.port, https: channel.https, channels: [channel]);
      }
    }
  }
}
