> Native adaptation: the current baseline is independent native Android/iPhone/laptop apps. Apply these palette, typography, layout and accessibility requirements to native tokens/widgets. CSS and PWA/service-worker notes below are optional browser guidance, not required native infrastructure.

# Visual and interaction specification

## Direction

The owner’s [NeuroRoute presentation](https://www.canva.com/design/DAHWgSesxTY/view)
(2026-10-19) supersedes the original lavenderblush direction. Its inspected slides
use cobalt title bars, silver window frames, white work areas, pale blue diagram
panels, bold blue headings and dark text. Adapt that retro desktop character to
native touch layouts: compact rectangular controls, a framed import panel,
numbered Import / Review / Save markers and blue section rules. Keep the existing
system sans text; no deck artwork, remote font or presentation content is shipped.
Window chrome is decorative framing only, without pretend minimize/close buttons.
Status markers are informational and cannot bypass processing/save gates.

This is a task-focused application: playlist input, progress, review, export. Do not start with an oversized marketing hero, dashboards with invented statistics, or unnecessary onboarding.

## Current tokens

| Token | Value | Use |
| --- | --- | --- |
| `background` | `#E8E8E8` | Light silver workspace |
| `surface` | `#FFFFFF` | Work areas, cards, fields and dialogs |
| `surface-muted` | `#E5EEFC` | Information panels |
| `surface-hover` | `#C2DCFF` | Selected/hover surfaces from the reference |
| `silver` | `#CDCDCD` | Window frame |
| `border` | `#B7BCC4` | Decorative dividers only |
| `control-border` | `#62666D` | Visible input/control boundaries |
| `text` | `#121824` | Primary text |
| `text-secondary` | `#4B5260` | Secondary labels and hints |
| `primary` | `#0054C9` | Cobalt title bars, headings and CTA with white text |
| `focus` | `#003F99` | Focus on light surfaces; white outline on cobalt title bars |
| `error` | `#A01C35` | Error text/icon |

Validate actual combinations instead of assuming tokens pass. Project targets: at least 4.5:1 ordinary text, 3:1 large text and essential control/focus indicators. Pale decorative borders must not be the only affordance for an interactive control. Status always includes text/icon, never color alone.

Use a system sans stack initially; a self-hosted font is optional after performance testing. Body and semibold button labels 16px, secondary 14px, section titles 20–24px, main title 28–36px. Do not reduce editable input text below 16px on mobile. Use a 4px spacing scale, 3px control/card radii, a small solid-offset import-frame shadow, and 120–180ms transitions with reduced-motion support.

## Layout

- Desktop: centered workspace, maximum approximately 1120px. Compact top bar with product name and new-import action; review list carries the main visual weight. Metadata editor can be a side panel.
- Tablet: fluid single workspace with a drawer editor; avoid fixed desktop table widths.
- Phone: one column with stacked track cards, 48px cover thumbnail, clear title/artist hierarchy, visible Play and Edit controls, and full-width primary CTA. Metadata editing opens a sheet/dialog that survives the software keyboard.
- Review rows lead with the effective formatted song–artist–features name; the original YouTube title remains secondary and selectable. Show cover, duration, state and selection. Cached AI suggestions are explicit editor choices, followed by Save/Cancel; protected manual edits never change just because a result exists. Truncated display text must have a way to reveal/copy the complete name; never truncate stored metadata.
- Sticky player and finalization controls need reserved layout space, safe-area padding, and a tested keyboard layout. They must not cover the last track or each other.

Initial layout breakpoints: 640, 768 and 1024px; use intrinsic sizing, wrapping, and container needs rather than device names. Required test widths: 320, 390, 768, 1024 and 1440 CSS pixels; also test landscape and 200% text zoom. “Responsive to every device” means fluid layout and documented progressive enhancement, not a guarantee for every obsolete browser.

## Interaction requirements

- Targets at least 44×44 CSS pixels where practical; no hover-only or right-click-only controls.
- Visible keyboard focus; logical tab order; Escape closes/reverts; focus returns to the initiating control after dialogs.
- Track play buttons expose the song name and current action; progress has an accessible label. Announce major status changes politely, without reading every byte update.
- Edit fields: song name, artist(s), features, live filename preview. Explicit Save/Cancel. Keep user text during transient server errors.
- Save to Device shows selected count and is disabled with a visible reason while edits are pending or selected tracks are not ready.
- Processing uses real counts and named phases. For unknown totals use an indeterminate indicator plus the actual phase, not a fake percentage.
- Export-ready state exposes Return to review / Choose remaining songs before the ZIP/MP3 list. Downloaded songs show disabled selection/save actions from confirmed receipts. Disable a ZIP containing already saved songs and explain preparing the remaining selection.
- Offer Fill missing details when saving, enabled by default; explain source-title and `-` artist fallbacks without requiring per-song edits. Preserve optional missing fields and the original review warning.
- Loading, empty, partial success, AI unavailable, no cover, expired job, lost connection, and failed export each need a designed state and a useful next action.

## Mobile/PWA boundaries

Use standard browser audio triggered by a gesture. No autoplay on navigation, uncontrolled overlapping clips, or promise of uninterrupted background playback. Native file pickers/share sheets are enhancements, with a normal download link always available. Keep private media and signed URLs out of service-worker caches.

Test on actual iOS Safari and Android Chrome; browser emulation alone cannot prove file-saving, keyboard, install, or suspension behavior. Log exact devices/browser versions and observed limits in the acceptance evidence.
