`aria-label` can be used to give an explicit accessible name to an element. There are cases where you must be careful, as it is sometimes prohibited by the spec.

## Prohibited Roles

Do not use aria-label on elements with these roles:

- caption
- code
- definition
- deletion
- emphasis
- generic
- insertion
- mark
- paragraph
- presentation / none
- strong
- subscript
- suggestion
- superscript
- term
- time

## Example: Labeling a span

By default, spans are a prohibited role. There are two ways to give a span an accessible name.

Overriding the role:

```html
<span role="img" aria-label="thing">T</span>
```

Using a visually hidden element (see references/visually-hidden.md):

```html
<span>
	<span aria-hidden="true">T</span>
	<span class="visually-hidden">thing</span>
</span>
```
