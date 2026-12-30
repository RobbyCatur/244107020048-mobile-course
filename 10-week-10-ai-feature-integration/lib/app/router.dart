import 'package:flutter/material.dart';

import '../../features/settings/presentation/pages/settings_page.dart';
import '../../routes.dart';
import '../shared/pages/home_page.dart';

Map<String, WidgetBuilder> get appRoutes => {
  AppRoutes.home: (context) => const HomePage(),
  AppRoutes.settings: (context) => const SettingsPage(),
};
