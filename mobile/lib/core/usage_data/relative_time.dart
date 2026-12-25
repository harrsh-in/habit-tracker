// Where [shown] is, seen from [current]. PostHog gets this in place of the date.
String relativeTime(DateTime shown, DateTime current) =>
    switch (shown.compareTo(current)) {
      < 0 => 'past',
      0 => 'current',
      _ => 'future',
    };
