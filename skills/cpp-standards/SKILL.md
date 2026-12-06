---
name: cpp-standards
description: C++ coding standards and style rules. Use whenever writing, reviewing, or modifying C++ code (any .cc/.cpp/.h/.hpp file) in any project. Modern C++23 idioms are mandatory. Covers Google C++ Style, clang-format/clang-tidy, naming, and testing.
---

# C++ Code Standards

Default to C++23 and write modern C++ first. Follow the [Google C++ Style Guide](https://google.github.io/styleguide/cppguide.html) as the baseline for naming, formatting, and file layout.

## Modern C++ first

Write C++23, not "C with classes". If the standard library already provides the facility, use it instead of a C API or a hand-written loop.

- Use `std::abs` (overloaded for `int`, `long`, `long long`, and floating point) — never `llabs`, `labs`, or `fabs`.
- Use `std::ranges` algorithms (`std::ranges::sort`, `std::ranges::find`, ...) instead of iterator-pair algorithms.
- Use `std::string_view`/`std::span` for non-owning views; prefer `std::string`/`std::vector`/`std::array` over C arrays and raw pointers.
- Use `std::optional`/`std::variant` instead of sentinel values and unions.
- Use `std::clamp`, `std::gcd`, `std::numbers`, `std::format` instead of hand-rolled equivalents.
- Use `nullptr`, `constexpr`/`consteval`, structured bindings, and `auto` where appropriate.
- Raw `new`/`delete`, C-style casts, `printf`-style formatting, and C-style arrays/strings are red flags in new code.

## Tooling

- Format with `clang-format` using the Google style (`BasedOnStyle: Google`); keep a `.clang-format` in each C++ project.
- Lint with `clang-tidy` (`-checks=bugprone-*,modernize-*,performance-*,cppcoreguidelines-*` as a starting point).
- Build with CMake + Ninja; enable `-Wall -Wextra -Wpedantic -Werror` where practical.

## Language rules

- Prefer modern C++: `auto`, range-for, `std::string_view`, `std::span`, `constexpr`, `[[nodiscard]]`, concepts over SFINAE.
- RAII everywhere; no naked `new`/`delete`, use `std::unique_ptr`/`std::shared_ptr` (`make_unique`/`make_shared`).
- Avoid raw owning pointers and C-style casts; use `static_cast`/`reinterpret_cast` explicitly.
- Pass by value for cheap types, `const&` or `string_view`/`span` for views; return by value.
- Mark functions `const`, `noexcept`, `[[nodiscard]]` where appropriate.
- No exceptions for control flow; no `using namespace` in headers.
- Prefer `std::` facilities over platform APIs unless interacting with OS/ABI.
- Keep functions short and single-purpose; avoid macros, prefer `inline`/`constexpr`/templates.

## Naming (Google style)

- Types/classes: `PascalCase`
- Functions/variables: `snake_case`
- Members: `snake_case_`
- Constants: `kPascalCase`
- Macros: `UPPER_SNAKE`
- Headers: `.h`, sources: `.cc` (or match the project convention consistently).

## Testing

- Use GoogleTest or Catch2; tests live next to the code under test (`*_test.cc`) and run via CTest.
