const titleMaxLength = 50;
const noteMaxLength = 200;
const categoryNameMaxLength = 30;

// Of the user. The server sets no limit.
const nameMaxLength = 50;
// Digits of the code in an email.
const codeLength = 6;

// The server has this long to answer.
const requestTimeout = Duration(seconds: 20);

// Priority of a new item. It is not shown on the Today list.
const defaultPriority = 4;

// How long before and after its time an item counts as due now on the Today list.
const dueWindow = Duration(minutes: 30);

// An alarm nobody answers stops after this.
const alarmTimeout = Duration(minutes: 10);

// How far ahead notifications are planned. Opening the app or using a notification button plans further. Some Samsung phones refuse more than 500 planned alarms per app.
const plannedDays = 30;
const maxPlannedNotifications = 200;
