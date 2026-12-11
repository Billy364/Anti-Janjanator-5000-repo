# Disconnect-before-close prototype 4

This build starts from main v20 at e12602c. Step 1 has one added operation.
After closing Discord, it opens Proton's Home screen, invokes Disconnect
(or Cancel if a connection is in progress), waits for a verified disconnected
connection card, then uses the main version's normal Proton
shutdown routine.

If disconnection cannot be verified, step 1 reports the error and remains
available for retry. Its worker has a 150-second deadline for an unresponsive
automation provider. It allows up to 10 seconds for the initial Home connection
card to load and up to 30 seconds for disconnection. Unknown transitional
snapshots and replaced automation elements are retried within those limits.

State recognition requires a visible ProtectionTitle and exactly one visible,
enabled connection button: Disconnect means Connected, Cancel means Connecting,
and Connect means Disconnected. Two consecutive Disconnected observations,
250 milliseconds apart, are required before shutdown. Status wording is not
used: it can be localized or change when Advanced Kill Switch is active.
Missing, disabled, or conflicting controls never authorize shutdown.

These identifiers and state bindings are present in the official Proton
[5.1.10 connection card](https://github.com/ProtonVPN/win-app/blob/v5.1.10/src/Client/ProtonVPN.Client/UI/Main/Home/Card/ConnectionCardComponentView.xaml).
The [status header model](https://github.com/ProtonVPN/win-app/blob/v5.1.10/src/Client/ProtonVPN.Client/UI/Main/Home/Status/ConnectionStatusHeaderViewModel.cs)
also confirms that the title varies with language and Kill Switch mode.
The relevant source files are unchanged between 5.1.9 and 5.1.10; the version
number alone does not establish the cause of a past recognition failure.

Extract the whole ZIP and run **Anti-Janjanator 5000.exe**. Use its original
four numbered buttons. Step 3 launches Proton normally, following Proton's
own auto-connect preference. Check its connection before launching Discord.
The remembered first-time setup and the original settings-write guards apply.
See README.md and FIRST-LAUNCH.md for the main workflow.

Disconnection may permit direct connectivity depending on Kill Switch settings.
Resolve Proton login screens, modal dialogs, or an unavailable Home screen before
retrying step 1.

The prototype is tested with simulated clients and UI states. A read-only
inspection found the expected Connected controls in the installed 5.1.10 client.
The revised live disconnect/close sequence and traffic routing still need a controlled trial.
The prior prototype's UI-driven reconnect and graceful-menu-exit flows have
been replaced by the main branch implementation.
