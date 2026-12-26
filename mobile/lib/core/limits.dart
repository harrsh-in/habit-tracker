// The limits of what the user enters, up to [nameMaxLength], are the same in the API (api/src/contracts/limits.ts). A test compares the two.
const titleMaxLength = 50;
const noteMaxLength = 200;
const categoryNameMaxLength = 30;
const unitMaxLength = 20;

// The largest target or number of a day: 1 crore (user choice).
const maxAmount = 10000000.0;

// Of the user.
const nameMaxLength = 50;
// Digits of the code in an email.
const codeLength = 6;

// The server has this long to answer. It can take 10 seconds to check a new password for leaks.
const requestTimeout = Duration(seconds: 20);

// Rows in one push, the same as `maxRows` in api/src/contracts/sync.ts.
const maxPushRows = 500;

// A change is sent this long after the last one, so quick taps go together.
const syncDelay = Duration(milliseconds: 500);
// A sync that did not work is tried again after this, while the app is open.
const syncRetryDelay = Duration(minutes: 1);

// A passed security check counts for 5 minutes on the server. A new one is made shortly before that.
const checkLifetime = Duration(minutes: 4, seconds: 30);

// How many habits, recurring tasks and single tasks in total are free (user choice).
const freeItemLimit = 5;
// Above the free limit, the most active items stay open: the ones with the most days with a result in this many days (user choice).
const activeDays = 30;
// The banner to choose the items to keep comes this many days before Pro ends, and again after it was closed (user choice). Ascending.
const keepBannerDays = [1, 3, 7];
// A renewing plan stays on this many days past its end while the phone is offline (user choice).
const renewalGraceDays = 3;

// Priority of a new item. It is not shown on the Today list.
const defaultPriority = 4;

// How long before and after its time an item counts as due now on the Today list.
const dueWindow = Duration(minutes: 30);

// An alarm nobody answers stops after this.
const alarmTimeout = Duration(minutes: 10);

// How far ahead notifications are planned. Opening the app or using a notification button plans further. Some Samsung phones refuse more than 500 planned alarms per app.
const plannedDays = 30;
const maxPlannedNotifications = 200;
