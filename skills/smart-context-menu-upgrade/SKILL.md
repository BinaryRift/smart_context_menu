---
name: smart-context-menu-upgrade
description: >-
  Use when upgrading smart_context_menu in a Flutter app, planning a
  version update or fixing breaking changes after a package upgrade.
  Covers existing smart_context_menu integrations, including shared
  themes and wrappers. Skip migrations from other menu libraries.
---

# Smart Context Menu — Upgrade

## Identify the upgrade

Find the Flutter package that declares `smart_context_menu`. Check the
constraint and source in `pubspec.yaml`, the resolved version in the
app or workspace lockfile and any dependency overrides. A path or Git
dependency can have different code under the same version number.
Check the resolved package when the API and version disagree.

Use the requested target and check its Dart and Flutter requirements.
For “latest”, verify the latest stable release. If the dependency has
already changed, recover the previous version from the lockfile diff
or history when available. Look for partially updated callers even
when the lockfile already shows the target.

## Choose the relevant changes

Read the guides for releases crossed, in ascending order. For an
unfinished upgrade, include the guide for the change that broke the
caller. Skip changes already applied.

- [Upgrade from 1.x to 2.0.0](references/upgrade-to-2.0.0.md) covers
  theme inheritance, config, labels, brightness, dynamic colors, overlay
  typography, loading indicators, activation, header alignment, panel
  animation, surfaces, nested styles and separators.

For releases without a guide, check the target package's changelog and
public API. For a review or estimate, report affected call sites, risks
and suggested changes without editing the project.

## Update the app

- Check shared themes, menu factories and wrappers before editing screens.
  Include tests, examples and callers that read settings or use `copyWith`.
- Preserve the dependency source and the project's version policy. For a
  hosted dependency, adjust the constraint if needed and run `flutter pub get`.
  If the lock still points to an older version, use a targeted
  `flutter pub upgrade smart_context_menu` when the constraint allows
  the requested target and excludes unwanted versions. Check the result
  and review the lockfile diff. Report SDK or dependency conflicts without
  forcing overrides or upgrading unrelated packages.
- Apply changes to the owning types. Keep inherited settings, app callbacks
  and explicit overrides. Check for changed defaults even if the app builds.

## Verify the result

Run `flutter analyze` and the affected Flutter tests in the consuming app.
Exercise the changed menus, including shared configurations on other
screens. Report the versions checked, changes made, test results and
any behavior that still needs a device or visual check.
