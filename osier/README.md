# Osier

A mobile operating environment that runs in a browser: lock screen, home screen,
gestures, app switcher, notifications and 18 apps on top of a small kernel.
It follows the interaction model people know from iOS. The name, icons, shapes,
artwork, music and apps are original to this project; no Apple assets are used.

It has no connection to the rest of this repository and needs no build step or
dependencies.

## Run

```bash
cd osier && python3 -m http.server 8080
```

Open `http://localhost:8080`. On a phone-sized screen Osier fills the display;
on a larger one it is drawn in a device frame beside a guided demo.

## What is real and what is simulated

| Real | Simulated |
| --- | --- |
| File system, saved to IndexedDB | Phone calls |
| Processes with timers that suspend, resume and stop | Message replies |
| Per-app storage folders, permission prompts | Weather |
| Scheduled alarms, timers and reminders (while the page is open) | Signal strength |
| Camera, where the browser allows it | Camera scene, where it does not |
| Generated music, photo editing, search, calculator, terminal | |

Limits: this is not a bootable OS. There is no hardware kernel, drivers, radio or
browser app. Apps share one JavaScript realm, so the sandbox catches honest
mistakes, not hostile code. The passcode guards the lock screen only and does not
encrypt data. Text entry uses the device or computer keyboard.

## Layout

- `js/kernel.js`: files, settings, processes, permissions, notifications, jobs, audio. No DOM.
- `js/ui.js`, `js/art.js`: interface kit; generated artwork.
- `js/shell.js`: windows, home, lock, panels, switcher, search, calls, alarms.
- `js/services.js`: contacts, notes, tasks, calendar, photos, messages, player, sample data.
- `js/apps-daily.js`, `js/apps-more.js`: the apps.
- `js/demo.js`: guided demo and presenter triggers.

An app is one `OS.app({ id, name, icon, color, open(sys, root, arg) })` call. `sys`
gives it scoped files, timers tied to its process, and permission-gated services.
Set `pkg: true` to offer it in Store instead of preinstalling it.

## Test

```bash
node --test osier/tests/kernel.test.js
```

```bash
node osier/tests/e2e.js
```

The second needs Playwright with Chromium, and drives the shell with real pointer
and keyboard input. Pass a folder to save screenshots.
