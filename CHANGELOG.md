# Changelog

## [6.0.0-beta.2]

### Changed

- On the Card screen, Withdraw and Top-up stay available while the card is frozen: freezing the card blocks only card payments. Before, both were disabled until the card was unfrozen.
- After the user accepts the Terms of the Tier 2 onboarding, the wallet waits on the Terms screen for up to a minute for the visa check to finish, then moves straight to the next step, such as the passport scan. If the check takes longer, the wallet shows the We are verifying your data screen. The Terms screen can't be closed while the wallet waits. Before, the wallet always showed the We are verifying your data screen and moved on only at the next status check, which ran every 20 seconds.
- The onboarding suspended screen has a Close button that closes the wallet, and its Return button checks the user's status with the backend again. Before, the screen had no Close button, and Return relied on the cached suspended status.

### Fixed

- When a Tier 0 wallet upgrades through Tier 1 local onboarding, a pending Nafath verification opens the processing screen once the user has started Nafath, and a failed verification shows the retry sheet instead of staying on the loading screen.
- In Tier 1 local onboarding, including a Tier 0 wallet's upgrade, a Nafath verification that fails again after the user taps Retry shows the retry sheet again. Before, the wallet ignored the second failure and kept waiting.
- On the Nafath prompt, Confirm Card PIN and Activate Card screens, tapping Continue again while the first submission is still in progress no longer sends a duplicate request.
- If the session has already ended when the user accepts the Terms of the Tier 2 onboarding, the wallet ends the session and closes, invoking `onClose`, like on the other screens. Before, nothing happened.
- The first line of the Arabic Terms & Conditions reads "للأفراد". Before, the word was misspelled as "لألفراد".
- The Arabic Terms & Conditions text reads right to left with joined letters. Before, the letters of each line were drawn left to right and unjoined.
- After the user records the identity verification video, its playback is mirrored like the camera view during the recording, so it no longer looks flipped. The uploaded video is unchanged.
- When a new user, or a user confirming the login on a new device, enters a wrong code on the Code Verification screen, the code fields turn red and the Incorrect Code sheet appears. Before, the wallet showed the backend's message in an Oops! sheet.
- When the wallet cannot start a session, for example because the backend rejects the Host app's `idToken` or cannot be reached, it shows a full-screen error with Try Again and Close. Try Again starts the session again with the same `idToken`; Close closes the wallet, so `onClose` runs and the Host app can open it again with a fresh `idToken`. Before, the wallet stayed on the loading screen.
- The Card screen stays in place on every iPhone: it no longer scrolls, and pulling down still refreshes it. Before, its content scrolled.
- On iOS 26, the Card screen no longer shows the system's scroll edge band behind its header.
- After the user activates the card, the Card screen shows the activated card right away. Before, it could keep showing the card as not activated until it refreshed.
- A frozen card shows a snowflake on the card instead of a lock, and the frozen overlay also shows after the wallet is reopened or refreshed. Before, it showed only right after the user froze the card.
- The Freeze my card, Unfreeze Card and Log out buttons in their confirmation sheets have an arrow, like the rest of the wallet. The Unfreeze Card button no longer ends with a question mark.
- The We Are Processing Your Data sheet on the Card screen shows its whole description, including with Display Zoom or a larger text size, and scrolls when the description doesn't fit on the screen. Before, the description could be cut off with an ellipsis.
- On the Card screen, the transactions section is labeled Recent Transactions (الحركات الأخيرة in Arabic). Before, it read Transactions.
- The Card screen shows only the latest four transactions, like the Tier 1 home screen. Before, it showed every transaction.
- The card's Transaction History and the Tier 1 Transactions screen show the latest 30 transactions and load the next 30 when the user scrolls to the end. Before, Transaction History showed every transaction at once, and the Tier 1 Transactions screen showed only the latest 15.
- Every transaction list of the card and the Tier 1 wallet is ordered from newest to oldest. Before, the Card screen and Transaction History kept the order of the backend response.
- Transaction rows show the date and the 24-hour time, such as 26 Mar 2025 • 13:13, and Today • 13:13 or Yesterday • 13:13 for recent transactions. This applies to the card and to the Tier 1 wallet, including the Tier 1 home screen and Transactions screen. Before, the Tier 1 rows always showed the full date, such as 26 March 2025, 1:13PM, and the card rows never showed Today or Yesterday.
- On the Card screen and in Transaction History, transaction amounts are black for money in and money out. Before, money in was green and money out red.
- Pulling down on the card's Transaction History reloads the transactions and shows the latest 30, and the Card screen then shows the latest four of the new list. If loading fails, the list stays as it was and the wallet shows the error. Before, pulling down did nothing.
- The Tier 1 home screen refreshes when the Transactions screen finds that the latest four transactions changed, including when a list of fewer than four gains or loses a transaction.
- The Card screen, Transaction History and `StaqWalletPay.getWallet(forUser:)` for a card wallet include card transactions made after midnight while the Host app stays open. Before, they included transactions only up to the day the SDK first loaded them, until the Host app restarted.
- The card's full transactions list, opened with See All, is titled Transaction History (سجل الحركات in Arabic). Before, it read History.
- The card's transaction details screen is titled Transaction Details (تفاصيل الحركة in Arabic), like the Tier 1 wallet. Before, it read Transaction (عملية).
- The card's transaction details show the date as month and day with the time, such as December 12, at 11:12PM, or Today or Yesterday for recent transactions, the amount in black for money in and money out, and a light grey Report this transaction button. Before, the date included the year, the amount was green or red, and the button was black.
- On the card's Top-up screen, the Bank Transfer option shows the design's bank transfer icon again. Before, it showed the bank building icon of the Tier 1 wallet.
- The Receiver Account Information screen of the card top-up matches the design: the button reads Done, the IBAN is shown in groups of four (the copy button still copies it without spaces), and the note under it has the new wording and icon.
- On the card's Withdraw amount screen, the IBAN field is labeled Refund IBAN, and the Total withdraw field shows the Saudi Riyal symbol and a 0.00 placeholder, like the Tier 1 wallet. Before, the field read Transfer to account and the amount field was empty.
- On the card's Withdraw screen, the three steps show the design's card-with-arrow icon. Before, they showed a plain card.
- The card's Withdraw Confirmation screen matches the design: it is titled Withdraw Confirmation, and a Payment Summary shows the card and the refund account as two steps, then the receiving amount, the fees and the total, and the note "Funds will be received within 10 minutes." in English and Arabic. Before, it was titled Withdraw Confirm, headed Withdraw Details, listed the card and the account without the two steps, and the Arabic note said international transfers take 3–5 days.

## [6.0.0-beta.1]

This beta is a Development build. Its entries about the production backend, public-key pinning and the device security checks describe the 6.0.0 release, not this beta.

### Added

- `StaqWalletConfig.init(merchantIdentifier:language:debugLogging:)`. Pass `debugLogging: true` to get Debug logs from the debug-logging build of the SDK, published as pre-release tag `X.Y.Z-debuglogging`. The logs go to `os.Logger` with subsystem `com.staq.StaqWallet` and cover start, secure storage, session and authentication steps and failures. They contain only step names, error types and codes, the StaqWallet and iOS versions, and the wallet language: never user identifiers, tokens or backend messages. The standard build ignores `debugLogging`. Never ship the debug-logging build to the App Store.

- `StaqWalletPayError.localAuthenticationRequired`. `StaqWalletPay` throws it when a Face ID-bound session needs the wallet's own screens: Face ID was canceled or did not match, the enrolled faces changed, or the locked session's Face ID choice is off or waiting for confirmation. Open the wallet with `StaqWalletManager.makeStartView(user:onClose:)` so the user can authenticate, then retry.

- `StaqWalletPayError.devicePasscodeNotSet`. `StaqWalletPay` throws it when the call needs a new wallet session and the device has no device passcode: the wallet cannot store a session without one. Ask the user to set a passcode for the device in Settings, then retry.

### Removed

- `StaqWalletEnvironment` and the `walletEnv` parameter of `StaqWalletConfig.init`. The SDK can no longer be switched to the development backend at runtime.

### Changed

- The backend environment is fixed when the SDK is built. The published xcframework always uses production. A development build for testing against the development backend is available from Staq on request and is never published.
- The published SDK runs the device security checks (jailbreak and VPN detection, screen-recording prevention) every time the wallet starts. Before, passing `.development` skipped them.
- The published SDK pins the public keys of the wallet backend, `api.baas.alahli.com`. It accepts a connection only if the server's validated certificate chain contains a pinned key, so requests through an intercepting proxy fail, even one whose CA the device trusts. If the backend's certificate moves to a CA whose keys are not pinned, the wallet cannot reach it until the host app ships a StaqWallet release with updated pins.
- The copy buttons keep copied values on this device: nothing reaches the user's other devices through Universal Clipboard. The card number, expiry date and CVV are also removed from the pasteboard after 60 seconds. Before, they stayed there until something else was copied. IBAN, SWIFT and transaction IDs stay on this device too, with no expiry.
- `StaqWalletPay.makeTopUpView(user:onClose:)` runs the same device security checks as the wallet while top-up is open, in the published SDK. On a jailbroken device or with an active VPN the SDK terminates the app, as it already does when the wallet starts. The top-up view also turns on screen-recording prevention and covers the app switcher snapshot with the wallet's privacy screen. It never asks for a passcode. Before, none of this applied to the top-up view.
- On the login OTP screen, Resend code requests a new code for the same login instead of starting the login again. A login allows three resends; after the third the screen shows that the limit is reached. If a resend fails, the wallet shows the error and closes when the user dismisses it, so `onClose` runs and the Host app can open the wallet again with a fresh `idToken`.
- Card PIN (show and change) and card top-up encrypt their session key with RSA-OAEP SHA-256, which the Staq card backends now require. Release this version together with that backend: against an older backend these requests fail.

- The wallet no longer stores the App passcode as plain text. `StaqWalletManager.initialize(withConfig:)` moves an existing App passcode into a salted verifier kept by TrustlessSDK, then deletes the plain-text copy. When no wallet session is stored on the device, the plain-text copy is deleted, and the user sets a new App passcode after the next sign-in. If the move fails, the wallet does not open and shows the storage error with Retry and Close, and the next `initialize` or Retry migrates again. `StaqWalletPay` calls wait for the App passcode and Face ID migration and throw `StaqWalletPayError.unknown` if it fails.
- Five wrong App passcodes in a row end the user's wallet session on the device, with no delay between attempts. The wallet then runs Session reverification with the `idToken` of the `StaqWalletUser` and asks for a new App passcode, as for Forgot passcode. Card details and the card PIN count toward the same limit, and a successful Face ID does not reset it. The wrong-entry message shows the remaining attempts.
- Face ID now protects the user's session, not only the wallet screen. When the user turns it on, the refresh token can be read only after Face ID matched the faces enrolled at that time. If the enrolled faces change, the wallet runs Session reverification, asks for the App passcode, and then offers to turn Face ID on again. If Face ID fails on a launch, the user enters the App passcode and the wallet runs Session reverification. Users who had Face ID on before the update enter their App passcode at the first opening, then confirm Face ID once; if they cancel it, the wallet opens and asks again at the next opening.
- Turning Face ID off during security setup recovers the session if TrustlessSDK reports the binding lost. Other failures show an error and restore the toggle from the stored choice. If declining the Face ID offer fails, the wallet does not open its content: it recovers a lost binding or offers Retry and Close.
- The app lock opens the wallet only after Face ID or the App passcode. Before, it opened the wallet without either when no App passcode was stored; now it runs Session reverification instead. Leaving the app while the app lock asks no longer resets it: on return it asks again. Before, leaving at the app lock's App passcode screen and returning within 30 seconds opened the wallet without Face ID or the App passcode. Changing the device clock no longer affects the 30-second timeout.
- The wallet needs a device passcode. Without one, the wallet shows "Device passcode required" and asks the user to set a passcode for the iPhone in Settings; Close closes the wallet, so `onClose` runs. The wallet works again once a device passcode is set, after Session reverification and a new App passcode: turning the device passcode off deletes the wallet session and the App passcode.
- A failed session restore keeps the user's App passcode and Face ID choice and starts no session exchange unless TrustlessSDK reports the session missing or invalidated. This includes timeouts, server errors and unreadable responses, including an empty response from a token refresh. A `StaqWalletPay` call returns the mapped error so the Host app can retry. Before, a timeout or server error could start a new session exchange, which could ask for an OTP and made the user set a new App passcode.
- A sign-out whose request fails, for example without a connection, now signs the user out as a successful one does: TrustlessSDK has already ended the session on the device. Before, the wallet showed an error and stayed open, although the session was gone.
- `StaqWalletPay` calls can show the system Face ID prompt over the Host app's screen when the user turned on Face ID and the session is locked. With the choice off or waiting for confirmation, a locked session shows no prompt and the call throws `localAuthenticationRequired`; an unreadable choice throws `unknown`. A call made while the wallet's session exchange request for the same user is in flight shares that request and shows no prompt. If the exchange requires an OTP, the call throws `StaqWalletPayError.unauthorizedAccess`; it does not wait for the user to confirm the OTP. Retry after the user finishes authentication in the wallet.

### Fixed

- Confirming Log out in Settings now closes the wallet and invokes the `onClose` callback passed to `StaqWalletManager.makeStartView(user:onClose:)`, so the Host app can return to its login or landing screen. Terminal session invalidation uses the same exit. Before, these paths left the wallet on a loading screen.
- The face-scan guide arcs are gold on the light background, so users can see where to position their face. Before, the arcs were white.
- The SDK no longer writes to the console. Before, some failures printed raw error details, including in release builds.
- The 3-D Secure web view loads only secure content. It blocks `http:`, `ws:` and `file:` loads, including images, scripts and frames inside the page, and navigates only to `https:` pages and the `about:blank` and `about:srcdoc` frames. Before, it loaded insecure resources and allowed any `about:` URL.
- The 3-D Secure web view denies the page's requests for the camera, microphone and motion sensors.
- The card top-up from `StaqWalletPay.makeTopUpView(user:onClose:)` shows an error instead of opening the 3-D Secure page when the payment gateway's address isn't a valid `https` address.
- When the user stops recording the identity verification video, the capture area shows the recorded video with a play button, so the user can watch it before tapping Continue. The camera turns off at that point. Before, the live camera feed kept showing.
- The passport scan and selfie steps of identity verification show errors in the wallet's error sheet, like the rest of the wallet. Before, they showed a system alert with Ok and Try again. To retry, the user closes the sheet and taps Start again. After a failed selfie check, the user now stays on the selfie step instead of returning to the passport scan.
- The set card PIN, confirm card PIN and card activation screens open the keyboard when they appear. Before, the user had to tap the code field first.
- The passport scan screen of identity verification shows a back arrow at the top leading corner to leave the scan, like the rest of the wallet. Before, it showed an X at the top trailing corner.
- Tapping anywhere on a wallet screen outside a field or button closes the keyboard, including on scrolling forms and on the white content cards. Before, only taps on the bare screen background closed it. The one-time code screen still keeps the keyboard open. On the country code list, scrolling the list also closes the keyboard.
- The photo verification step of identity verification is titled "Verifying Photo" while the photos are compared and when they don't match, and "Identity Verified" only when they match. Before, it showed "Identity Verified" in every state, including a failed match.
- Pull to refresh on the wallet's Transactions screen reloads the transactions and updates the wallet home screen. Before, it did nothing.
- The card screen shows See All next to Transactions only when the card has transactions, like the Tier 1 wallet. Before, it showed See All on a card with no transactions.
- In the arrival airport picker on the Arrival Information screen, the options have checkboxes and the Continue button has an arrow, like the rest of the wallet. Closing the picker by swiping it down or tapping outside it now fills the Arrival Airport field with the picked airport, like Continue; Cancel still leaves the field unchanged. Before, closing it that way discarded the choice.
- On the Set Card PIN screen, the Continue button has an arrow, like the rest of the wallet, and is enabled only once all 4 digits are entered. Before, it was enabled after the first digit.
- The code fields (set and confirm card PIN, card activation and login OTP) take only digits and stop at the code's length, however fast the user types. Before, typing quickly could put extra digits into the code.
- On the Contact Support screen, the option reads Call us instead of Contact, and the Call us now button in the sheet that opens has an arrow, like the rest of the wallet.
- In the We Are Processing Your Data sheet on the Card screen, the estimated time banner shows its label and the remaining time at the same size, with the time in bold, and the See account information button has an arrow, like the rest of the wallet. Before, the label was much smaller than the time.
- When the passport photo and the selfie don't match, Re-scan returns to the passport scan, so the user scans the passport and takes a new selfie before the next comparison. Before, it returned to the selfie step and compared the new selfie with the old passport photo.
- The country code list on the phone number screen opens as a bottom sheet over the screen, like the wallet's other pickers. Before, it covered the full screen.

### Migration notes

- Moving from 5.1.0, your source needs these changes:
  - Remove the `walletEnv:` argument and create the configuration with `StaqWalletConfig(merchantIdentifier:language:)`.
  - In a `switch` over `StaqWalletPayError` without a `default`, add cases for `localAuthenticationRequired` and `devicePasscodeNotSet`.

  No other public API needs a source change.
- When a `StaqWalletPay` call throws `localAuthenticationRequired`, show your own screen and open the wallet with `makeStartView(user:onClose:)`; the user then authenticates there and the call can be retried afterwards. When it throws `devicePasscodeNotSet`, ask the user to set a device passcode in Settings, then retry.
- Keep calling `StaqWalletManager.initialize(withConfig:)` at app launch: it migrates the App passcode of users who upgrade.
- Make sure `StaqWalletUser.idToken` is valid when you open the wallet. After a lockout, an enrollment change or a failed Face ID the wallet exchanges it again, and it closes if the token has expired.
- To test against the development backend, integrate the development build of StaqWallet from Staq instead of passing `.development`.
- `debugLogging` defaults to `false`, so your `StaqWalletConfig` calls need no change for it. To debug an integration, switch the package to `exact: "X.Y.Z-debuglogging"` and pass `debugLogging: true`; switch back before release.
- Debugging proxies such as Charles or Proxyman cannot inspect the published SDK's backend traffic. Inspect traffic with the development build instead.

## [5.1.0]

### Added

- `StaqWalletPayError.idTokenExpired`. `StaqWalletPay` throws it when the backend rejects the user's `idToken` as expired: issue a new ID token for the user and retry.

### Migration notes

- Your code compiles unchanged unless it switches over `StaqWalletPayError` without a `default`: add a case for `idTokenExpired` there. Nothing else in the public API changed.

## [5.0.1]

### Fixed

- The wallet creates Tier 0 when it opens for a user who has no KYC record.
- The 3-D Secure web view navigates only to `https:` and `about:` URLs.

### Migration notes

- No public API changes.

## [5.0.0]

### Added

- Session exchange: the wallet signs the user in by exchanging the host app's ID token (`StaqWalletUser.idToken`) for a wallet session. If the backend asks for an OTP, the wallet shows its OTP screen.

### Changed

- Sessions saved by 4.x are not restored. After the upgrade, each user signs in again through session exchange.

### Removed

- Username/password authentication, including the silent registration and login fallback in `StaqWalletPay`. Users without an ID token can no longer sign in.
- `StaqWalletUser.email`.

### Migration notes

- `StaqWalletUser.init` requires `idToken` and no longer takes `email`: use `StaqWalletUser(userId:secret:userType:nationalId:idToken:)`.
- Pass every user an ID token issued by your backend or identity provider; the wallet cannot sign in a user without one.

## [4.0.0]

This entry lists only the public APIs removed since 3.3.1 and the 4.0.0 betas.

### Removed

| Removed | Use instead |
|---|---|
| `StaqWalletManager.start(forUser:withLanguage:fromNavigationController:)` | `StaqWalletManager.makeStartView(user:onClose:)`. Set the language in `StaqWalletConfig` or with `changeLanguage(_:)`. |
| `StaqWalletUser(userId:secret:userType:nationalID:email:)` | `StaqWalletUser(userId:secret:email:userType:nationalId:)`. 5.0.0 replaces `email` with `idToken`. |
| `StaqWalletPay.registerUser(withConfig:)` | Not needed: the wallet and `StaqWalletPay` register the user for Tier 0 automatically. |
| `StaqWalletPay.getWalletBalance(forUser:)` | `StaqWalletPay.getWallet(forUser:)` and its `balance`. |
| `StaqWalletPay.WalletPayError` | `StaqWalletPayError`. |
| `StaqWalletPay.PaymentOrderParams` | `CreateStaqWalletPaymentOrderParams`. |
| `CreatePaymentOrderResponse`, `PaymentOrderDetails` | `StaqWalletPaymentOrder`. |
| `WalletPayView`, `UIWalletPayView`, `WalletPayDetailsModalView`, `StaqWalletPay.presentWalletPayDetails(...)`, `WalletPayViewType`, `WalletPayViewState` | No replacement. Build the payment selection UI in your app. |
