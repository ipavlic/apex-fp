# AGENTS.md

Guidance for AI agents and contributors working on Apex FP, a library of functional constructs for `SObject` collections in Salesforce Apex.

## Design principles

These are ranked. When two conflict, the higher one wins.

### 1. CPU and heap performance come first

Apex FP runs inside its users' transactions and spends their governor limits: 10s CPU / 6MB heap synchronous, 60s / 12MB asynchronous. Every cost the library adds, users pay on every record.

- **Keep the per-record path lean.** Code inside a loop over records is the hot path. Avoid extra method calls, extra map lookups, string operations, `try/catch` setup and describe calls there.
- **Do per-call work once, outside the loop.** Resolve `Schema.SObjectField` names, split relation paths and pick the comparison strategy before you iterate, not for each record.
- **Prefer direct access when it's possible.** For example, `rec.get(field)` with a field token is cheaper than going through `Fn.path()` for a path with no dots.
- **Don't build intermediate collections.** Build the result in its final type in one pass. Don't build a `List<Object>` or `Map<Object, ...>` and then copy it into a typed one. If you must copy, copy references, not records.
- **Use as few map operations per record as possible.** Use `get`, then `put` only if the result is null, instead of `containsKey` + `put` + `get`.
- **Allocate lazily and size sensibly.** Don't create collections that might go unused.
- **Measure changes to hot paths.** Use anonymous Apex with `Limits.getCpuTime()` and `Limits.getHeapSize()` on a realistic volume (for example 10k in-memory records), and compare before and after in the same org. Report the numbers in the PR. `Limits.getHeapSize()` only reports live heap, so temporary allocations do not show up.

### 2. Keep the number of top-level classes low

All classes deploy into the subscriber org's global namespace, which has no namespace prefix (see `sfdx-project.json`). Every top-level class name can clash with a user's own classes.

- **Don't add a top-level class without a strong reason.** Prefer an inner class of an existing top-level class.
- **Inner classes are fine and encouraged** for implementation details: stream stages, conditions, comparers, readers and similar helpers.
- **Keep the public entry points few and recognizable**: `SObjectCollection`, `SObjectStream`, `Fn`, the other collection and optional types, and the function interfaces users implement. Everything else is an inner class, mostly of `Fn` (`Fn.MatchFields`, `Fn.MapToSObject`, `Fn.FieldPath` and so on). Users reach the builders through the `Fn` entry points (`Fn.Match`, `Fn.MapTo`, `Fn.Modify`, `Fn.NotNull`) and pass them straight to a collection or stream, so they rarely write the inner class names.
- **Note Apex's limits on inner classes.** They can't contain their own inner classes or declare static members, so constants, caches and static helpers live in the outer class (see the top of `Fn`). An interface that users implement must stay top-level or be referenced as `Outer.Inner`. Factor this into API design.
- **Renaming or moving a public class breaks users.** Folding existing top-level classes into inner classes is welcome, but it's a breaking change. Flag it clearly.

### 3. Lines of code are not a concern

The number of lines doesn't matter in itself. Duplication is acceptable whenever it buys performance (principle 1) or avoids a new top-level class (principle 2).

- **Typed, specialized loops are fine**, such as one `pluck` loop per return type. Use them instead of a shared generic helper if the helper adds per-record work, casts or intermediate collections.
- **Refactor for less code only if performance is the same or better.** Back that up with a measurement.
- **Readability still matters.** Keep duplicated code consistent across its variants so a fix to one is easy to apply to all.

## Other conventions

- **Language:** Apex, source API version 68.0. Indent with tabs.
- **Layout:** `force-app/main/default/classes/` with `collection/`, `function/` (`function/interface/` for interfaces), `stream/` and `util/`. Tests go in `test/`, mirroring that structure, with one test class per top-level class (`FnTest` covers everything inside `Fn`).
- **Tests:** every change needs tests. Use `@IsTest(IsParallel=true)` where possible, and build records in memory with `TestUtility.getFakeId` rather than DML. CI runs the tests in a scratch org (`.github/workflows/ci.yml`).
- **Sharing:** the library doesn't query the database. Declare every class `with sharing` (interfaces and enums can't have a declaration), so code scanners don't flag it.
- **Docs:** public API docs live in `website/docs/api/`. Update the matching page when you change a public method. `website/versioned_docs/` holds frozen copies of released docs: leave them alone unless you're fixing that release's docs (see `website/README.md`). Doc file names match Apex class names; a page for an inner class is named after the inner class (`MatchFields.md` documents `Fn.MatchFields`).
- **Public API:** treat every `public` member as API that users depend on. Prefer additive changes, and call out behaviour changes, such as how nulls or string case are handled, explicitly.
