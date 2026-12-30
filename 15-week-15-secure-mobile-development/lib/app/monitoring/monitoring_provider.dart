import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/monitoring.dart';

final monitoringProvider = Provider<Monitoring>((ref) => LocalMonitoring());
