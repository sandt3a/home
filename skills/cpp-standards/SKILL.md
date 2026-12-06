---
name: cpp-standards
description: C++ coding standards and style rules. Use whenever writing, reviewing, or modifying C++ code (any .cc/.cpp/.h/.hpp file) in any project. Modern C++23 idioms are mandatory. Covers house formatting, clang-format/clang-tidy, naming, and testing.
---

# C++ Code Standards

Default to C++23 and write modern C++ first. Formatting follows this house
style: 4-space indent, K&R braces, 80 columns. It is not Google style. A
project that already ships its own `.clang-format` wins over this file.

## Formatting

- 4 spaces per indent level, never tabs. Continuation lines indent 4 more.
- K&R braces: the opening `{` stays on the same line as
  `if`/`for`/`while`/`switch`/function; `else`/`catch` follow the closing
  brace on the same line.
- 80-column limit; wrap long expressions with a 4-space continuation.
- No space before a colon: `class Derived: public Base`,
  `enum class MsgType: uint8_t`, `Derived(): value(0)`,
  `for (int value: values)`, `int value: 3`. Labels (`public:`,
  `case 1:`) follow the same rule.
- Bind `*` and `&` to the type: `Client* client`, `const std::string& name`.
- One statement per line. A single-statement body may omit braces;
  anything longer must use braces.
- Wrap translation-unit-local code in `namespace { ... }  // namespace`.
- Every C++ project keeps a `.clang-format` copied from the block below;
  do not hand-tune it per project without a reason.

Canonical `.clang-format`:

```yaml
BasedOnStyle: LLVM
IndentWidth: 4
AccessModifierOffset: -4
ColumnLimit: 80
PointerAlignment: Left
DerivePointerAlignment: false
SpacesBeforeTrailingComments: 2
SpaceBeforeCtorInitializerColon: false
SpaceBeforeEnumUnderlyingTypeColon: false
SpaceBeforeInheritanceColon: false
SpaceBeforeRangeBasedForLoopColon: false
SpaceBeforeCaseColon: false
BitFieldColonSpacing: After
```

Run `clang-format -i` on changed files. If `clang-format` is not installed,
use `uvx clang-format -i <files>`.

## Naming (house style)

- Types, classes, structs, enums: `PascalCase`
- Functions, methods, variables, parameters: `snake_case`
- Constants (`constexpr`, `inline constexpr`, immutable globals) and enum
  values: `UPPER_SNAKE_CASE`
- Members: `snake_case`, no `m_` prefix and no trailing underscore
- Macros: `UPPER_SNAKE_CASE`
- Namespaces: `snake_case`
- Headers: `snake_case.hpp`; sources: `snake_case.cpp`. An existing project
  may keep its own extension consistently.
- Avoid global mutable state; when a global is unavoidable, name it
  `snake_case` like any other variable.

## Modern C++ first

Write C++23, not "C with classes". If the standard library already provides
the facility, use it instead of a C API or a hand-written loop.

- Use `std::abs` (overloaded for `int`, `long`, `long long`, and floating
  point) — never `llabs`, `labs`, or `fabs`.
- Use `std::ranges` algorithms (`std::ranges::sort`, `std::ranges::find`,
  ...) instead of iterator-pair algorithms.
- Use `std::string_view`/`std::span` for non-owning views; prefer
  `std::string`/`std::vector`/`std::array` over C arrays and raw pointers.
- Use `std::optional`/`std::variant` instead of sentinel values and unions.
- Use `std::clamp`, `std::gcd`, `std::numbers`, `std::format` instead of
  hand-rolled equivalents.
- Use `nullptr`, `constexpr`/`consteval`, structured bindings, and `auto`
  where appropriate.
- Raw `new`/`delete`, C-style casts, `printf`-style formatting, and C-style
  arrays/strings are red flags in new code.

## Language rules

- Prefer modern C++: `auto`, range-for, `std::string_view`, `std::span`,
  `constexpr`, `[[nodiscard]]`, concepts over SFINAE.
- RAII everywhere; no naked `new`/`delete`, use
  `std::unique_ptr`/`std::shared_ptr` (`make_unique`/`make_shared`).
- Avoid raw owning pointers and C-style casts; use
  `static_cast`/`reinterpret_cast` explicitly.
- Pass by value for cheap types, `const&` or `string_view`/`span` for
  views; return by value.
- Mark functions `const`, `noexcept`, `[[nodiscard]]` where appropriate.
- No exceptions for control flow; no `using namespace` in headers.
- Prefer `std::` facilities over platform APIs unless interacting with
  OS/ABI.
- Keep functions short and single-purpose; avoid macros, prefer
  `inline`/`constexpr`/templates.

## Tooling

- Format with `clang-format` using the canonical config above.
- Lint with `clang-tidy`
  (`-checks=bugprone-*,modernize-*,performance-*,cppcoreguidelines-*` as a
  starting point).
- Build with CMake + Ninja; enable `-Wall -Wextra -Wpedantic -Werror`
  where practical.

## Testing

- Use GoogleTest or Catch2; tests live next to the code under test
  (`*_test.cpp`) and run via CTest.
