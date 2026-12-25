# SUBSCRIPTION for iPad — native SwiftUI app (v1.1)

A native iPadOS app (Swift + SwiftUI, **not** a website, PWA or WebView). You enter your subscriptions, and **Screen Time usage for the apps you choose appears automatically** through Apple's FamilyControls, DeviceActivity and DeviceActivityReport frameworks. You never type usage hours.

This project is completely separate from the SUBSCRIPTION website on GitHub Pages. Nothing here changes it. Keep the two in **different repositories**.

> **Status: source code, not yet compiled or tested.** It was written and reviewed without a Mac, Xcode or an iPad. Section 4 shows how to check it for compile errors **for free from your Windows laptop**. It isn't ready to install until it has been built in Xcode and tested on a real iPad (section 6).

---

## 1. What's new in v1.1

| Area | Change |
|---|---|
| **Connect Screen Time** (new) | Guided flow: tap **Connect Screen Time** → Apple authorization → choose apps with **FamilyActivityPicker** → match each app to a subscription → done. Reports then appear and update automatically. Available from Dashboard, Screen Time Usage, Reports, Settings and onboarding. |
| No typing of hours | Removed the "hours used" field from the subscription form and the manual cost-per-hour card from the detail page. Optional hours for **other devices** (TV, computer) are kept as a separate, clearly labelled tab, never required. |
| Usage report | Adds **most used / least used** apps, a note when Apple supplied data for only part of the period, and a fairer **previous-period comparison** ("Today" vs yesterday *up to the same time*). |
| Value analysis (new) | Inside the report extension: **expensive apps with little use**, **subscriptions with no use**, **falling usage**, **apps you use often**, and **possible savings** per month and year. Nothing is cancelled for you. |
| Subscription page | Shows a 7-day Screen Time card for the linked app. |
| Reports | "Value and savings, last 30 days" now comes first. |
| Robustness | Saved data is read tolerantly (missing fields get defaults), so older and newer files still open. The default currency always matches a supported one. Chart code no longer uses `if/else` inside axis builders. |
| Free compile check (new) | `project.yml` + `.github/workflows/compile-check.yml` compile both targets on a GitHub-hosted Mac. |

Everything from v1.0 is kept: Dashboard, My Subscriptions (add/edit/delete/pause/resume/cancel, price changes, history), Screen Time Usage, Reports, Settings, renewal reminders, backup/restore (including importing the web version's backup) and the iPad interface.

---

## 2. How Screen Time works here (Apple's privacy design)

```
SUBSCRIPTION.app                         SubscriptionReport.appex (Apple-protected)
────────────────                         ─────────────────────────────────────────
Your subscriptions & prices ─┐
Chosen apps (opaque tokens) ─┼─► App Group ─► reads prices + app links (read-only)
                             │                 receives Screen Time data from Apple
DeviceActivityReport(view) ◄─┼──────────────── draws charts, trends, cost per hour,
  (shows the extension's     │                 most/least used, value insights
   view in a protected frame)│                 ✗ cannot send anything back
```

- Usage numbers exist **only inside the report extension**. Apple's sandbox stops it from writing anything the app could read, so the app **never receives, stores, backs up or uploads usage data**. That's why cost per hour, savings and insights are calculated **in the extension** and shown in its views.
- The app passes the extension only your **prices** and **which app belongs to which subscription** (`report-snapshot.json` in the App Group).
- FamilyActivityPicker returns **anonymous tokens**. The app can display an app's icon and name with Apple's `Label(token)` but can't read the name as text.
- **The amount of history and how often data updates are up to Apple.** Reports refresh each time you open the app or the screen, and with the Refresh button. When Apple hasn't supplied enough data, the report says so: *"No Screen Time data yet"*, *"Apple reported use on X of 30 days"*, *"Not enough data"* (under 15 minutes of use), or *"Cost per hour needs at least 7 days"* on the Today view.
- Screen Time counts Apple devices only. Use on a TV, games console or Windows computer isn't included, and the insights say so.
- **No Apple ID purchase or payment history is read.** You enter subscriptions yourself (name, price, currency, billing frequency, renewal date, category).

---

## 3. Project layout (unchanged structure)

| Folder | Target membership | Contents |
|---|---|---|
| `Shared/` | **Both** targets | App Group ID, price snapshot, report periods and contexts, formatting |
| `SUBSCRIPTION/` | App only | App entry, data store, Screen Time permission and **Connect Screen Time** flow, reminders, all screens, icon |
| `SubscriptionReport/` | Extension only | Report scenes, data aggregation and value insights, report views |
| `Reference/` | Neither | Example entitlements and extension Info.plist for comparison |
| `project.yml`, `.github/`, `CI/` | — | Free compile check only (section 4) |

---

## 4. Check for compile errors for free — no Mac needed (from Windows)

GitHub runs the build on one of its own Macs. Standard GitHub-hosted runners are **free and unlimited for public repositories**. No Apple account, signing or payment is needed for this check.

1. On github.com, click **+ → New repository**.
   - Name: `subscription-ipad` (**a new repository**, not the one that hosts your website)
   - Choose **Public** for unlimited free builds. This makes the source code public. A private repository works too but uses your account's limited free minutes, and Mac builds use them up faster.
   - Click **Create repository**.
2. Unzip `SUBSCRIPTION-iPad-Xcode-v1.1.zip` on your laptop.
3. In the new repository, click **uploading an existing file**. Open the unzipped `SUBSCRIPTION-iPad` folder, select **everything inside it** (including the `.github` folder) and drag it onto the page. Click **Commit changes**.
   - If the `.github` folder doesn't upload, create the file by hand: **Add file → Create new file**, name it `.github/workflows/compile-check.yml`, paste in the contents of that file, and commit.
4. Open the **Actions** tab. A run called **Compile check** starts automatically. If it doesn't, choose it and click **Run workflow**. It takes about 5–15 minutes.
5. Result:
   - ✅ **Green tick:** both the app and the report extension compiled.
   - ❌ **Red cross:** open the run. The **Summary** page lists the compile errors. Copy them into the chat and I'll fix them. The full log is attached to the run as `build-log`.
6. After each fix, upload the changed files the same way. A new check runs automatically.

**What this check proves, and what it doesn't:** it proves the Swift code compiles against Apple's iPadOS SDK. It does **not** sign the app, check entitlements, install it, or test Screen Time. For simplicity the generated project packages the report extension slightly differently from Xcode's template. If the **only** error is about linking `SubscriptionReport` (for example an entry-point or `main` symbol message), tell me. That would be a compile-check setup issue, not an app bug.

---

## 5. Running on your iPad (later, when you have a Mac with Xcode)

Your JIS-managed MacBook can't install Xcode, so this step waits until you have access to a Mac you can install Xcode on. **You don't need to buy anything now.** When you get to this step you'll need:

- A Mac with **Xcode 16 or newer** (Xcode 26 recommended).
- An **Apple Developer Program** membership. Family Controls isn't available to free "Personal Team" accounts.
- Your iPad on **iPadOS 17+**, with Screen Time turned on and **Developer Mode** enabled (Settings → Privacy & Security, after connecting it to Xcode once).

**Setup** (uses Xcode's own templates so the special report extension is configured exactly as Apple expects):

1. Xcode → File → New → Project → iOS → **App**. Name `SUBSCRIPTION`, Interface **SwiftUI**, Storage **None**.
2. Target `SUBSCRIPTION` → General: Supported Destinations **iPad** only. Minimum Deployments **iOS 17.0**.
3. File → New → Target → iOS → **Device Activity Report Extension**. Name `SubscriptionReport`, embed in `SUBSCRIPTION`. Set its minimum to iOS 17.0.
4. On **both** targets → Signing & Capabilities → **+ Capability** → **Family Controls**, and **App Groups** with the same group, e.g. `group.com.yourname.subscription`.
5. Put the same group ID in `Shared/AppGroup.swift`.
6. Delete the template files: the app's `ContentView.swift` and `SUBSCRIPTIONApp.swift`, and the extension's template `.swift` files. **Keep** the extension's `Info.plist` and `.entitlements`.
7. Drag in the folders with *Copy items if needed*:
   - `Shared` → **both** targets
   - `SUBSCRIPTION/App`, `Model`, `ScreenTime`, `Notifications`, `Views` → **app** only
   - `SubscriptionReport/SubscriptionReport.swift`, `Model`, `Views` → **extension** only
   - Use `SUBSCRIPTION/Assets.xcassets` for the icon. Don't add `project.yml`, `.github`, `CI` or `Reference`.
8. Build Settings, both targets: **Swift Language Version = Swift 5**. Extension only: if *Default Actor Isolation* exists, set it to **nonisolated**.
9. Build (⌘B), then run on the iPad.

### App Store / TestFlight (much later)
**Family Controls (Distribution) isn't automatic.** Request it from Apple at `https://developer.apple.com/contact/request/family-controls-distribution`, **separately for each bundle ID**: the app *and* the `SubscriptionReport` extension. Approval time varies and isn't guaranteed. Some developers have reported App Store Connect validation problems with report-extension Info.plist keys. Keep Xcode's template Info.plist and check Apple's developer forums if an upload is rejected.

---

## 6. Test checklist (real iPad) — before calling it ready

- [ ] Clean build of both targets in Xcode.
- [ ] Onboarding → **Connect Screen Time** → Apple's prompt → **Allow** → picker → choose 2–3 subscription apps → match them to subscriptions → Done.
- [ ] Screen Time Usage shows reports **without typing anything**. Today (hourly), 7 days and 30 days (daily) all work, with previous-period comparison and most/least used apps.
- [ ] After using a linked app for 15+ minutes and reopening SUBSCRIPTION, the figures update.
- [ ] Brand-new setup with no history shows clear "no data yet" or partial-data messages, not misleading zeros.
- [ ] Value insights appear on 7/30-day views and in Reports: low value, no use, falling use, used often, possible savings.
- [ ] Subscription detail shows the 7-day card for a linked app.
- [ ] **Deny** access: the app keeps working (subscriptions, renewals, reminders), and every Screen Time area shows "access is off" with a way to reconnect.
- [ ] Settings → Disconnect Screen Time, then reconnect.
- [ ] Add, edit, pause, resume, mark cancelled, record a price change, delete. History updates.
- [ ] Reminders arrive (09:00 on the chosen days).
- [ ] Export backup → Delete all data → Import backup. Also import a web-version backup.
- [ ] Rotation, Split View, Slide Over, larger text, dark mode.

---

## 7. Known limitations

- Usage data can't leave the report extension (Apple's design). It can't be exported, synced, backed up or sent to an AI.
- History length and update frequency depend on Apple. Early results after connecting are incomplete.
- Only Apple devices are counted. Optional "other devices" hours can be noted by hand and are labelled Manual.
- App links (tokens) are tied to this device and Apple Account. After restoring a backup on another iPad, link the apps again.
- Exchange rates are entered by you. Reminders are local notifications.
- The Screen Time APIs don't work properly in the Simulator. Test on a real iPad.
