---
name: zustand
description: "Build or debug Zustand stores, selectors, and shared state in applications that use Zustand. Excludes generic state management and other store libraries."
allowed-tools: Read, Grep, Glob
---

# Zustand

Use a store for shared client state. Keep local interactions in the component and remote data in the existing query cache.
Extend the store that owns the behavior. Preserve its public API, action grouping, and storage contract.

## Selectors

Subscribe to the values the component uses. Export a reusable selector hook when several consumers need it.

```typescript
const selectedId = useItemsStore((state) => state.selectedId);
const selectItem = useItemsStore((state) => state.actions.selectItem);
```

Check the [selector patterns](references/patterns.md#selector-patterns) for derived collections or shallow comparison.

## Middleware and persistence

Choose middleware for the requested behavior. A selector change requires no new middleware.
For combined DevTools, persistence, and Immer, see [middleware configuration](references/patterns.md#middleware-configuration).

Use `persist` only for data that must survive a reload.
Select the necessary fields with `partialize`. Exclude actions, transient state, and credentials.

```typescript
persist(createSettings, {
  name: "settings",
  partialize: (state) => ({ theme: state.theme, locale: state.locale }),
});
```

Preserve existing storage keys. Check [migration and hydration](references/patterns.md#persistence-strategies) before changing stored data.

## Verification

Run the project’s type checks and relevant tests. Verify changed actions and selectors with the real store.
For persistence changes, check a fresh session and a reload with existing data. Confirm that actions remain usable.

See [store patterns](references/patterns.md) for the relevant slice, async action, or test setup.
