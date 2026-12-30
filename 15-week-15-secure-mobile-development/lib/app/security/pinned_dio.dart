import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

Dio buildPinnedDio(List<int> pinnedCaBytes) {
  final context = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(pinnedCaBytes);

  return Dio()
    ..httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient(context: context);
        // ignore: unnecessary_underscores
        client.badCertificateCallback = (_, __, ___) => false;
        return client;
      },
    );
}
