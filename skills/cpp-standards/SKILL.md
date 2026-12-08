---
name: cpp-standards
description: Modern C++23 house standards: formatting, naming, build flags, clang-format/clang-tidy. Use for any .cc/.cpp/.h/.hpp file you write or review.
---

# C++ Code Standards

Default to C++23 and write modern C++ first. A project that already ships its
own `.clang-format` wins over this file.

## Formatting

- 4-space indent, never tabs; continuation lines indent 4 more; 100 columns.
- K&R braces: the opening `{` stays on the same line as the
  `if`/`for`/`while`/`switch`/function; `else`/`catch` follow the closing
  brace on the same line.
- No space before a colon: `class Derived: public Base`,
  `enum class MsgType: uint8_t`, `Derived(): value(0)`,
  `for (int value: values)`, `int value: 3`, including labels
  (`public:`, `case 1:`).
- Bind `*` and `&` to the variable: `Client *client`, `const std::string &name`.
- One statement per line; a single-statement body must use braces.
- Copy the canonical `.clang-format` below into every project; do not
  hand-tune it per project without a reason.

```yaml
BasedOnStyle: LLVM
IndentWidth: 4
AccessModifierOffset: -4
ColumnLimit: 100
PointerAlignment: Right
SpacesBeforeTrailingComments: 1
SpaceBeforeCtorInitializerColon: false
SpaceBeforeEnumUnderlyingTypeColon: false
SpaceBeforeInheritanceColon: false
SpaceBeforeRangeBasedForLoopColon: false
SpaceBeforeCaseColon: false
BitFieldColonSpacing: After
```

Run `clang-format -i` on changed files; if not installed,
use `uvx clang-format -i <files>`.

## Naming

- Types, classes, structs, enums: `PascalCase`.
- Functions, methods, variables, parameters, members, namespaces: `snake_case`;
  members have no `m_` prefix and no trailing underscore.
- Constants (`constexpr`, `inline constexpr`, immutable globals), enum values,
  and macros: `UPPER_SNAKE_CASE`.
- Headers: `snake_case.hpp`; sources: `snake_case.cpp`. An existing project may
  keep its own extension consistently.
- Avoid global mutable state; if unavoidable, name it like a variable
  (`snake_case`).

## Modern C++23

If the standard library provides the facility, use it instead of a C API or a
hand-written loop:

- `std::abs`, never `llabs`/`labs`/`fabs`.
- `std::ranges` algorithms instead of iterator pairs.
- `std::string_view`/`std::span` for non-owning views; `std::string`,
  `std::vector`, `std::array` instead of C arrays and raw pointers.
- `std::optional`/`std::variant` instead of sentinel values and unions.
- `std::clamp`, `std::gcd`, `std::numbers`, `std::format` instead of
  hand-rolled code and `printf`-style formatting.
- `nullptr`, `auto`, range-for, `constexpr`/`consteval`, structured bindings,
  concepts over SFINAE.
- RAII everywhere: `std::unique_ptr`/`std::shared_ptr` via
  `make_unique`/`make_shared`; no raw `new`/`delete` or owning raw pointers.
- Explicit casts (`static_cast`, ...); C-style casts are a red flag.
- Pass cheap types by value, views by `const&`/`string_view`/`span`; return by
  value.
- Mark functions `const`, `noexcept`, `[[nodiscard]]` where appropriate.
- No exceptions for control flow; no `using namespace` in headers.
- Avoid macros; prefer `inline`/`constexpr`/templates. Prefer `std::` over
  platform APIs unless talking to the OS/ABI.
- Keep functions short and single-purpose.

## Building

- C++: `g++ -std=c++23`; C: `gcc`. Dev builds:
  `-g -O1 -D_GLIBCXX_DEBUG -fsanitize=address,undefined` (use `-g -O0`
  when stepping through a debugger). Timed/optimized runs: `-O2 -std=c++23`.
- Do not add `-Werror` or extra warning flags unless the project already
  uses them.
- Optionally lint with `clang-tidy`
  (`-checks=bugprone-*,modernize-*,performance-*,cppcoreguidelines-*`).
