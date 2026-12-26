import 'package:flutter_riverpod/flutter_riverpod.dart';

// Whether the server takes only a newer app, which locks this one. Not saved, so an offline start is never locked out (user choice).
class UpdateRequiredNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setRequired({required bool isRequired}) => state = isRequired;
}

final isUpdateRequiredProvider = NotifierProvider<UpdateRequiredNotifier, bool>(
  UpdateRequiredNotifier.new,
);
