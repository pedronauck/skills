# Foundations — Decide Where, Why, and Whether to Test

## Contents

- [Premise](#premise)
- [Principle 1 — Name the invariant before opening a test file](#principle-1--name-the-invariant-before-opening-a-test-file)
- [Principle 2 — Push every test to the lowest layer that can detect the failure](#principle-2--push-every-test-to-the-lowest-layer-that-can-detect-the-failure)
- [Principle 3 — Risk × likelihood drives effort](#principle-3--risk--likelihood-drives-effort)
- [Principle 4 — Test observable behavior, not implementation](#principle-4--test-observable-behavior-not-implementation)
- [Principle 5 — Coverage is a flashlight, not a target](#principle-5--coverage-is-a-flashlight-not-a-target)
- [Principle 6 — Declare the test boundary explicitly](#principle-6--declare-the-test-boundary-explicitly)
- [Principle 7 — Distinct risks at different layers](#principle-7--distinct-risks-at-different-layers)
- [The pyramid vs trophy debate is mostly semantic noise](#the-pyramid-vs-trophy-debate-is-mostly-semantic-noise)
- [Placement decision tree](#placement-decision-tree)
- [Preserve regression coverage](#preserve-regression-coverage)
- [Sources](#sources)

## Premise

Before you change a test, identify its invariant, owning layer, and canonical suite.
Reuse the existing suite and check for missing coverage before you add a case.

## Principle 1 — Name the invariant before opening a test file

Describe the expected behavior in concrete terms. Examples include the following invariants.

- "`invoice.total` never exceeds the sum of line-item subtotals after discounts and taxes."
- "A successful `POST /refund` reduces the customer's stored balance by exactly the refund amount."
- "The login screen rejects any input that does not contain `@` with the message `Enter a valid email`."

Replace vague goals such as "the form works" with an observable outcome.

## Principle 2 — Push every test to the lowest layer that can detect the failure

> "If a higher-level test spots an error and there's no lower-level test failing, you need to write a lower-level test."
> — Martin Fowler, *The Practical Test Pyramid* (https://martinfowler.com/articles/practical-test-pyramid.html)

> "Push your tests as far down the test pyramid as you can."
> — same source

> "I delete high-level tests that are already covered on a lower level… Beware of the sunk cost fallacy and hit the delete key."
> — same source

If a higher layer detects a failure, identify the lowest layer that can reproduce the same cause.
Keep checks for distinct behavior, such as process wiring or persistence.

## Principle 3 — Risk × likelihood drives effort

> "Risk-based testing helps teams work smarter by testing what's most likely to break and cause serious problems."
> — Tricentis, *A detailed guide to risk-based testing* (https://www.tricentis.com/learn/risk-based-testing)

> "Not all features in a software system are equally important or risky… Prioritization ensures you're testing what's most likely to fail and what would cause the most damage if anything fails."
> — same source

Use the likelihood and impact of a failure to prioritize missing coverage.
Add a test only if it detects a relevant failure that the existing checks miss.

## Principle 4 — Test observable behavior, not implementation

> "Don't reflect your internal code structure within your unit tests. Test for observable behaviour instead."
> — Fowler, *The Practical Test Pyramid* (https://martinfowler.com/articles/practical-test-pyramid.html)

> "Private methods should generally be considered an implementation detail. That's why you shouldn't even have the urge to test them."
> — same source

> "Implementation-focused: `expect(page.locator('#error-message.visible')).toBeVisible();` ✅ User-focused: `expect(page.getByText('Please enter a valid email')).toBeVisible();`"
> — Kyrre, *Pragmatic Guide to Playwright Testing* (https://www.kyrre.dev/blog/the-pragmatic-guide-to-playwright-testing)

Reject any test whose name reads "calls method X" or "passes Y to internal helper". Replace with "given input → produces outcome / observable state change".

## Principle 5 — Coverage is a flashlight, not a target

> "A high code coverage percentage isn't an indicator of success, and it doesn't imply high code quality."
> — Microsoft, *Unit testing best practices for .NET* (https://learn.microsoft.com/en-us/dotnet/core/testing/unit-testing-best-practices)

> "Code coverage tells you what code was executed, but not how well your tests can actually detect problems."
> — testRigor, *Understanding Mutation Testing* (https://testrigor.com/blog/understanding-mutation-testing-a-comprehensive-guide)

> "No test is inherently useful just because it exists."
> — Artem Zakharchenko, *The True Purpose of Testing* (https://www.epicweb.dev/the-true-purpose-of-testing)

Use coverage to find untested paths. Check whether those paths need protection.
If an assertion looks weak, reproduce a known defect or use a targeted mutation in isolation.
Apply the project’s existing thresholds.

## Principle 6 — Declare the test boundary explicitly

> "Automated tests rarely involve your entire system… There's often a place where you draw the line. The boundary."
> — Artem Zakharchenko, *What is a test boundary* (https://www.epicweb.dev/what-is-a-test-boundary)

When suite ownership is unclear, document the boundary in the project’s usual format. Here is an optional example.

```
// Suite boundary
// IN:  the discount calculator pure function
// OUT: HTTP, database, downstream pricing service (owned by /tests/integration/pricing.test)
// Invariant: discount never exceeds the configured cap
```

## Principle 7 — Distinct risks at different layers

> "Most teams focus only on macro-level testing, which usually results in multiple issues in production… when item prices in production are negative or show an unexpected number of decimals, order creation breaks."
> — Thoughtworks, *Seven guiding principles in testing* (https://www.thoughtworks.com/en-us/insights/blog/testing/seven-guiding-principles-testing)

A calculator test can check the discount cap. A checkout flow can verify that the server stores the discounted total.
Use both layers when both risks apply. Reuse existing checks for each invariant.

## The pyramid vs trophy debate is mostly semantic noise

> "People love debating what percentage of which type of tests to write, but it's a distraction. Nearly zero teams write expressive tests that establish clear boundaries, run quickly & reliably, and only fail for useful reasons. Focus on that instead."
> — Martin Fowler, *On the Diverse And Fantastical Shapes of Testing* (https://martinfowler.com/articles/2021-test-shapes.html)

> "Honeycomb advocates' 'unit test' is what I'd call 'solitary' and their 'integration test' is what I'd call 'sociable' — so the pyramid-vs-honeycomb argument is largely moot."
> — same source

> "The more your tests resemble the way your software is used, the more confidence they can give you."
> — Kent C. Dodds, *The Testing Trophy and Testing Classifications* (https://kentcdodds.com/blog/the-testing-trophy-and-testing-classifications)

The trophy is the pyramid with the word "unit" redefined to mean *sociable* (collaborators left in). Both shapes are healthy when:

- Lower layers are fast and isolated.
- Higher layers prove integrations the lower layers cannot.
- No invariant is duplicated across layers without an explicit reason.

Argue about shape *only* after the boundary contract for each suite is named. Otherwise the debate hides the real placement bugs.

Important caveat from Dodds himself: he restricts the Trophy framing to *single-codebase or monolith* views. Do not invoke "trophy" to justify cross-microservice integration testing.

## Placement decision tree

| Behavior to verify | Owning suite |
| --- | --- |
| Calculation or local decision | Unit tests with independent expected results |
| Adapter response handling | Unit tests with fixtures at the I/O boundary |
| Database constraints or transactions | Integration tests against the supported database |
| Routing, serialization, or middleware | Integration tests through the actual request path |
| Interaction across screens | Existing end-to-end suite or the application |

Use the first applicable layer that can detect the failure. Verify integration claims through the real boundary.

## Preserve regression coverage

Before you remove a duplicate test, confirm that the retained suite detects the same failure.
Preserve distinct wiring, recovery, and integration checks.
Repair brittle assertions against the public contract.
Investigate skipped tests before you retire coverage. A missing owner alone does not justify removal.

## Sources

- Martin Fowler — *The Practical Test Pyramid* — https://martinfowler.com/articles/practical-test-pyramid.html
- Martin Fowler — *On the Diverse And Fantastical Shapes of Testing* — https://martinfowler.com/articles/2021-test-shapes.html
- Kent C. Dodds — *The Testing Trophy and Testing Classifications* — https://kentcdodds.com/blog/the-testing-trophy-and-testing-classifications
- Microsoft — *Unit testing best practices for .NET* — https://learn.microsoft.com/en-us/dotnet/core/testing/unit-testing-best-practices
- Tricentis — *A detailed guide to risk-based testing* — https://www.tricentis.com/learn/risk-based-testing
- Thoughtworks — *Seven guiding principles in testing* — https://www.thoughtworks.com/en-us/insights/blog/testing/seven-guiding-principles-testing
- Artem Zakharchenko — *The True Purpose of Testing* — https://www.epicweb.dev/the-true-purpose-of-testing
- Artem Zakharchenko — *What is a test boundary* — https://www.epicweb.dev/what-is-a-test-boundary
- testRigor — *Understanding Mutation Testing* — https://testrigor.com/blog/understanding-mutation-testing-a-comprehensive-guide
- Kyrre — *Pragmatic Guide to Playwright Testing* — https://www.kyrre.dev/blog/the-pragmatic-guide-to-playwright-testing
- LexingtonSoft — *Code Coverage Best Practices* (PDF) — https://www.verifysoft.com/Code-Coverage-Best-Practices-LexingtonSoft-white-paper.pdf
- QASphere — *Exploratory Testing: A Practical Guide* — https://qasphere.com/blog/exploratory-testing-guide
