# Working on makopako_socioeconomic

Working rules adapted from `MaraSegoviaT/chondrichthyan_retentionCV` (David Ruiz-García's script conventions).

**Never push directly to the default branch or force-push to it.** Make commits on a working branch, publish only that branch, and integrate changes into the default branch through a pull request (PR). Collaborators with merge permission may merge through the PR once it has been reviewed.

## 1. Follow the repository and the agreed task

- Read the relevant repository documentation, inspect the files involved, and check the working tree before editing. Preserve existing local changes.
- Keep the change within the agreed scope. Follow the repository's conventions and reuse existing analysis logic where it fits. Raise unrelated issues separately.
- Requests to explain, investigate, or review are read-only. A direct request to implement a change authorises local work and ordinary verification within that scope.
- Discuss material changes to dependencies, analysis definitions, interfaces, or output formats before implementing them, unless the task already calls for them.
- If delivery is unclear, establish whether the request is for an explanation, local edits, or a PR. Before implementation, make the proposed scope and verification clear. If a file changes during the task, reread it and check for overlapping edits.
- If a task introduces a new material decision or conflicts with repository rules, raise it before acting. Continue steps that are already authorised.

## 2. Work from a GitHub issue

- Repository: https://github.com/MaraSegoviaT/makopako_socioeconomic
- Issues: https://github.com/MaraSegoviaT/makopako_socioeconomic/issues
- Pull requests: https://github.com/MaraSegoviaT/makopako_socioeconomic/pulls
- Keep task-specific decisions in the corresponding issue or pull request.
- Use an existing issue or propose a new one with a clear objective, expected result, and a way to verify it.
- AI agents must not publish GitHub issues directly. Prepare the proposed title and full issue text in writing for the team to review; a team member must publish the issue manually.
- Start one working branch per issue from the current default branch. Use a descriptive name that includes the issue number, such as `mara/issue-1-analysis-scripts`. Check which branch is active before editing or committing.
- Record substantive analysis decisions and unresolved questions in the issue or its PR so the team can follow the work.

## 3. Commit locally and publish through a pull request

- Review the diff and stage only the files relevant to the issue. Make descriptive local commits, such as `Add transport imputation (#1)`.
- Before publishing, check the active branch and the remote destination. Name the working branch explicitly in the push command, for example `git push -u origin mara/issue-1-analysis-scripts`.
- Open a PR with the default branch as the base and the working branch as the source. Summarise what changed, why, how it was checked, and what remains unverified. Use `Closes #1` if the PR resolves the whole issue, or `Related to #1` if it only covers part of it.
- Use a draft PR when the work is still in progress. Address review feedback on the same working branch so the existing PR updates.
- When working as a coding agent, show the diff or a summary with verification results before publication. Obtain explicit authorisation before pushing, creating or updating a PR, marking it ready, or merging it, unless that specific action has already been authorised.

## 4. Write analysis code that can be followed from top to bottom

- **Default to manual, block-by-block analysis scripts.** Follow the direct style of David Ruiz-García's analysis scripts (reference: `davidruizgarci/chondrichthyan_bycatchRisk`, `scr/6_Fitting_BART/6_3_fitBART_CPUE.R`). Write each model explicitly, followed by its summary, checks, figures and saves in separate numbered blocks that readers can run and inspect individually. Avoid formula lists, loops wrapping the entire analysis, helper functions and layers of configuration unless the task needs them. A few repeated, clear lines are preferable to an abstract workflow. Where a script uses the shared setup, source `scr/0_setup.R` near the top.
- **Organise scripts around their tasks and outputs.** Keep preparation, calculation, the figure or table, and export together under a descriptive heading.
- **Keep the opening section for inputs and outputs.** At the top of a script, state where the inputs come from and where the results are written. Define parameters in the section that uses them.
- **Use numbered sections and subsections organised by purpose**, such as `# 1. Main task` and `# 1.1. First step`. Leave a blank line between blocks that do different things.
- **Prefer clear names and visible steps.** Keep a function call on one line when it is easy to scan; wrap long calls at meaningful argument boundaries.
- **Write comments in English.** Put a brief comment immediately above each line or group of lines with a distinct purpose.
- **Keep checks close to the data or rule they protect.** Check required columns when loading the input. Explain rules about denominators and missingness next to the calculation.
- **Separate purpose, result, and interpretation.** Before the block, explain what it evaluates and why. Immediately after the output, add a `# Result:` comment with the verified finding and an `# Interpretation:` comment explaining what it supports and any limitation. Use `# Result (reference run):` when the finding may vary on rerun. If the block has yet to run, use `# Result: Pending verification.` and say what to inspect.
- **Formatting:** two-space indentation, no trailing whitespace.

## 5. Keep files small enough to understand

- Maximum 1,000 physical lines per handwritten source file; prefer a few hundred lines per coherent file. Split by responsibility, not into arbitrary fragments.

## 6. Preserve analytical behaviour

- Refactoring or style work does not authorise changing behaviour. Report any difference with the analysis described in the manuscript before implementing it, and record the decision in the issue or PR.

## 7. Protect inputs and verify changes

- The survey database is confidential and is never committed. Preserve original inputs; write verification outputs to `temp/`.
- Verify analytical changes by running the affected blocks and comparing outputs with the values reported in the manuscript. Report what ran, what the outputs showed, and any remaining limitations.
