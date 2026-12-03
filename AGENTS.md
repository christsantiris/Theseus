# Working agreements

## Scope and concurrent work

- At the start of a task, inspect Git status and relevant diffs to identify work
  already in progress. Preserve changes made by the user and other agents.
- Keep edits within the requested task. Do not revert, overwrite, or stage
  unrelated work, including changes already present when the task began.
- When a file contains changes from multiple tasks, preserve those edits and
  distinguish the current task's hunks in the handoff.

## Desktop and mobile compatibility

- All changes must remain compatible with desktop, iOS, and Android. Preserve
  desktop keyboard/mouse controls and mobile touch controls, including
  simultaneous inputs needed for gameplay.
- Keep gameplay, UI, artwork, and export configuration usable across supported
  platforms. Account for mobile screen sizes, safe areas, landscape orientation,
  and app pause/resume behavior when relevant.
- Validate affected behavior on both desktop and mobile using appropriate tests,
  builds, or simulator/device checks. Report any validation that could not be
  completed; do not claim platform compatibility based on desktop checks alone.

## Release synchronization

- Never let platforms drift out of sync. Every version bump (`X.Y.Z`, build/code
  `N`) must update iOS, macOS, and Android together in `export_presets.cfg` and
  update `docs/mobile.md` to match. Both `tools/export_ios.sh` and
  `tools/export_macos.sh` run `tools/check_release_versions.py` to enforce this.
- Every release shipped to the iOS App Store must stay in sync with the macOS
  DMG and Git tag: rebuild and notarize `builds/macos/Theseus.dmg`
  (`tools/export_macos.sh --notarize`), tag the release commit as `vX.Y.Z`, and
  publish the matching GitHub Release with `builds/macos/Theseus.dmg` so the
  website's macOS download always serves the same version as the App Store.
- Follow the manual staging/commit rules below before running `git tag`,
  `git push`, or `gh release create`; wait for explicit user authorization
  before pushing tags or publishing releases.

## Documentation

- Add files to `docs/` only when the README or the game uses them, such as README
  screenshots and the level guides the README links. Images a kept guide displays
  count as used.
- Keep working material out of the repository. That includes sprite prompts, art
  reviews, rosters, previews, notes, and design scratch. Write it to a temporary or
  scratch location for in-context building, and do not stage it.
- When a change makes a README-linked doc out of date, update the doc in the same
  task. If a doc can't be kept current, remove it instead of letting it go stale.

## Manual staging and commits

- Do not stage, commit, or push unless the user explicitly authorizes that action.
  A request to provide a command is not authorization to execute it.
- At completion, always provide a copyable `git add` command limited to the
  current task. List explicit file paths, including intended deletions and new
  files. Avoid broad staging commands such as `git add .`, `git add -A`, or
  `git add -u` without paths.
- Exclude unrelated changes and work from other agents whenever possible. For
  shared files, provide a separate `git add -p -- <paths>` command and identify
  which hunks belong to this task. Explain any remaining overlap that cannot be
  separated cleanly; do not silently include the whole shared file.
- Check the current staged diff before handoff and warn if unrelated changes are
  already staged. Do not unstage somebody else's work.
- Provide a concise suggested commit message and relevant validation results.
  Stop at each completed milestone for the user's manual review and commit.
