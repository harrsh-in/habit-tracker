import 'dart:isolate';
import 'dart:ui';

// Registered while the app is in front. The background task reads it, as it runs in the same process.
const _name = 'app_in_front';

void setAppInFront({required bool isInFront}) {
  IsolateNameServer.removePortNameMapping(_name);
  // Only the name counts, so the port that is there serves.
  if (isInFront) {
    IsolateNameServer.registerPortWithName(Isolate.current.controlPort, _name);
  }
}

bool isAppInFront() => IsolateNameServer.lookupPortByName(_name) != null;
