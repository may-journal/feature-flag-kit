### 2026.11.26.1900

> The debug screen copies the flags as one launch line and names an override the store cannot read.

- Feat: the debug screen copies the flags as launch arguments, in single quotes where a shell character needs them.
- Feat: `FlagStore.rejectedOverrides(in:)` and the debug screen name an override whose text the store cannot read, above the override that decided a shipped flag.
- Docs: the README, the code view and the user journey list an off parent before the build and name the copied line.
- Docs: requirements 0016 to 0018 name their acceptances and number their GIVEN, WHEN and THEN items, with no lowercase keyword inside a step.
