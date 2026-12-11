# Changelog

## Disconnect-before-close prototype 4

- Recognize Proton's connection state by its unique visible, enabled connection
  button rather than exact English Protected/Unprotected text.
- Allow up to 10 seconds for the Home connection card to load, reacquire stale
  UI elements, and tolerate intermediate unknown states while disconnecting.
- Require two consecutive disconnected observations before normal shutdown.
  Persistent unknown or ambiguous states still stop step 1 and permit retry.
- Check the connection-control bindings against official Proton 5.1.10 source.

## Disconnect-before-close prototype 3

- Rebuild from main v20 and replace the previous UI Automation prototype.
- Add UI disconnect/cancel and acknowledgement to step 1, after Discord closes
  and before the original Proton shutdown routine.
- Restore normal Proton launch, auto-connect, rule refresh, first-time setup,
  and the main interface. Automation is used only during step 1.

## v20

- Rescan during shutdown and stop verified replacement Discord processes.
  Require a full second with no matching processes before reporting success.
- Include known helpers even when their old executable files were removed.
  Report inaccessible process names and IDs, and stop shutdown if an updater
  starts during the close action.

## v19

- Give the enabled Close both apps button the same purple and white style as
  the other steps.
- Animate the dots in the two wait messages. Launch Proton VPN unlocks after
  5 seconds and Launch Discord unlocks 12 seconds after Proton launches.

## v18

- Grey out completed steps and keep them disabled as the workflow advances.
  Launching Proton VPN can no longer reactivate Close both apps.

## v17

- Refresh takes on the same white style as Close both apps when clicked and
  stays disabled after success. A failed refresh can be retried.
- After the Discord launch succeeds, show Process completed for 2.5 seconds
  and close the updater automatically.

## v16

- Moved both countdowns into the green status box next to the wait message.
  The launch buttons keep their labels as the status counts down.

## v15

- Added numbered Launch Proton VPN and Launch Discord buttons. Each unlocks
  after its own 10-second countdown and waits for a click.
- Show a status message during each countdown. Reveal Process completed and
  Exit after the Discord launch step succeeds.
- Keep launch retries separate from saved rules. Use the refreshed Discord
  executable and ask for another refresh if that target changes.

## v14

- Restored the Anti-Janjanator 5000 name in the executable, Windows metadata,
  title bar, interface heading, setup window, and tray.
- Updated the portable package, launcher, installer shortcut, and website
  to use the restored name.

## v13

- Wait 10 seconds after saving or confirming the rules before automatically
  opening Proton VPN. Keep the interface locked and report the wait in Activity.
- Recheck for a Proton client after the delay to avoid duplicate launches if
  the user opens it during the wait. Close and failed refreshes do not wait.
- Added delay ordering, no-op, restart-during-wait, and real elapsed-time checks.

## v12

- Restored the original header artwork and multi-size executable, window,
  setup-window, and system-tray icon from the initial repository version.
- Updated website branding/favicon and app screenshots to use that artwork.

## Previous unreleased updates

- Rename the app to Democracy Enforcer 5000, including the executable, launcher, window, tray, portable package, and website. Preserve existing setup completion records and account settings.

## v11

- Launch Proton VPN immediately after successful GUI Refresh, including when
  rules are already current. Close and failed refreshes do not reopen it.
- Prefer the stable installed launcher, with the newest versioned client as a
  fallback. Use Proton's own folder as the working directory to avoid locking
  the portable updater folder. Do not launch another copy if Proton restarted.
- Keep saved-settings success and backups when app launch fails, and report a
  separate launch warning with manual-open guidance.
- Keep the refresh/connection status visible when Proton starts. Added mocked
  launch, lookup/failure/recovery, working-directory, and UI regression checks.

## v10

- Made first-launch setup mandatory. Exit Proton, select the account, and click
  Apply setup and open updater. The button stays disabled until exit is verified.
- Removed the skip option. Exit/X, missing accounts, failed setup, or an absent
  completion record cannot open the main interface. Added retry/gate coverage.
- GUI Refresh automatically enables Split tunneling in Include mode, including
  for a newly selected account after first-launch setup has completed.
- Activation flags and Discord rules share one guarded atomic write and exact
  backup. Unrelated app lists/preferences are retained; repeated refresh is a no-op.
- Added activation tests for omitted/off/Exclude/null settings, mode-only writes,
  preservation, restart/concurrent-edit guards, and unsupported schemas.

## v9

- Fixed the unsupported-format message for accounts whose default Proton
  preference keys have not been saved yet. Show off/Exclude mode guidance.
- Allow Refresh to create an omitted/null saved Included-app list when Include
  mode is explicitly enabled, with exact backups and unrelated bytes preserved.
- Accept omitted feature flags and null default toggles during first-time setup.
- Ignore processes that exit during image lookup and use a limited-rights native
  query before falling back to module inspection. Name unreadable processes.
- Discard stale inspections from before Close and require fresh clear checks.
- Added sparse-settings, exit-race, native path lookup, and delayed-scan tests.

## v8

- Added first-launch setup for starting Proton with Windows, auto-connect,
  Fastest country excluding Brazil, Proton Protocols using Proton WireGuard,
  and Split tunneling in Include mode where Proton supports it.
- Wait for Proton's desktop client to exit and require an account selection on
  PCs with multiple saved accounts. The usual updater opens afterward.
- Back up changed account/global settings, preserve unrelated values, detect
  concurrent changes, and roll back partial writes when safe.
- Record successful setup per Windows user outside the portable app folder;
  subsequent launches leave the preferences alone, including after app updates.
- Added first-launch transaction and form regression tests using synthetic data.

## v7

- Named the app Anti-Janjanator 5000 in its interface, window title, executable,
  tray tooltip/menu, and Windows product metadata.
- Added a repository layout, repeatable build/package script, and test runner.

## v6

- Added proportional header artwork and matching embedded application/tray icons.
- Added a tray menu to open the window or exit the app.

## v5

- Added a Windows Forms interface with live application status.
- Separated closing the apps from refreshing the selected Proton account.
- Gated refresh on verified app exit, ready Include-mode settings, and a complete
  executable scan; retained backups and pre-write validation.
