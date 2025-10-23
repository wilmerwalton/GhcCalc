## GhcCalc Contribution Guidelines

This project follows a strict quality policy to keep the codebase clean and maintainable.

Core rules
- Follow "Readability Above All Else" principles
- Use clear, self-documenting function names
- Maintain Haskell type safety and purity with Liquid Haskell verification
- Never ignore compiler warnings - fix the root cause
- Clean imports with explicit qualified modules
- Strategic type annotations for clarity, not noise
- Add refinement types for mathematical correctness and security
- Build must run with zero `CoconutSyntaxWarning` messages.

Developer workflow
- Run `ninja fast` locally before opening a PR.
- Run `ninja verify_safety` to ensure Liquid Haskell verification passes.
- If `CoconutSyntaxWarning` appears, fix the underlying code (remove unused imports, update deprecated syntax, change f-strings with no expressions, etc.).
- Add refinement types for new mathematical or security-sensitive functions.
- Adds tests for any behavioral changes.

CI / Hooks
- The repository includes a pre-commit script which runs `ninja fast` and fails if any `CoconutSyntaxWarning` is present.

Static checks (lint/format/type/security)
- Linting, formatting and type checks run only against the original source in `src/` to avoid noise from generated files under `build/` and local caches like `.mypy_cache/`.
- Generated files in `build/` and caches should not be edited directly — update the Coconut sources in `src/` instead.

Adding a change
1. Run `ninja fast` and `pytest` (or the project's test runner).
2. Fix any warnings or failing tests.
3. Open a PR with a short summary of how warnings were addressed.

If you need help, open an issue describing the build output and tag @maintainers.
