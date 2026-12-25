# Types

**A value's type says which state it is in, and holds only what exists in that state.**

1. **One variant per state.** Model data whose shape changes with its state as a discriminated union. A nullable, optional or emptied field (`null`, `""`), or a stand-in string such as `"none"`, that means "hidden" or "not there yet" is a missing variant.
2. **Name every variant.** Give each variant its own named type, and build the union from those names. Code that handles one variant then names it, where it would otherwise need `Extract<…>` or `Exclude<…>`.

## Example

The reader can't tell which fields go together, and the type allows a lent book with no due date:

```ts
type LibraryBook = {
  title: string;
  borrower: string; // "none" when it is on the shelf
  dueOn: Date | null;
  reportedLostOn?: Date;
};
```

The same data, with one named variant per state:

```ts
type AvailableBook = { status: "available"; title: string };
type LentBook = { status: "lent"; title: string; borrower: string; dueOn: Date };
type LostBook = { status: "lost"; title: string; reportedLostOn: Date };

type LibraryBook = AvailableBook | LentBook | LostBook;

function sendReminder(book: LentBook) {
  notify(book.borrower, `"${book.title}" is due on ${formatDate(book.dueOn)}`);
}
```
