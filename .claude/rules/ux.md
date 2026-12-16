---
paths:
  - "lib/features/**/presentation/**"
  - "lib/core/widgets/**"
  - "lib/core/theme/**"
---
# UX and visual design

Quality gates for every screen and component. Values come from the design
tokens (`AppSpacing`, `AppRadius`, `AppDurations`, `context.colors`,
`context.textTheme`).

## Hierarchy

One hero per screen: the title, the primary action or the key number.
Contrast through weight, color and spacing, not size alone. A screen must be
scannable in three seconds; otherwise restructure it. One primary action
per screen.

## Spacing and shape (4-pt scale)

`4 / 8 / 12 / 16 / 24 / 32 / 48` only. Screen padding 16; inside a group 8;
between groups 16; between sections 24-32. Radii: buttons and inputs 8,
cards 12, sheets and dialogs 16. Elevation 0-4, one level.

## Color (60 / 30 / 10)

60% neutral surfaces, 30% content, 10% accent (primary actions only).
Gradients only on hero surfaces (splash, a hero header, the primary action),
never on body content, cards or inputs. Semantic colors (`error`,
`success`, `warning`) only carry meaning. Color is never the only signal:
pair it with text or an icon.

## Typography

`context.textTheme` styles only, at most three sizes per screen. Body lines
of 45-75 characters (`AppMaxWidth` helps). Every `Text` that can overflow
gets `maxLines` and `overflow: TextOverflow.ellipsis`.

## Icons and images

Material icons, one family per screen, sizes 16 / 20 / 24 matched to the
adjacent text. No emoji as icons. Network images through `AppNetworkImage`
with a size and a `semanticLabel`.

## Motion

`AppDurations.fast` (150 ms) for micro-interactions, `normal` (300 ms) for
transitions. `Curves.easeOut` to enter, `easeIn` to leave, `easeInOut` for
both; no bounce or elastic curves. Visible feedback within 100 ms of any
tap. Haptics only on destructive confirmations. Skip animations when
`MediaQuery.disableAnimationsOf(context)` is true.

## The five states (a missing one is a bug)

Empty (`AppEmptyView`), loading (`AppLoadingView`), loaded (content), error
(`AppFailureView`, retry only if retryable), and stale: data already on
screen stays visible during a refresh and after a failed one.

## Forms

One column, label above or inside the field, errors inline, validation on
unfocus. Every field sets `keyboardType`, `textInputAction` and
`autofillHints` where they apply. The primary action stays reachable above
the keyboard and shows its own loading state.

## Accessibility

Contrast 4.5:1 for body text, 3:1 for large text and UI parts. Touch
targets at least 48x48. `tooltip` on every `IconButton`; `Semantics(label:,
button: true)` on any icon-only gesture; `semanticLabel` on meaningful
images; `Semantics(header: true)` on section titles. Focus follows reading
order. Text scales up to 2x without overflow.

## RTL and dark mode

Directional geometry only; arrows and chevrons mirror in RTL. Numbers and
money through `context.formatDecimal` / `context.formatCurrency`. No
`Colors.black` / `Colors.white`. Check every screen in both languages and
both themes before calling it done.
