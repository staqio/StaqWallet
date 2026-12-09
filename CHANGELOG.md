# Changelog

## [6.0.0-beta.1]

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
