import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';

final _syncOwnerProvider = StreamProvider<SyncOwner?>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  return database.select(database.syncOwners).watchSingleOrNull();
});

// How far back the download has come, in words for the user. Null before the first page.
final downloadedSinceProvider = Provider<String?>(
  (providerRef) =>
      switch (providerRef.watch(_syncOwnerProvider).value?.missingBefore) {
        final day? =>
          'Everything since ${dateTitle(DateTime.parse(day), today())} is here',
        null => null,
      },
);

// Whether the data of the account has not all come yet. Nothing else shows until it has (user choice).
final isFirstDownloadProvider = Provider<bool>((providerRef) {
  final account = providerRef.watch(accountProvider).value;
  if (account == null) return false;
  return switch (providerRef.watch(_syncOwnerProvider)) {
    AsyncData(value: final owner) =>
      owner == null || owner.userId != account.userId || !owner.isDownloaded,
    _ => false,
  };
});
