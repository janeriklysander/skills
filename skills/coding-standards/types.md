# Types

**A value's type says what the value is and which state it is in, and holds only what exists in that state.**

1. **One variant per state.** Model data whose shape changes with its state as a discriminated union. A nullable, optional or emptied field (`null`, `""`), or a stand-in string such as `"none"`, that means "hidden" or "not there yet" is a missing variant.
2. **Name every variant.** Give each variant its own named type, and build the union from those names. Code that handles one variant then names it, where it would otherwise need `Extract<…>` or `Exclude<…>`.
3. **Model a domain value as a value object.** An identifier, a title or an amount gets its own class instead of a `string` or `number`. The class checks its value in the constructor and holds it in one `private readonly` field. golden-path's README shows [the form, and what its lint rule enforces](https://github.com/janeriklysander/golden-path#value-objects).
4. **Keep a value object with its concept.** `TicketIdentifier` lives in `ticket.ts`, not in a file named after the pattern, such as `value-objects.ts`.
5. **Give it the behaviour that belongs to the value.** Add a method when something uses it, and leave out the rest.
6. **Compare value objects with `equals`.** `===`, `includes`, `Set` and `Map` keys compare the object, not its value, and nothing warns about it.
7. **Convert at the edges.** Give JSON, storage and other APIs the primitive they expect, and construct the value object again when the value comes back.

## Example: one variant per state

The reader can't tell which fields go together, and the type allows a lent book with no due date:

```ts
type LibraryBook = {
  title: BookTitle;
  borrower: MemberName | "none";
  dueOn: Date | null;
  reportedLostOn?: Date;
};
```

The same data, with one named variant per state:

```ts
type AvailableBook = { status: "available"; title: BookTitle };
type LentBook = { status: "lent"; title: BookTitle; borrower: MemberName; dueOn: Date };
type LostBook = { status: "lost"; title: BookTitle; reportedLostOn: Date };

type LibraryBook = AvailableBook | LentBook | LostBook;

function isOverdue(book: LentBook, today: Date): boolean {
  return book.dueOn < today;
}
```

## Example: a value object

Any string passes for a ticket identifier, a title included:

```ts
interface Ticket {
  identifier: string;
  blockedBy: string[];
}

function isBlockedBy(ticket: Ticket, blocker: Ticket): boolean {
  return ticket.blockedBy.includes(blocker.identifier);
}
```

With the `TicketIdentifier` class beside `Ticket` in `ticket.ts`, only a checked identifier fits. It is compared by value, and becomes a string on its way into JSON:

```ts
interface Ticket {
  identifier: TicketIdentifier;
  blockedBy: TicketIdentifier[];
}

function isBlockedBy(ticket: Ticket, blocker: Ticket): boolean {
  return ticket.blockedBy.some((identifier) => identifier.equals(blocker.identifier));
}

function toJson(ticket: Ticket): string {
  return JSON.stringify({
    identifier: ticket.identifier.toString(),
    blockedBy: ticket.blockedBy.map((identifier) => identifier.toString()),
  });
}
```
