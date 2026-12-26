// Every event the app sends, in one place, so a name is never misspelled. A name that PostHog has data for never changes.
enum UsageEvent {
  // Once at each start, and what the user allows.
  appState('app_state'),
  usageSharingEnabled('usage_sharing_enabled'),
  notificationPermissionAnswered('notification_permission_answered'),
  channelSettingsOpened('channel_settings_opened'),

  // Items and categories.
  addSheetOpened('add_sheet_opened'),
  advancedOptionsOpened('advanced_options_opened'),
  formAbandoned('form_abandoned'),
  itemCreated('item_created'),
  itemEdited('item_edited'),
  itemDeleted('item_deleted'),
  itemRestored('item_restored'),
  categoryCreated('category_created'),
  categoryEdited('category_edited'),
  categoryDeleted('category_deleted'),

  // Daily use.
  daySelected('day_selected'),
  monthChanged('month_changed'),
  entrySheetOpened('entry_sheet_opened'),
  activitySheetOpened('activity_sheet_opened'),
  statusChanged('status_changed'),
  noteChanged('note_changed'),
  reminderChanged('reminder_changed'),
  notificationAnswered('notification_answered'),
  plansTabOpened('plans_tab_opened'),
  habitTabOpened('habit_tab_opened'),
  statsPeriodChanged('stats_period_changed'),

  // Settings.
  overviewChanged('overview_changed'),
  snoozeChanged('snooze_changed'),
  hapticsChanged('haptics_changed'),
  themeChanged('theme_changed'),
  privacyPolicyOpened('privacy_policy_opened'),
  feedbackOpened('feedback_opened'),

  // Account.
  signedUp('signed_up'),
  emailVerified('email_verified'),
  loggedIn('logged_in'),
  phoneDataAnswered('phone_data_answered'),
  loggedOut('logged_out'),
  passwordReset('password_reset'),
  leakedPasswordAnswered('leaked_password_answered'),
  nameChanged('name_changed'),
  emailChanged('email_changed'),
  passwordChanged('password_changed'),
  accountDeleted('account_deleted'),

  // Nudge Pro.
  paywallOpened('paywall_opened'),
  purchaseStarted('purchase_started'),
  purchaseDone('purchase_done'),
  purchasePending('purchase_pending'),
  purchaseFailed('purchase_failed'),
  purchaseRestored('purchase_restored');

  const UsageEvent(this.eventName);

  final String eventName;
}
