---
name: xstate
description: "Design XState v5 state machines and actors. Integrate them with React, stores, and TanStack Query."
allowed-tools: Read, Grep, Glob
---

# XState v5 machines and actors

Check installed package versions and identify who owns state.

| Work | Guidance |
|---|---|
| Finite, hierarchical, or parallel states, guards, invoked actors, React integration, v4 machine migration | [Machine patterns](references/machine-patterns.md) |
| Server data, cache subscriptions, and mutations coordinated by a machine | [Query patterns](references/query-patterns.md) |
| Standalone Store v4, selectors, atoms, extensions, or bindings | Use the `xstate-store` skill for the installed version. |
| Existing store integrations that export `@xstate/store/react` | [Legacy store patterns](references/store-patterns.md) |

Read only the applicable sections. Machine and store versions are independent.
Do not introduce a second state owner or migrate a store just to connect an actor.

## Machines

- Model valid states and events explicitly. Use guards for pure conditions. Keep effects in actions and actors.
- Use typed `setup()`, event enums with uppercase names, and type-bound actions outside setup.
  Initialize dynamic context from `input`. Update it through `assign`. Use `enqueueActions` for ordered changes.
- Start actors you create and release owned resources when their owner stops.
  In React, use `useMachine` or `useActorRef` with the required input. Supply external implementations with `.provide()`.
- For migrations, check transition guards and actor lifetimes against the v5 patterns. Avoid legacy `cond` and `interpret` examples.

## TanStack Query

Let Query own server data and cache updates. Use the machine to coordinate transitions.
Pass `QueryClient` through machine input and context.
Wrap `QueryObserver` in a `fromCallback` actor. Handle its current result and subsequent changes.
Return the unsubscribe function. Keep mutation hooks in React and provide a `fromPromise` actor for the async call.
Update the cache in mutation callbacks.

## Verify

Run the project's type checks and affected tests. Exercise the changed transition and a rejected or failed path.
For subscriptions, verify that leaving the state ends delivery. For async work, check cancellation and late results.
For store changes, check that unrelated context survives and selectors receive the expected updates.
