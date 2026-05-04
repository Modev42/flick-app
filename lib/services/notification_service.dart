// Conditional import: mobilde gerçek implementasyon, web'de stub.
// dart.library.io → Android/iOS/desktop (dart:io mevcut)
// dart.library.html → Web (dart:io YOK)
export 'notification_service_stub.dart'
    if (dart.library.io) 'notification_service_io.dart';
