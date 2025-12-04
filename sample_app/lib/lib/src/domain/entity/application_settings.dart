import '../value_object/application_config.dart';

class ApplicationSettings {
  ApplicationSettings({required this.userId, required this.config});
  final String userId;
  ApplicationConfig config;
}
