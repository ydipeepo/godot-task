# AGENTS.md

Rules for contributors and AI agents working on this repository.

## Access

- Only access files inside this repository and the local Godot 4.8 installation.
- Do not access other drives, user directories, or unrelated projects.
- Do not commit or push changes. Leave the working tree for the human to review.

## Documentation

- Keep `README.md` as the Japanese base landing page: overview, requirements,
  installation, quick start, and links to the Japanese docs.
- Keep `README.<locale>.md` as the other language versions
  (`en`, `zh_Hans`, `zh_Hant`, `de`, `ko`, `pl`, `ms`, `ta`, `hu`,
  `nl`, `cs`, `fi`).
- In each README, point the documentation table to that language's docs
  directory (`docs/ja/` for `README.md`, `docs/` for `README.en.md`, and
  `docs/<locale>/` for the rest). Keep the language switchers in sync.
- Put detailed material in `docs/`:
  - `index.md`: documentation map and short tour
  - `concepts.md`: state model, cancellation, INIT normalization, monitoring
  - `reference-task.md` / `reference-cancel.md`: per-method signatures,
    behavior and use cases
  - `reference-custom.md`: extension classes
  - `recipes.md`: concrete patterns
  - Testing documentation: `tests/README.md` (Japanese only; not linked from docs)
- Localized documentation mirrors the English pages under `docs/<locale>/`
  (`ja`, `zh_Hans`, `zh_Hant`, `de`, `ko`, `pl`, `ms`, `ta`, `hu`,
  `nl`, `cs`, `fi`).
- When adding or changing a documentation page, update every localized copy and
  the language switchers in `README.md` / `README.<locale>.md`.
- Keep internal anchors valid in localized pages. If a heading is translated,
  add an explicit `<a id="english-anchor"></a>` before it when other pages link
  to that anchor.
- Use Mermaid diagrams for state machines, decision flows and sequences when
  prose alone is hard to follow. Keep the same diagram in every localized copy;
  identifiers and API names may stay in English.
- Update `README.md` (or the matching `README.<locale>.md`), the relevant
  `docs/` page, and the public API comments together when behavior or usage
  changes.
- Every public class method in a reference page should include a **Use cases**
  section, not only a signature.
- Write doc comments in GDScript style: `##` before classes, constants,
  signals, methods, and properties. Use `[param name]`, `[method name]`,
  `[constant NAME]`, `[code]...[/code]`, and `[codeblock]...[/codeblock]`.
- Use Godot's callout BBCode for notices: `[note]...[/note]`,
  `[warning]...[/warning]`, and `[tip]...[/tip]`. Do not write
  `[b]Note:[/b]`, `[b]Warning:[/b]`, or `[b]Tip:[/b]`.
- Wrap the entire notice in the callout tag, including continuation lines.
  Use `[warning]` for risky behavior and `[tip]` for recommendations.
- Assume the reader may be an AI agent: state types, return values, state
  transitions, cancellation behavior, and empty-input behavior explicitly.
- Do not add documentation comments to internal classes, files, or members whose
  names start with an underscore (for example `_Autoload.gd`, `_Completed.gd`,
  `_From*`). They are implementation details. Existing inline comments may stay.
- Keep examples executable in spirit: use real method names and valid argument
  counts.
- Keep relative links between `README.md`, `README.<locale>.md`, and `docs/` valid.

## Naming

- Public classes: PascalCase (`Task`, `Cancel`, `CustomTask`).
- Files: PascalCase matching their public class (`Task.gd`, `Cancel.gd`).
- Public methods, parameters, and local variables: snake_case.
- Private/internal members and files: leading underscore.
- Test classes: `<Target>_<Method>` (for example `Task_FromSignal`,
  `Cancel_Timeout`). Test methods: descriptive Japanese names, matching the
  existing test files.
- Follow the naming already used by neighboring code instead of introducing a
  new convention.
- Use tabs for indentation in GDScript, matching the existing files.

## Tests

- Every public API addition or behavior change needs a test under `tests/`.
- Keep the existing test style: one test class per target, `extends Test`,
  helper methods `wait_defer()`, `is_true()`, `are_equal()`, and so on.
- Register new test classes in both `Test_Task.gd` (`test_set`) and
  `Test_Task.tscn` (a `CheckBox` with `unique_name_in_owner = true`).
- Run the suite before finishing:

  ```powershell
  godot --headless --path . --quit-after 3000
  ```

- The suite must print one line per test class and no failing case. HTTP tests
  stay disabled unless the task explicitly requires network access.
- When a visual check is needed, capture only the relevant window. Do not capture
  the whole desktop or unrelated windows.

## Scope discipline

- Do not rewrite or delete unrelated files, especially files with existing
  uncommitted changes.
- Do not change public API signatures or behavior only for documentation cleanup.
  Report suspected bugs instead of silently fixing them.
- Keep changes focused on the requested documentation, tests, and rules.
- Do not regenerate or edit `.import`, `.translation`, or other generated and
  binary assets unless the task requires it.

## Localization

- Translation messages live in `addons/godot-task/plugin.csv`.
- Keep every locale column and every `{0}` / `{1}` placeholder intact.
- After editing `plugin.csv`, run Godot once to regenerate the
  `plugin.<locale>.translation` files and `plugin.csv.import`. Do not edit the
  generated `.translation` files by hand.
- The plugin loads every generated translation from `_Autoload._get_translation_domain()`.
  Add new locales there as well.

## Godot

- Target Godot 4.8. Use the locally installed Godot 4.8 executable.
- Prefer headless runs. Do not open editor windows unless required.
