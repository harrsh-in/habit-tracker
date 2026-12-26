# Usage data and consent

- PostHog only, project 418116 on servers in the European Union, only after opt-in consent. No Firebase, Google Analytics or other tracking (user choice). Same setup as the user's app `focus-pomodoro-timer`.
- The address of PostHog is fixed in the code, as its SDK uses the servers in the United States without one. A debug build sends nothing.
- Turning it off uses reset, then close, as an opt-out alone keeps the upload queue of PostHog running.
- The user wants as much data as the consent allows, to improve features: events, crash reports, the state of the app at each start (counts only) and PostHog Logs with one line for each request to the server. A build installed from a computer counts as a test in PostHog, so charts can leave it out. The default location of PostHog stays on, with the city (user choice).
- Purchase steps are logged with the plan or product only, never a price, token or user id (user choice). The consent dialog and privacy policy must name them, with `policyVersion` 4, before the paywall is released.
- No session replay, as the screens show titles and notes. No surveys or feature flags. No capture of native C/C++ crashes: its first run also sends crashes from before the consent.
- A yes is for the named company only. Another company needs a higher policy version, so everyone is asked again.
- Only a bundle for Google Play sends the Kotlin code names to PostHog, as a failed upload stops the build.
- Never sent, in any case: texts the user typed, categories (a health category would be health data), ids of items, the advertising ID, a user id. Of an error only its type is sent, as its text can hold typed values.
- Back or closing the question is a no. It is asked once per version of the privacy policy, also after a no.
- "Allow" is the filled button. "No thanks" is an outlined button of the same size with full text color, never plain or faded text: CNIL (France) treats a weaker way to refuse as a dark pattern. The EDPB sets no color rule and judges case by case.
- After a no, in the question or with the switch in Settings, one short message says where the switch is. Turning it off never asks to confirm, as taking consent back must be as easy as giving it (GDPR article 7).
- The answer is kept on the phone with its time and the version of the policy, as proof of the consent.
- The app is for people aged 16 and older, the highest age of consent in the European Union.
- The PostHog token comes from a file that is not in git. Without it the app builds and sends nothing.
- The privacy policy is `web/public/privacy.html`, at `https://nudge.harrsh.com/privacy`. It is the only full policy (user choice). `docs/privacy-policy.md` and its page on GitHub only point to it until the next release, as version 1.0.0 links there and still uses Firebase.
