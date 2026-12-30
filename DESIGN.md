# Spindle design system

*Write on paper. Follow the thread.*

This is the visual and interaction standard for Spindle. The [CSS tokens](spindle/core/static/core/tokens.css)
and [component sheet](docs/design/index.html) are available now. Open the HTML
file directly from a checkout to compare themes, edit the synthetic sample and
test keyboard focus. It needs no server, script or network connection.

The development page uses the shared tokens. The notebook surfaces below
are **designs for future work**. The [roadmap](docs/roadmap.md) sets the
release boundaries.

## Character and voice

Start with the space a reader needs to see the original ink. Give a notebook
the quiet structure of a library catalogue, with generous margins, a clear
title, page numbers and fine horizontal rules. Keep tools near the work.
Avoid decorative cards, gradients, simulated paper texture and dashboard metrics.

- Use the wordmark in the display face. The signature is a continuous fountain
  pen stroke forming an S with small connected nodes, as drawn in the component
  sheet. Leave a letter's width clear around it. Use the wordmark alone in a
  tight header. Hide decorative strokes from assistive technology.
- Use plain language and sentence case. Name the object and the consequence.
  “Save original” confirms what will be kept. When a file changes outside
  Spindle, say “Export stopped. The file changed. Compare both versions.”
- Distinguish **Original**, **Machine draft**, **Reviewed** and **Suggested**
  in words. Never place generated commentary in the transcription. Preserve
  the writer's spelling and line breaks, even when they look unexpected.

## Colour and surfaces

Load Django's `core/tokens.css` before component styles. Use the named properties
for every surface, including dialogs. Default to the system preference.
Setting `data-theme="light"` or `data-theme="dark"` on the document root
overrides it. Browsers without [paired colours](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/light-dark)
use system colours. Keep native forced colours enabled. Never tint, invert or
darken scans when the theme changes.

| Property | Light | Dark | Application |
| --- | --- | --- | --- |
| `--canvas` | `#FAF7EF` | `#1D1820` | Warm ivory reading area and page background |
| `--inset` | `#F2EEE5` | `#28212C` | Parchment margin, thumbnail rail or viewer surround |
| `--surface` | `#FFFDF8` | `#312835` | Editable fields, menus and dialogs |
| `--selected` | `#EEE3F2` | `#422F49` | Current row or search hit, paired with an underline or marker |
| `--ink` | `#33213C` | `#FAF7EF` | Deep aubergine headings, body and transcriptions |
| `--muted` | `#5F5960` | `#D1C6CF` | Graphite captions, dates and secondary information |
| `--rule` | `#D9D0C5` | `#564B5A` | Decorative rules only |
| `--border` | `#81747F` | `#AC9BAD` | Required field boundaries and control outlines |
| `--accent` | `#542568` | `#E0B7F0` | Fountain pen purple for links, primary fill and selection markers |
| `--accent-hover` | `#713B87` | `#EFCEFA` | Pointer over an action |
| `--accent-pressed` | `#411950` | `#CC9EE0` | Action held down |
| `--on-accent` | `#FFFDF8` | `#2C1436` | Text and icons on all three accent fills |
| `--focus` | `#824496` | `#E9BEFF` | Keyboard outline against the surrounding surface |
| `--success` | `#33624E` | `#9CD4B3` | Sage check and confirmation |
| `--warning` | `#80500D` | `#F0C477` | Uncertain word or decision required |
| `--danger` | `#A42E35` | `#FDA9AA` | Failure or destructive action |

Put ink, muted, accent and status colours on the first four surfaces. Use a
solid surface behind controls over imagery. Keep labels fully opaque. Mark
the current item with a visible cue and expose its state programmatically.

## Type and rhythm

Use local fonts. The display stack is Georgia, Iowan Old Style, Times New
Roman, serif. Controls and reading use system-ui, -apple-system, Segoe UI,
sans-serif. Reserve ui-monospace, SFMono-Regular, Consolas, monospace for IDs,
paths and code. Never fetch a font while opening a private page.

| Role | Property | Size / line height | Treatment |
| --- | --- | --- | --- |
| Page title, h1 | `--size-title` | 2–3rem / 1.15 | Display, regular, one per page |
| Section, h2 | `--size-section` | 1.625rem / 1.25 | Display, regular |
| Group, h3 | `--size-heading` | 1.25rem / 1.35 | UI, 600 |
| Transcription | `--size-reading` | 1.125rem / 1.7 | UI, regular, start aligned |
| Body and fields | `--size-body` | 1rem / 1.5 | UI, regular, 600 for labels |
| Metadata and short actions | `--size-small` | 0.875rem / 1.5 | UI, tabular numerals for page order |

Reserve the oversized italic treatment for the tagline. Use relative units
and respect user font settings. Keep prose within
`--measure` (68ch). Wrap long names and paths. Preserve spaces and newlines in
transcriptions with `white-space: pre-wrap` and allow long identifiers to wrap
visually without inserting characters. Set language and direction for the
content. Keep text selectable and comparison marks out of copied text.

- **Spacing** uses a 0.25rem step. The `--space-` suffixes 1, 2, 3, 4, 6, 8,
  12 and 16 yield 4, 8, 12, 16, 24, 32, 48 and 64px at a 16px base. Leave
  8px from label to field, 16px between rows and 32px between sections.
- **Edges** use 1px rules and 1px control borders. Keep paper square. Use
  `--radius-control` (6px) for inputs and actions, `--radius-panel` (8px)
  for overlays. Reserve `--shadow-overlay` for menus and dialogs. Never rely
  on a shadow to identify a boundary.
- **Icons** use a 24-unit grid, 1.8-unit round strokes and simple silhouettes.
  Keep a visible verb beside unfamiliar icons. Give icon-only buttons an
  accessible name. Hide redundant SVGs from the accessibility tree.

## Layout and controls

| Available width | Layout |
| --- | --- |
| Below 40rem | One column with 1rem margins. Stack tools, keep the main action in thumb reach and respect safe areas. |
| 40rem to below 64rem | 2rem margins. Show context above the work and keep secondary tools collapsible. |
| 64rem and above | Up to 3rem margins. Centre lists within `--width-content` (72rem). Let viewer and review reach `--width-wide` (90rem). |

Collapse earlier if either review pane would fall below 26rem. Keep source
order sensible when columns stack. Use native links for navigation and
buttons for actions. Start with Django forms and server-rendered results.
Enhance in place only when focus, history and recovery still work.

- **Actions.** Use one filled primary action per decision. Give secondary
  actions an outline or underlined link. Increase underline thickness on
  hover. Maintain a `--target` of 2.75rem (44px at the default size) in both
  directions for standalone targets, with 8px between unrelated controls.
  Make the capture action at least 56px tall.
- **Focus.** Apply `--focus-ring` (3px solid) with 3px offset on
  `:focus-visible`. Keep that gap clear around filled controls. Let the
  entire focused control scroll above sticky bars and the on-screen keyboard.
  On closing a dialog restore focus to its trigger. Support Escape to cancel.
- **Motion.** Use 120ms ease-out for hover feedback and 180ms for revealing
  a panel. The duration tokens become zero with reduced motion. Skip page
  turns, animated graph layout and automatic panning.
- **Forms.** Keep labels visible. Link hints and errors to the field. Explain
  why an action is unavailable. After a failed submission preserve entered
  text and focus an error summary with links to the affected fields.
- **Progress.** Announce a change once in a polite status region. Label
  indeterminate work “Queued” or “Processing”. Show percentages only when
  measurable. Keep the original accessible while recognition runs.
- **Empty.** Offer one next action. An empty library invites “Create notebook”.
  When a search finds nothing, preserve the query and offer to clear filters.
- **Outcome.** Confirm a save only after persistence. Keep warnings beside
  the affected text and provide a way to inspect uncertainty. Explain what
  survived an error and offer a safe retry. A conflict needs an explicit
  comparison. Never dismiss it on a timer or silently replace reviewed text.

## Planned surfaces

### Digital notebooks

| Surface | Desktop | Phone |
| --- | --- | --- |
| Notebook library | A single list led by notebook titles, page counts and last activity. Keep “Create notebook” adjacent to the heading. | Stack metadata beneath the title. Make the title a generous link. |
| Notebook detail | Lead with the label and capture action. Order rows by physical page number. Show review state and scan count. | Offer a page number field above the list and keep capture reachable below. |
| Capture | Confirm notebook and page before choosing a photo. Offer an ordinary file input and a preview. | Keep the selected notebook visible. Offer camera and file picker, then “Retake” and “Save original” near the bottom. Preserve the destination on cancellation. |
| Page viewer | Give the photograph the widest area. Fit the whole page initially. Put scan history, zoom, reset and previous/next outside the image. | Start with the image, then text. Provide zoom buttons alongside gestures. Keep navigation off the handwriting. |
| Transcription review | Align scan and text at the top in two panes. Label the source scan, draft and reviewed revision. Separate saving a draft from approval. | Switch between “Photo” and “Text” without losing unsaved text, caret, scroll or image zoom. Keep the comparison reachable while editing. |
| Search results | Lead with the literal query. Show one result per page, its notebook, number and a marked passage from approved text. | Stack passage and source. Returning from a page restores the query and result position. |
| Processing queue | List page, task and state. Show attempt details on demand and retry only the failed step. | Show a compact status beside each page, with details on a separate view. |
| Settings | Group by task. Separate the vault destination from model choices. Explain which data would leave the device before opt-in. | One group at a time. Keep the changed setting, its effect and the save action together. |

For an existing page, distinguish an identical retry from a different photo.
Ask before associating a new scan. Keep earlier scans reachable. A rescan
comparison starts from the last reviewed text. Vault conflicts show the last
export, current external file and newly approved revision with source labels.

### Later discovery

- **Related notes sidebar.** Show evidence, source page and link reason next
  to each suggestion. Keep accepted links distinct from candidates. Offer
  “Accept” and “Dismiss” beside each. On phones place the list after the
  transcription. Search gains filters and clearly labelled idea matches.
- **Knowledge graph.** Begin at one selected note. Use edge labels and line
  patterns for explicit, entity and similarity links. Provide a keyboard
  navigable list with the same evidence and actions. Lead with the list on
  phones. Include zoom and recenter controls and avoid drag-only interactions.
- **Entity detail.** Lead with the approved name and aliases, then linked
  passages. Keep ambiguous mentions in a separate review group. Stack these
  groups on phones and show both identities before confirming a merge.

## Review before shipping a surface

Target [WCAG 2.2 AA](https://www.w3.org/TR/WCAG22/). Check each changed flow
with synthetic content and record what was actually exercised.

1. Verify both themes and forced colours. Require 4.5:1 for text, 3:1 for
   large text and 3:1 for meaningful graphics, control boundaries and focus
   against adjacent surfaces. Check hover, selection, error and pressed states.
2. Navigate without a pointer, then with a screen reader. Check headings,
   landmarks, labels, announcements, dialog focus and alternatives to gestures.
   Describe a scan by notebook, page and capture. Pair it with its transcript
   when available and say when no text has been reviewed.
3. Confirm reflow at 320 CSS pixels, 200% text size and 400% browser zoom.
   Only the image or graph itself may require two-dimensional panning.
   Check portrait, landscape, one-handed capture and keyboard overlap.
4. Try long notebook titles, missing scans, connection loss, delayed results
   and concurrent edits. Verify the writer can recover their place and text.
