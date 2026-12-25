# Readability

**Code reads like prose: its names and structure tell the reader what it does.**

1. **Explain with names and structure.** When code needs a comment to say what it does, rename or restructure it until the comment has nothing left to add.
2. **Comment only the surprising.** A comment gives the reason for logic that is surprising or non-obvious, such as a platform constraint or a deliberate ordering.

## Example

The comments repeat the code, and the one surprising step goes unexplained:

```ts
// Check if the member can borrow
if (member.loans.length < 5 && member.fines === 0) {
  // Save the loan
  await loans.save(loan);
  // Send the receipt
  await receipts.send(loan);
}
```

The names carry the meaning, and the comment explains the ordering:

```ts
if (canBorrow(member)) {
  // Save first: a receipt can't be recalled if saving fails.
  await loans.save(loan);
  await receipts.send(loan);
}
```
