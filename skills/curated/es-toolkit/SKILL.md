---
name: es-toolkit
description: "Use es-toolkit when a project or task specifies this library. Use its array, object, and string utilities instead of custom or native equivalents."
allowed-tools: Read, Grep, Glob
---

# es-toolkit Usage Guide

Use `es-toolkit` where the project or task specifies it. Prefer the library's equivalent functions over custom utilities.
Keep unrelated code unchanged. Check installed exports and behavior before a substitution.
Use [patterns and migration checks](references/patterns.md) for examples.

## Key Categories

| Category | Module | Common Functions |
|----------|--------|------------------|
| Array | `es-toolkit/array` | `compact`, `head`, `last`, `take`, `drop`, `uniq`, `chunk`, `flatten` |
| Object | `es-toolkit/object` | `merge`, `mergeWith`, `clone`, `cloneDeep`, `pick`, `omit` |
| String | `es-toolkit/string` | `trim`, `trimStart`, `trimEnd`, `kebabCase`, `camelCase`, `snakeCase` |
| Function | `es-toolkit/function` | `debounce`, `throttle`, `memoize`, `once` |
| Util | `es-toolkit/util` | `invariant` |

## Import Pattern

Import from the specific module.

```typescript
import { compact } from "es-toolkit/array";
import { merge } from "es-toolkit/object";
```

## Documentation

- **Official Docs**: https://es-toolkit.dev/
- **GitHub**: https://github.com/toss/es-toolkit
