# Working on makopako_socioeconomic

Working rules for this repository, following David Ruiz-García's script conventions
(adapted from `MaraSegoviaT/chondrichthyan_retentionCV`). Single-author project: changes
are committed directly to `main` with descriptive commit messages.

## 1. Keep changes focused

- Read the script and its inputs before editing, and keep each change within its purpose.
- Use descriptive commit messages, such as `Add transport imputation`.
- Record analysis decisions in the script comments and, when they affect the workflow, in the `README.md`.

## 2. Write analysis code that can be followed from top to bottom

- **Default to manual, block-by-block analysis scripts.** Follow the direct style of David Ruiz-García's analysis scripts (reference: `davidruizgarci/chondrichthyan_bycatchRisk`, `scr/6_Fitting_BART/6_3_fitBART_CPUE.R`). Write each model explicitly, followed by its summary, checks, figures and saves in separate numbered blocks that readers can run and inspect individually. Avoid formula lists, loops wrapping the entire analysis, helper functions and layers of configuration unless the task needs them. A few repeated, clear lines are preferable to an abstract workflow. Where a script uses the shared setup, source `scr/0_setup.R` near the top.
- **Organise scripts around their tasks and outputs.** Keep preparation, calculation, the figure or table, and export together under a descriptive heading.
- **Keep the opening section for inputs and outputs.** At the top of a script, state where the inputs come from and where the results are written. Define parameters in the section that uses them.
- **Use numbered sections and subsections organised by purpose**, such as `# 1. Main task` and `# 1.1. First step`. Leave a blank line between blocks that do different things.
- **Prefer clear names and visible steps.** Keep a function call on one line when it is easy to scan; wrap long calls at meaningful argument boundaries.
- **Write comments in English.** Put a brief comment immediately above each line or group of lines with a distinct purpose.
- **Keep checks close to the data or rule they protect.** Check required columns when loading the input. Explain rules about denominators and missingness next to the calculation.
- **Separate purpose, result, and interpretation.** Before the block, explain what it evaluates and why. Immediately after the output, add a `# Result:` comment with the verified finding and an `# Interpretation:` comment explaining what it supports and any limitation. Use `# Result (reference run):` when the finding may vary on rerun. If the block has yet to run, use `# Result: Pending verification.` and say what to inspect.
- **Formatting:** two-space indentation, no trailing whitespace.

## 3. Keep files small enough to understand

- Maximum 1,000 physical lines per handwritten source file; prefer a few hundred lines per coherent file. Split by responsibility, not into arbitrary fragments.

## 4. Preserve analytical behaviour

- Refactoring or style work does not authorise changing behaviour. Report any difference with the analysis described in the manuscript before implementing it.

## 5. Protect inputs and verify changes

- The survey database is confidential and is never committed. Preserve original inputs; write verification outputs to `temp/`.
- Verify analytical changes by running the affected blocks and comparing outputs with the values reported in the manuscript. Report what ran, what the outputs showed, and any remaining limitations.
