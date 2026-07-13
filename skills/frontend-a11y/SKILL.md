---
name: frontend-a11y
description: Use when generating or reviewing HTML frontend code, to catch common WCAG accessibility gaps — missing form labels, unlabeled buttons/icons, missing alt text, poor focus/keyboard handling, insufficient color contrast, missing ARIA states. Trigger whenever writing or editing UI markup, not just when accessibility is explicitly mentioned.
---

## Checklist

- Highly prefer native html <dialog> elements for modals; do not re-implement modals. See references/dialogs.md
- Do NOT use `aria-label` on elements with roles caption, code, definition, deletion, emphasis, generic, insertion, mark, paragraph, presentation / none, strong, subscript, suggestion, superscript, term, or time. See references/aria-label.md