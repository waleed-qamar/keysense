# KeySense — LinkedIn post series

Nine posts. Short lines. Written to be read on a phone.

Everything here is drawn from what actually happened in the build. The specifics
are the reason these work — the failures are more interesting than the features,
and the numbers are real.

Post order is deliberate: introduce, then break, then fix, then reason. Roughly
two a week.

---

## 1 — Introduction

**I built a keyboard tracker that doesn't record what you type.**

KeySense counts keystrokes. Not text.

It knows you pressed Backspace 142,884 times.
It has no idea what you deleted.

That distinction is the whole product.

There's no table in the database that can hold a sentence. No window titles. No
clipboard. No key order — just counters.

You get a heatmap of your keyboard. Your typing sessions. Which app ate your
day. An honest WPM estimate from real work, not a typing test.

Windows. Flutter. Fully offline.

First build is done. More on how it went — including the parts that went badly.

---

## 2 — Introduction

**"Not a keylogger" is easy to say. I wanted it to be checkable.**

Anyone can claim they don't store your text.

So I made it verifiable instead.

Open the database. Look at the schema. There is nowhere to put a sentence.
`daily_key_counts`. `app_daily_stats`. Integers.

Two things enforce it in CI:
→ grep for `GetWindowTextW` — window titles are never read
→ grep for `SendInput` in release — the app never injects input

The privacy screen states the limits too, not just the promises:
→ it can't see input to admin apps
→ excluding an app isn't complete protection
→ the database isn't encrypted

That last one is deliberate. More on why later.

---

## 3 — Problem

**"Works on my machine" cost me four hours.**

App ran perfectly on my dev laptop.

On a colleague's laptop: launched, showed onboarding, then died.

No error. No log. Just gone.

Windows Event Viewer had it:

```
Faulting module: MSVCP140.dll
Version: 14.34.31938.0
Exception: 0xc0000005
```

The Visual C++ runtime.

But here's the part I had wrong. I assumed "missing DLL". It wasn't missing —
it was **too old**.

MSVC's runtime is forward compatible. Not backward. My binary was built against
14.5x. His machine had 14.34.

That's why it started and then crashed. It loaded fine. It died the moment it
touched something the older runtime didn't have.

Fix: ship the DLLs next to the .exe. Microsoft supports it.

Lesson: your dev machine has Visual Studio installed. Your users don't.

---

## 4 — Problem

**The close button kept killing my background app.**

KeySense is supposed to keep tracking when you close the window. Minimise to
tray. Standard stuff.

Clicking X killed the process every time.

I fixed it three times. Reported it fixed three times. It stayed broken.

The bug wasn't in my code. It was in my test.

I was testing with:
```
PostMessage(hwnd, WM_CLOSE)
```

But clicking X doesn't send WM_CLOSE.

It sends **WM_SYSCOMMAND with SC_CLOSE**. Windows only converts that to WM_CLOSE
later — after every plugin in the chain has already had it.

My test injected the message *after* the point where it was being stolen.

So the code was correct for the message I sent, and useless for the message a
real click generates.

A test you wrote badly is worse than no test.
It stops you looking.

---

## 5 — Problem

**Three layers were fighting over one Windows message.**

Why was hide-to-tray so hard in Flutter?

Because three things all wanted WM_CLOSE:

→ Flutter's Windows lifecycle manager — turns it into an app-exit request
→ window_manager plugin — subclasses the window procedure
→ my own runner code — sitting underneath both

Every fix had to land earlier than all of them.

I also tried vetoing the exit from Dart. That deadlocked: the platform thread
was blocked waiting for my answer, and my answer was waiting on a platform call.

Final answer: intercept it in the C++ runner, ahead of everything, and catch
both WM_CLOSE and WM_SYSCOMMAND/SC_CLOSE.

In a plain Win32 app this is five lines.

Abstractions are great until you need the thing underneath them.

---

## 6 — Problem

**The crash wasn't where I'd been looking for two days.**

Close-to-tray was finally working. The app still "disappeared".

So I added a heartbeat. One log line every 30 seconds.

The log came back:

```
alive: 30s uptime
alive: 60s uptime
...
alive: 330s uptime
```

Five and a half minutes. Alive. Tray icon present.

It wasn't closing at all.

It was crashing when you **clicked the tray icon to reopen it**.

```
Faulting module: window_manager_plugin.dll
Exception: 0xc0000005
```

The plugin's `setSkipTaskbar` uses a COM interface. When `CoCreateInstance`
fails, it dereferences the pointer anyway. Null pointer. Instant crash.

Machine dependent. Which is why it never crashed on mine.

I'd been treating one symptom as one bug. It was three.

---

## 7 — Fix

**I stopped guessing and made the app tell me.**

Three failed fixes in a row. Different machine. No console. No debugger.

So I built the diagnostics instead.

**Two logs:**
→ a Dart log for app milestones
→ a second log written by the C++ runner, synchronously

That second one matters. When a process dies, anything queued through the
framework never reaches disk. Native, synchronous writes survive.

**A heartbeat**, so "quiet in the tray" and "dead" look different in the log.

**A build stamp**, because I couldn't tell whether the binary being tested was
the one with the fix in it.

Nothing sensitive goes in. No keys, no counts, no app paths. Safe to paste into
a bug report — which is the entire point.

The next log came back and named the faulting DLL in one shot.

Guessing across machines is expensive. Instruments are cheap.

---

## 8 — Decision

**Holding a key counts as one press. That decision saved the whole product.**

Windows delivers a held key as a stream of key-down events. About 30 a second.

The obvious thing is to count them.

Hold Backspace for two seconds → 60 corrections recorded.

That number then flows into:
→ your correction ratio
→ your WPM
→ the heatmap
→ every per-app stat

Scroll with an arrow key for a few seconds and the app thinks you were typing
fast.

Every headline metric would be quietly wrong. Not broken — *plausible*. Which is
worse.

So KeySense collapses repeats. One physical press, one count. Hold duration is
stored separately, so nothing is lost.

It needed key-up events, which meant changing the capture spec.

Worth it. A wrong number that looks right is the most expensive kind.

---

## 9 — Decision

**I decided not to encrypt the database. On a privacy-first app.**

This one felt wrong until I thought it through.

The pitch is privacy. The obvious move is encryption at rest.

Then I asked who I'm actually trying to convince.

It's the sceptical developer who doesn't believe "we don't log your text". Their
first move is to open the database file.

**Unencrypted**, they find integer counters and a schema with nowhere to put a
sentence. Verified in thirty seconds. No trust needed.

**Encrypted**, they find an opaque blob and have to take my word for it.

For a product whose main risk is an unverifiable claim, encryption makes the
problem worse.

The contents are key counts and app names. Nothing about *what* was written.

The privacy screen says so plainly, including that it isn't encrypted.

The moment that changes: if I ever store window titles. Document names, chat
participants, URLs — that's real private data. That's when encryption stops
being decoration.

Design for the objection you'll actually get.

---

## Notes on posting

**Cadence.** Two a week. Posts 3–6 are the strongest; don't bury them.

**Formatting.** LinkedIn eats markdown. Keep the line breaks, drop the `→` if it
renders oddly, and put code blocks in as plain indented lines.

**The hook is the first line.** Only that line and a bit shows before "see more".
Every post above is built that way.

**Hashtags.** Three at most, at the end. `#windows #flutter #softwareengineering`
covers it. More looks like reach-farming.

**The screenshot.** Post 1 should carry the keyboard heatmap. It's the image that
makes people ask what it is. Use the built-in share card rather than a cropped
screenshot.

**Comments.** Posts 3, 4 and 6 will attract "you should have used X". Those
replies are the engagement — answer them with what you measured, not opinion.

**Honesty is the differentiator.** Post 4 and post 6 admit the bug was in my
testing, not the code. That's why they'll land. Build-in-public posts that only
describe wins read as marketing.
