# es-toolkit Patterns and Best Practices

Apply these examples within the project's utility policy. Preserve the behavior of existing callers.

## Import Patterns

Always import from specific modules for optimal tree-shaking:

```typescript
// Good: Import from specific modules
import { compact } from "es-toolkit/array";
import { merge, clone } from "es-toolkit/object";
import { trim } from "es-toolkit/string";
import { invariant } from "es-toolkit/util";
```

## Common Use Cases

### Array Operations

```typescript
import { compact, head, last, take, drop, uniq } from "es-toolkit/array";

// Filter empty values
const cleaned = compact([1, null, 2, undefined, 3]); // [1, 2, 3]

// Get first/last element
const first = head(array); // safer than array[0]
const lastItem = last(array); // safer than array[array.length - 1]

// Take/drop elements
const first3 = take(array, 3);
const withoutFirst3 = drop(array, 3);

// Remove duplicates
const unique = uniq([1, 2, 2, 3]); // [1, 2, 3]
```

### Object Operations

```typescript
import { merge, mergeWith, clone, cloneDeep, pick, omit } from "es-toolkit/object";

// Deep merge objects
const merged = merge({}, obj1, obj2);
const customized = mergeWith({}, obj1, obj2, customizer);

// Clone objects
const cloned = clone(obj); // shallow clone
const deepCloned = cloneDeep(obj); // deep clone

// Pick/omit properties
const picked = pick(obj, ["a", "b"]);
const omitted = omit(obj, ["c", "d"]);
```

### String Operations

```typescript
import { trim, trimStart, trimEnd, kebabCase, camelCase } from "es-toolkit/string";

const cleaned = trim("  hello  "); // "hello"
const kebab = kebabCase("HelloWorld"); // "hello-world"
const camel = camelCase("hello-world"); // "helloWorld"
```

### Utility Functions

```typescript
import { invariant } from "es-toolkit/util";
import { debounce, throttle, memoize } from "es-toolkit/function";

// Runtime assertions
invariant(condition, "Error message");

// Function utilities
const debounced = debounce(fn, 100);
const throttled = throttle(fn, 100);
const memoized = memoize(fn);
```

## When to Use es-toolkit

### Available replacements

- **Array operations**: `compact`, `head`, `last`, `take`, `drop`, `uniq`, `chunk`, `flatten`
- **Object operations**: `merge`, `mergeWith`, `clone`, `cloneDeep`, `pick`, `omit`
- **String operations**: `trim`, `trimStart`, `trimEnd`, `kebabCase`, `camelCase`, `snakeCase`
- **Function utilities**: `debounce`, `throttle`, `memoize`, `once`
- **Runtime assertions**: `invariant` from `es-toolkit/util`
- **Type guards**: `isNil`, `isNotNil`, `isPlainObject`, `isPrimitive`

### When Native Methods Are Acceptable:

- Simple operations that don't have es-toolkit equivalents
- Operations where native performance is sufficient and es-toolkit doesn't add value
- Operations that are already optimized in the runtime (e.g., `Array.map`, `Array.filter` for simple cases)

## Migration checks

- Compare empty input, missing values, and return types before changing indexing or trimming.
- For filtering, check whether callers need to retain `0`, `false`, or empty strings.
- Distinguish shallow copies from deep merges. Check mutation, nested keys, arrays, and object identity.
- For debounce and throttle, preserve timing, cancellation, and cleanup behavior.
- Keep the error type and message required by callers.
- Run the project's type checks and affected tests. Limit replacements to the requested scope.

## Documentation

- **Official Docs**: https://es-toolkit.dev/
- **GitHub**: https://github.com/toss/es-toolkit
