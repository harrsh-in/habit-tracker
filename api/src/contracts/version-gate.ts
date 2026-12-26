// The answer of GET /app-config, which `mobile/lib/core/app_update/` reads.
export interface VersionGate {
  minAndroidVersion: string;
  isForceUpdateEnabled: boolean;
}
