# Software Recommendation

Recommend only software whose known problems have been checked against the user's real situation. The user is not a tester.

## Before Naming Any Software

1. Write down the user's exact scenario: every required function at the same time, operating system and version, hardware and devices in use (for example Bluetooth headphones), other programs running at the same time, and how they do it today. Check these on the machine when possible instead of asking.
2. Prefer what the user already has. If a built-in feature or an installed program can do the job, say so first.
3. Compare at least two or three candidates, not the first one found.
4. For each candidate, read the evidence, not only the feature list:
   - Issue tracker: search open **and** closed issues for each part of the scenario, in English and Chinese, such as the device, the system version, and symptoms like no sound, noise, crash, or data loss. Open the matching reports and read the maintainer's replies.
   - Maintenance: latest release date, unanswered bug reports, and support for the user's system version.
   - Trust: official source, license, code signing or notarization, required permissions, price, and privacy.
   - User reports outside the project's own pages.

## Reject or Disclose

- Reject a candidate when a report matches the user's scenario and has no confirmed fix in the version to be installed. A closed issue is not proof of a fix. Do not suggest it "to try".
- Reject a candidate that is abandoned, comes from an unofficial source, or cannot do every required function at once.
- If a known problem only partly matches, state it before the recommendation, with the link and the workaround.
- If the checks could not be done, say so plainly. Never present unchecked software as suitable.
- If nothing passes, say that nothing suitable was found and offer another way, instead of recommending the least bad option.

## Recommending

- Give one clear recommendation with the reason, then at most two alternatives and when each fits better.
- Include what was checked, the relevant known problems, and what has not been tested on the user's machine.
- Run the same checks for a fallback. Do not switch to another tool in a hurry after the first one fails.

## Installing

- Complete the checks before installing, even when the user says to go ahead.
- Read the install recipe first, use the official source, and never bypass system security prompts for the user.
- Test the user's real scenario after installing. If permissions make that impossible, say exactly what was not tested.
- When software fails, check its known issues first. Do not blame the user's settings or ask them to change things without evidence.
- When removing it, also remove the package sources and settings added for it, and keep the files the user created.
