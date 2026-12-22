# Tests

**A reader can explain the expected result from the test body alone.**

1. **Show the cause.** Every fact that decides the result is in the test body. If a page size of 1 puts an item on page two, the test sets the page size.
2. **Use a real cast.** Everything a scenario mentions exists in it, with its own state. Change that state with an action, such as `library.returnBook("Dune")`, instead of swapping in a second fixture.
3. **Pick values that read at a glance.** Use a few low, distinct ids, and values that could occur in real life.
4. **Name helpers after what happens.** A helper is one event in the domain's words, and its name covers everything it does, including letting time pass: `dayPasses()`.
5. **Make every visible value matter.** A number or argument in the test body makes the reader look for its meaning. Move the ones that don't affect the result into a helper.
6. **Test one behaviour, and name the test after it.** The name tells the same story as the body.
7. **Assert the outcome, not its wording.** Check the fact the scenario is about, such as who was notified. Exact text belongs only in the tests of the code that writes that text.

## Example

The reader can't tell who holds the book, why three days pass, or why Ben is notified:

```ts
it("handles returned books", async () => {
  library.load([hold("H-102", "B-101", "returned")]);
  await library.runUntil(3 * day);
  expect(library.sent).toEqual(["NOTIFY ben: 'Dune' is ready (H-102)"]);
});
```

The same behaviour, with its cause in view:

```ts
it("notifies Ben when Ada returns the book he is waiting for", async () => {
  library.lend("Dune", { to: "Ada" });
  library.reserve("Dune", { by: "Ben" });

  library.returnBook("Dune");
  await library.runDailyNotifications();

  expect(library.notified).toEqual(["Ben"]);
});
```
