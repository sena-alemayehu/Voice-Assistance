import 'package:flutter/material.dart';
import 'package:vocax/models/supported_app.dart';

/// The icon and colour used to draw a supported app.
class AppVisual {
  const AppVisual(this.icon, this.color);

  final IconData icon;
  final Color color;
}

AppVisual visualFor(AppId id) {
  switch (id) {
    case AppId.youtube:
      return const AppVisual(Icons.smart_display_rounded, Color(0xFFE62117));
    case AppId.telegram:
      return const AppVisual(Icons.send_rounded, Color(0xFF229ED9));
    case AppId.whatsapp:
      return const AppVisual(Icons.chat_rounded, Color(0xFF1FA855));
    case AppId.chrome:
      return const AppVisual(Icons.public_rounded, Color(0xFF4285F4));
    case AppId.maps:
      return const AppVisual(Icons.map_rounded, Color(0xFF34A853));
    case AppId.settings:
      return const AppVisual(Icons.settings_rounded, Color(0xFF607D8B));
  }
}
