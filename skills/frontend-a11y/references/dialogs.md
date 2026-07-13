## Modal Dialogs

A modal dialog is one that overlays the current content, making all content underneath it inert. The native HTML dialog element implements important accessibility features such as tab trapping natively.

Example:

```html
<dialog>
  <button autofocus>Close</button>
  <p>This modal dialog has a groovy backdrop!</p>
</dialog>
<button>Show the dialog</button>
```

```js
const dialog = document.querySelector("dialog");
const showButton = document.querySelector("dialog + button");
const closeButton = document.querySelector("dialog button");

// "Show the dialog" button opens the dialog modally
showButton.addEventListener("click", () => {
  dialog.showModal();
});

// "Close" button closes the dialog
closeButton.addEventListener("click", () => {
  dialog.close();
});
```

NOTE: Even in React, you should use the showModal() and close() methods, as these are what signal to the browser that the dialog is modal. Do NOT use useState and `open`; that is for non-modal dialogs.
