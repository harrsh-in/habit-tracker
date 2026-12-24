// The address of the API. The bundle for Google Play is built with no flag, so it always gets the real server. The scripts that run the app from this computer pass the local one (scripts/local-api.sh).
final apiUrl = Uri.parse(
  const String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api-nudge.harrsh.com',
  ),
);
