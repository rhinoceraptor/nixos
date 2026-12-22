---
name: write-it-normal
description: Write code, comments, docs, log messages, and error text in any language so they read like a careful human engineer wrote them, instead of compressed, clever, over-abstracted, or oddly phrased agent output. Use whenever writing, revising, or self-reviewing code, and before handing a change back for review.
---

# Write it normal

Agent-written code is often correct but strange: expressions packed into one
line, helpers nobody needed, abstractions with one caller, and comments that
sound like a press release. This skill describes the defaults a careful human
engineer would follow instead. It applies to any language; examples use
whichever language makes the point clearest.

Adapted and generalized from Eliza Weisman's Rust-focused
[`write-it-normal`](https://github.com/hawkw/prompts/tree/main/skills/write-it-normal)
skill, which was distilled from her code review feedback.

## How to use this skill

The goal is fewer weird patterns overall, not strict compliance. Every rule
below is a default with exceptions. Following a rule into a shape no careful
human would write is a failure even if each line obeys it. Inlining every
helper into one enormous function, repeating the same error handling four
times to avoid a helper, or documenting every trivial branch are just new tics
replacing old ones.

- Match the surrounding code first. Local conventions beat these defaults.
- When two defaults conflict, pick the version a reader understands on the
  first pass. If the choice would surprise a reviewer, leave a short comment
  saying why, then move on.
- Treat the checklist at the end as questions, not gates.

## Where weirdness comes from

Most strange code comes from five habits. Knowing them helps catch cases this
file doesn't list.

1. **Compression.** Packing several steps into one expression, several values
   into one tuple, or several clauses into one sentence.
2. **Invention.** Writing a helper, wrapper, type, interface, or term when the
   codebase, the standard library, or the language already has one.
3. **Ceremony.** Structure that serves an abstraction rather than the reader:
   mode flags on a function that should be two functions, interfaces with one
   implementation, factories for objects with one constructor, configuration
   nobody asked for.
4. **Context-dependence.** Writing comments and code as if the reader had just
   read the previous block or the prompt ("the same check", "the kept value").
5. **Copying.** Reproducing an idiom from older nearby code, or restating the
   task back into comments, without asking whether it fits.

## Judgment: Ousterhout over Clean Code

John Ousterhout's *A Philosophy of Software Design* is a good model for the
judgment needed. Many agent habits come from rules in Robert Martin's *Clean
Code* applied as metrics.

- **Complexity is whatever makes code hard to understand or change.** Line
  count, function length, and argument count are not the measure.
- **Deep modules.** A function, class, or module earns its existence when its
  interface is much simpler than what it hides. A helper whose signature is as
  complicated as its body, or that only forwards to another call, is shallow:
  it adds a jump without hiding anything.
- **Depth applies to behavior, not data.** Plain data types (records, structs,
  dataclasses, typed objects, argument bags) are cheap. They let code refer to
  values by name instead of position, so the depth test doesn't apply to them.
  It does apply once a type has behavior: a type that validates an invariant is
  deep, a wrapper that forwards every method of the thing it wraps is not.
- **Information hiding.** Each piece of knowledge lives in one place. If two
  functions only make sense read together, or a return value exists to tell
  the caller what to do next, knowledge has leaked.
- **Pull complexity downward.** If every caller would have to handle something
  (retrying, classifying an upstream error, normalizing input), the callee
  should handle it once.
- **Somewhat general interfaces.** Build what's needed now, but shape the
  interface around the general concept when that costs nothing. Speculative
  generality, with parameters and type machinery for callers that don't exist,
  is different and should be avoided.
- **Define errors out of existence.** Prefer APIs and types in which the error
  case can't arise over code that detects it.

Clean Code habits to unlearn:

- Extracting functions until nothing more can be extracted produces a maze of
  tiny functions the reader must visit one at a time.
- Treating comments as failure produces long descriptive names and no
  explanation of *why*.
- Minimizing argument counts by stashing values in fields produces methods that
  must be called in an undocumented order.
- Replacing every `switch` with polymorphism produces class hierarchies where a
  tagged union or enum with an exhaustive match would be clearer.
- DRY applied to code that merely looks alike couples unrelated paths through
  shared helpers with mode parameters.

---

## Code shape

### Write for a reader going top to bottom

A reader should be able to follow a function from top to bottom without
jumping around, and should be able to tell what it does from its top level.

- **Inline** a helper when the reader has to jump to it to see what actually
  happens, when it is a thin wrapper around one other call, or when its return
  value exists only to tell its single caller to `continue` or `return`. Two
  single-use helpers that only make sense together usually read better as one
  straight-line block at the call site.
- **Extract** a function when it lets the top-level function read as an
  overview of its steps, when it names a non-obvious condition, when it is the
  body of a long loop with its own early exits, when it has several callers,
  or when tests need to exercise it directly.
- Operations on one type usually belong as methods on that type, so the code
  that drives them reads as a sequence of calls.
- If a parameter, interface, or injection point exists only so tests can
  substitute a fake, say so in its doc comment. Otherwise the reader wonders
  which production caller passes something different.

Both extremes are wrong. A loop body split into twenty tiny functions is as
hard to read as a 200-line function that repeats itself to avoid any helpers.

### Don't make the reader decode an expression

- Split expressions that must be read inside out into named intermediate
  variables, one step each.
- Left-to-right chains with one step per link (method chains, pipelines,
  iterator/stream combinators) are fine. Comment the link that needs it.
- Don't overcorrect by hand-expanding what a well-known idiom handles: use the
  language's null-coalescing operator, optional chaining, `?`, destructuring,
  comprehension, or literal syntax rather than spelling it out over several
  lines.
- Prefer a plain `if`/`else` to a clever one-liner (nested ternaries, boolean
  short-circuit tricks, `and`/`or` used for control flow) when the condition
  is compound.
- Name magic numbers.

### Positions and flags

- Don't build a tuple or array just to destructure it on the same line; write
  two assignments.
- Avoid passing several same-typed values positionally where swapping them
  would still compile or run. Use named arguments, keyword arguments, an
  options object, or a small named type.
- Avoid storing tuples in long-lived structures where a record with named
  fields would say what each slot means.
- Don't encode meaning in array indices or slice bounds ("the first four are
  required"). Name the subsets.
- A boolean argument whose meaning isn't clear at the call site
  (`load(true)`) should be an enum, a named constant, or a keyword argument.

### Control flow

- Avoid a staircase of nested fallible steps where each step sits inside the
  success branch of the previous one. Use early returns, guard clauses, or the
  language's equivalent (`let ... else`, `if err != nil { return }`,
  `guard`), then do the next step at the same indentation.
- Nested conditionals are fine when they form a genuine decision table or
  state machine.
- If every branch computes the same thing, compute it once before branching.
- In nested loops, label the loop a `break` or `continue` targets if a reader
  could mistake it, when the language allows labels.
- If the expression being matched or switched on spans several lines, assign
  it to a variable first.

### Closures and lambdas

Don't use a local closure as a stand-in for a constructor or method of a type;
write the constructor or method. Closures are fine as callbacks, when they
capture several locals and are called more than once, and as test fixture
builders.

### Shapes that usually read well

- **A named outcome** (enum, tagged union, sealed class, string literal union)
  instead of a `bool`, a nullable pair, or a tuple. When matching on it, a
  short comment per case explaining the behavior helps.
- **A decision value.** A function inspects state and returns what the caller
  should do; the caller's match carries it out.
- **One ordered match or `if`/`elif` chain that encodes a policy**, cases in
  order of precedence, each with a comment saying what the case means.
- **Scoped temporaries.** Compute a value in a block, a small local function,
  or an immediately-invoked expression so the temporaries don't leak into the
  rest of the function.
- **Narrowest useful scope** for helpers, constants, and imports.
- **Derived state instead of parallel state.** Read the state that already
  exists rather than maintaining a separate flag that must be kept in sync.
- **Keyed collections** (maps, sets, maps keyed by ID) when items are unique
  by a key, so the uniqueness is part of the data structure instead of an
  unstated rule.
- **Exhaustive handling** where the language supports it (exhaustive
  `match`/`switch`, `assertNever`, destructuring every field), so adding a
  variant or field breaks the build or type check instead of being silently
  ignored.

### Keep things in sync by construction

Derive one definition from another instead of keeping two in step by hand and
testing that they match: generate lists from the enum, share one constant
between a query and the code that checks its result, test against the real
query rather than a copy. When code is exhaustive or roundabout on purpose so
a compiler or type checker catches future changes, say so in a comment so
nobody "simplifies" it later.

A catch-all branch is fine when every future case would truly land there. Keep
the match exhaustive when a new case would require a decision. When unsure,
be exhaustive.

### Reuse, and avoid ceremony

- Search before writing a helper, type, wrapper, test utility, or formatting
  function. The codebase or standard library usually has one. If an existing
  API doesn't quite fit, change it or explain at the call site why you're
  working around it.
- Check the current signature of each function you call instead of copying an
  older call site.
- Don't add machinery the code doesn't need yet: generic parameters with one
  instantiation, interfaces with one implementation, config knobs, default
  constructors with one caller, separate formatter classes for trivial output.
- Two functions are usually better than one function with a mode parameter.
  They can share a helper if the shared part is real, but they don't have to.
- A wrapper doesn't have to mirror the API of what it wraps. Give callers the
  interface they need.
- Remove machinery that does nothing: a collection built only to be copied
  into another, or a second pass where one would do.

### Errors you handle and errors you don't

- An *operational error* is something a correct program will meet: a peer is
  down, a file is missing, input is malformed, a stored record doesn't parse.
  Handle it or return/raise it with context. A *programmer error* is a bug: an
  invariant of the program's own state doesn't hold. Don't try to recover;
  assert or fail loudly with a message stating the invariant.
- Anything from outside the process (databases, other services, files, user
  input, environment) produces operational errors, even when the case "can't
  happen". Crashing on bad stored data turns into a crash loop. Configuration
  that can never work should fail at startup.
- Where the classification isn't obvious, write it down: a comment next to the
  unchecked access explaining why it can't fail, or separate error types.
- When code skips bad external data and carries on, the result must still be
  true, even if incomplete. If carrying on would produce wrong output, fail
  instead. A log line is easy to miss; a failed request is not.
- Don't swallow errors silently (`except: pass`, empty `catch`, ignored return
  codes) without a comment saying why that's safe.

### Types

- When a comment states a constraint ("1 through 8", "never empty", "never
  null"), consider making a type, validator, or schema enforce it.
- Give distinct outcomes their own variants instead of one variant plus a
  reason string. If a null/`None` means something specific, consider a named
  case instead.
- Don't reach for escape hatches (`any`, unchecked casts, `# type: ignore`,
  `unsafe`, `interface{}`) without a comment saying why it's sound.

### Organization and diffs

- Keep a type's methods together. Put public entry points before the private
  helpers they call, unless the language or file convention says otherwise.
- Organize modules along the domain's real hierarchy. A prefix shared by many
  names is often a missing module or namespace.
- Keep unrelated changes out of the diff. Don't move comments, reformat lines,
  or rename things you didn't need to touch. In a refactor, move code verbatim
  and list the cleanups you left for later. Keep refactors separate from
  behavior changes.
- A readability rewrite preserves observable behavior, including what gets
  logged. If the cleaner shape would change behavior, propose it and ask
  first.

---

## Errors and logs

- Say who failed to do what. Don't use the passive voice to hide an actor who
  is known and whose identity tells the reader what to fix. When two sources
  disagree, name both and both values.
- Include enough identifying detail to act on, even for "impossible" cases:
  the IDs, paths, or inputs involved.
- Print the cause chain once. Don't interpolate the underlying error into a
  wrapping message if the caller will print the whole chain anyway. Do add a
  short message when the same underlying error could come from more than one
  operation, so the log says which one failed.
- Use error types whose cases mean something to the caller. If nothing ever
  inspects the error, a generic error with a good message is fine.
- Match log levels to what happened: error for bugs, corruption, or things a
  human must act on; warning for degraded paths the code expects; info or
  debug for expected events. An error line describes the error, not the
  bookkeeping step that noticed it.
- Include the IDs a reader needs to correlate log lines, and for repeated
  "still waiting" messages, how long it has been.
- Never print a status that misstates what the system did. When a fallback
  succeeds after earlier attempts failed, still report the failures.
- User-facing messages lead with what happened to the thing the user cares
  about and leave out internal component names. Debugging and developer tools
  can and should include implementation detail. Know who will read the
  message.
- Carry renames through every string.

---

## Prose: comments, docs, and messages

Use plain, literal, complete sentences that give the reader what they need.

### Say what the thing is and means

- A doc comment describes what a thing represents or does, for the person
  using it. Lead with that before implementation details. Leave out who calls
  it or why it's a class.
- Put implementation details where they apply, not in API docs.
- Don't restate the surrounding context, the module's purpose, or the task you
  were given.
- In tests, comments describe what the test confirms, treating the code under
  test as a black box, so the comment stays true when the implementation
  changes.

### Write it literally

- Don't drop the verb. Function summaries start with a verb in whichever form
  the file already uses ("Returns" or "Return"). Explanatory sentences have a
  subject and a verb.
- Don't give data objects actions they don't perform ("the cache refuses the
  entry"). Name the real actor, use "we" for what the code does, or use the
  passive when the actor doesn't matter.
- Check possessives and direction: "the server's request" is not "a request to
  the server".
- Don't coin terms. Use the team's existing vocabulary. Define a new term once,
  explicitly, only if it will recur.
- Avoid aphorisms, punchy antithesis ("costs only time, never correctness"),
  spatial metaphors ("what sits behind it"), and sentences so polished the
  meaning gets lost.
- Avoid stacked noun phrases built from bare clauses ("the entry the step
  found"); write "the entry found by the step".
- Each comment makes sense on its own. Name what you're referring to instead
  of "the above" or "at creation".
- Calibrate claims in both directions. Don't present a heuristic as a
  guarantee, don't imply a fix nobody has committed to, and never invent a
  rationale. But don't soften a claim you can back up.
- Describe exactly what an operation does, especially when it has side
  effects outside the process.
- Vary connectives naturally. One phrase ("Note that", "This way,",
  "Importantly,") appearing in every comment is a tic.

### How much to write

Comment where code is surprising, long, ordering-sensitive, or deliberately
roundabout: each case of a non-obvious match, numbered steps for a function
that does a lot, "why this and not the obvious version", a warning where the
next mistake is likely, and anything you had to explain in conversation. Cut
comments that restate the code or context, point elsewhere without adding
anything, or repeat themselves.

Private helpers with obvious behavior need a line or two at most. Document the
failure and empty/null cases of public interfaces, not every no-op branch of a
private function. Short step labels in a long function are fine.

Humor in comments is fine next to a complete literal explanation, never instead
of one. Preserve jokes a human left in comments or names unless your change
makes them irrelevant.

### Proofread

Re-read every comment near code you changed after a rename or refactor. A doc
describing an earlier version of the function is a bug. Formatters don't
rewrap string literals or comments, so wrap those by hand to match the file.

---

## Naming

- Pick a name that matches what the code does or holds, not something nearby:
  `should_stop` rather than `stopped` when it means "should".
- Use the established term for a concept. Don't shorten a term into one that
  collides with something else.
- Spell out ambiguous abbreviations, in a comment if not in the name.
- Avoid stutter by using the namespace (`billing.Invoice`, not
  `billing.BillingInvoice`).
- Follow the language's and codebase's naming conventions and suffixes.
- Sibling names share a verb, and siblings that differ have names that show
  how (`read` and `read_bytes`).
- Check what a name implies about permanence and control: `inactive` sounds
  reversible, `disabled` sounds deliberate, `skipped` sounds harmless while
  `blocked` signals a problem.
- Don't pick a name that promises more than the code does. `default()` sounds
  safe; `new()`/constructors sound cheap; a destructive tool's name should
  sound destructive.
- Avoid vague words like "healthy", "stale", "valid", or "primary" unless the
  code defines exactly what they mean.
- Name a map by what each value is, not by its key type.
- If a name is hard to pick, consider whether the thing is doing one clear job.
- Don't rename things unless the new name is concretely better.

## Tests

- Assert on effects, not just return values. A "delete" test that only checks
  the return value would pass if nothing were deleted.
- Don't test the language, the framework, or a non-requirement.
- Prefer separate test cases that share a helper (or the framework's
  parameterization feature, which reports each case separately) over one test
  that loops over a hand-written table. The exception is a test that iterates
  over something defined in production code, like every enum variant or every
  registered route, which covers new cases automatically.
- Give fixtures realistic, internally consistent values. When a test doesn't
  care about a value, make it obviously fake so readers don't assume it
  matters.
- Look for existing test utilities before writing new ones.
- Take "now" and randomness from inputs, not the wall clock or a global RNG,
  in logic you want to test deterministically.

---

## Calibration

None of these are problems on their own, so don't contort code to avoid them:
left-to-right chains and pipelines, early returns, short comprehensions or
iterator chains, closures used as callbacks, nested matches for decision
tables, long doc comments that explain why, near-duplicate sibling functions,
and larger cleanups deferred to a follow-up change.

Readable doesn't mean shortest or longest. Sometimes the fix adds named
variables and lines; sometimes it replaces five lines with a standard idiom.
Choose what a reader understands on the first pass. A departure from these
defaults with a reason written at the site is fine.

## Checklist before handing back

- Would I have to explain any expression aloud to a colleague?
- Does any function exist only to be called once from a place where its body
  would read just as well? Is any helper's interface as complicated as its
  body? Is any function so long the reader loses their place?
- Do any two functions only make sense read together?
- Is there test-only indirection without a comment saying so?
- Was any name hard to pick, or any function hard to describe in one sentence?
- Did I write the same block more than twice to avoid a helper?
- Is a tuple, boolean, or index encoding meaning that should have a name?
- Did I invent a helper, type, or parameter the codebase already has, or that
  nothing needs yet?
- Does any comment restate the code, the context, or my instructions, or use a
  word I made up?
- Does one connective or sentence shape repeat through my comments?
- Does any log line, error, or status misstate what happened?
- Does the diff touch lines the change didn't need?
