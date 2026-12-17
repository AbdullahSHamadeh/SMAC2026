# Family Compass

[**Open the interactive demo**](https://abdullahshamadeh.github.io/SMAC2026/) · [Flutter source](prototypes/prototype-2/lib/) · [Tests](prototypes/prototype-2/test/) · [Abdullah Hamadeh](https://abdullahshamadeh.github.io/)

When a family starts planning dinner in a group chat, someone usually has to read every reply and work out who can make it. I built Family Compass to turn the conversation into a poll, a confirmed time and a reminder.

[![Family Compass with three interactive stories and the live Today screen](docs/assets/guided-demo.png)](https://abdullahshamadeh.github.io/SMAC2026/)

## Try it in a minute

On a computer, pick a story beside the app. On a phone, tap **Demo stories** at the top. Each selection starts a fresh example.

1. **Plan Friday dinner.** Choose **Turn into a plan**, review the proposed times and send the simulated poll. Vote, nudge and confirm. The plan includes a reminder.
2. **Check Dad’s arrival time.** Choose **Where is Dad?** Look for the source of his update and when he shared it.
3. **Try the same question without an update.** Compass says it has no recent information. You can request a check-in.

<p>
  <img src="docs/assets/dinner.png" width="30%" alt="A closed dinner poll with a confirmed time of 7:30 PM">
  <img src="docs/assets/shared.png" width="30%" alt="A private answer based on an update Dad shared three minutes earlier">
  <img src="docs/assets/private.png" width="30%" alt="The same question with no recent update and a check-in action">
</p>

The demo runs in the browser with fictional people and scripted replies. It uses no account, GPS, SMS, live AI service or production database. Closing the page clears the session. I used AI coding tools while building the prototypes.

## How it works

| Area | Implementation |
| --- | --- |
| [Scenario controller](prototypes/prototype-2/lib/prototype/prototype_scenario_controller.dart) | Keeps the plan, responses, shared updates and current tab together. Starting a new story clears the old conversation. |
| [Chat](prototypes/prototype-2/lib/features/chat/chat_screen.dart) | A proposed time stays in a draft until someone reviews the poll. |
| [Private Compass](prototypes/prototype-2/lib/features/compass/compass_screen.dart) | Compares a permitted update with the case where no update is available. |
| [Web guide](prototypes/prototype-2/lib/app/demo_stage.dart) | Starts stories and switches appearance or language. On narrower screens, the app takes the full width. |
| [Test suite](prototypes/prototype-2/test/) | Covers planning, sharing, reset behavior, offline states, right-to-left layout and responsive navigation. |

## Run the app

I tested this version with Flutter 3.44.8. Run these commands from the repository root.

```sh
cd prototypes/prototype-2
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run -d chrome
```

The current web build passes 15 widget tests. [Build instructions and preview images](prototypes/prototype-2/README.md) explain how to reproduce the demo.

## Project history

The [first prototype](prototypes/prototype-1/) explored a five-tab layout. The [second](prototypes/prototype-2/) concentrates on dinner planning and voluntary updates. The repository keeps the original snapshots at `prototype-1-v0.1.0` and `prototype-2-v0.2.0`. Changes to the browser demo live on the main branch.

The [FastAPI scaffold](family_compass_backend/) is a separate experiment for a future multi-device pilot. The public demo does not connect to it. Native iOS, Android and physical-device checks remain open.

[Product roadmap](docs/PRODUCT_ROADMAP.md) · [Original build plan](docs/PROTOTYPE_2_BUILD_PLAN.md) · [Open work](TODO.md)
