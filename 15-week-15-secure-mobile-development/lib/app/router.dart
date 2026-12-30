import 'package:flutter/material.dart';
import '../features/chat/presentation/chat_page.dart';

import '../../features/settings/presentation/pages/settings_page.dart';
import '../../routes.dart';
import '../shared/pages/home_page.dart';
import '../shared/pages/beta_page.dart';

Map<String, WidgetBuilder> get appRoutes => {
  AppRoutes.home: (context) => const HomePage(),
  AppRoutes.settings: (context) => const SettingsPage(),
  AppRoutes.chat: (context) => const ChatPage(),
  AppRoutes.beta: (context) => const BetaPage(),
};
