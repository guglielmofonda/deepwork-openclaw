# DeepWork Runner

Execute multi-step AI workflows defined in `.deepwork/jobs/`. Orchestrates step-by-step execution with quality gates, state persistence, and output management.

## When to Use

- User says "run [job_name]", "execute [workflow]", "start [job_name] on [topic]"
- User says "continue the [workflow]" or "resume [job_name]" (interrupted session)
- User says "what workflows are available?" or "list jobs"
- A job.yml exists in `.deepwork/jobs/` and needs to be executed

## Quick Start

### List Available Workflows
```bash
bash skills/deepwork-runner/scripts/list-jobs.sh
```

### Run a Workflow
User provides: job name + any required inputs (topic, context, etc.)

### Resume an Interrupted Workflow
Check `.deepwork/sessions/` for sessions with `"status": "running"`. Offer to resume.

---

## Execution Protocol

Follow these phases exactly. The protocol IS the orchestration — there is no external server.

### Phase A: Initialize Session

1. **Identify the job.** Extract the job name from the user's request. If unclear, run `list-jobs.sh` and let them choose.

2. **Load the job definition.** Read `.deepwork/jobs/{job_name}/job.yml`. Verify it has required fields: `name`, `version`, `summary`, `common_job_info_provided_to_all_steps_at_runtime`, `steps`.

3. **Select the workflow.** If the job has multiple workflows, ask the user which one. Default to the first (usually `run`). Extract the ordered step list from `workflows[].steps`.

4. **Collect user inputs.** Cross-reference all steps' `inputs[]` entries that have a `param` or `name` field (these are user-provided parameters). If any required inputs weren't provided in the user's request, ask for them now.

5. **Determine output base path.** Construct from job context:
   - Research jobs: `research/{topic-slugified}/`
   - Analysis jobs: `analysis/{subject-slugified}/`
   - Reports: `reports/{YYYY-MM}/{topic-slugified}/`
   - General: `{job_name}/{subject-slugified}/`
   - Ask the user if unsure. Never use `.deepwork/` for outputs.

6. **Check for existing sessions.** Look in `.deepwork/sessions/` for active sessions of the same job. Offer to resume if found.

7. **Create session state.** Run:
   ```bash
   bash skills/deepwork-runner/scripts/init-session.sh {job_name}
   ```
   Then update the generated `state.json` with:
   - `user_inputs`: the collected parameters
   - `output_base_path`: the determined output path
   - `workflow`: the selected workflow name

8. **Confirm with user.** Display:
   ```
   Job: {job_name} v{version}
   Workflow: {workflow_name} ({N} steps)
   Steps: {step_1} → {step_2} → {step_3} → ...
   Inputs: {param}: {value}
   Output path: {output_base_path}/

   Proceed?
   ```
   If user confirms (or already said "run"), begin execution.

### Phase B: Execute Steps

Process each step (or parallel group) in workflow order:

#### B1. Check Dependencies
Verify all entries in the step's `dependencies[]` have status `completed` in `state.json`. This should always be true if following workflow order, but validates against malformed jobs.

#### B2. Gather Inputs
For each entry in the step's `inputs[]`:
- **User parameter** (has `param` or `name`): Pull value from `state.json → user_inputs`
- **File input** (has `file` + `from_step`): Read the output file from the completed step. Get the path from `state.json → steps[from_step].outputs[file]`

#### B3. Load Step Instructions
Read the markdown file at `.deepwork/jobs/{job_name}/{instructions_file}` (typically `steps/{step_id}.md`).

#### B4. Build Execution Context
Compose the full working context by combining these sections:

```
=== WORKFLOW CONTEXT ===
{common_job_info_provided_to_all_steps_at_runtime from job.yml}

=== CURRENT STEP: {step_name} ({step_id}) ===
Step {N} of {total} in workflow "{workflow_name}"

=== STEP INSTRUCTIONS ===
{contents of the step instruction markdown file}

=== INPUTS ===
{for each user param: "- {name}: {value}"}
{for each file input: "- {file} (from {from_step}):\n{file contents or summary if very long}"}

=== OUTPUT EXPECTATIONS ===
Write output to: {output_base_path}/{output_name}
{for each output in step.outputs:}
- {output_name}: {description} (type: {type}, required: {required})

=== QUALITY CRITERIA (self-check before finishing) ===
{for each review in step.reviews:}
{for each criterion in review.quality_criteria:}
- {criterion_name}: {criterion_description}
```

**Important:** If file inputs are very long (>500 lines), summarize the key points and reference the file path for full content rather than embedding everything. This prevents context window pressure.

#### B5. Execute the Step
Now do the actual work described in the step instructions. Follow the process outlined in the step markdown. Use all available tools (web search, file read/write, bash, etc.) as needed.

Write output files to the paths specified in the output expectations.

#### B6. Update State
After writing outputs, update `state.json`:
```json
{
  "steps": {
    "{step_id}": {
      "status": "completed",
      "started_at": "{ISO timestamp}",
      "completed_at": "{ISO timestamp}",
      "outputs": {
        "{output_name}": "{actual_file_path}"
      },
      "attempts": 1
    }
  },
  "current_step_index": {next_index}
}
```

### Phase C: Quality Review

After each step produces outputs, run the quality gate BEFORE advancing.

#### C1. Load Review Criteria
From the step's `reviews[]` in job.yml. Each review has:
- `run_each`: `"step"` (review all outputs) or a specific output name
- `quality_criteria`: map of criterion name → expected state description

#### C2. Evaluate
Read each output file. For every criterion, evaluate honestly:

```
QUALITY REVIEW: {step_name}
Output(s): {file_path(s)}

{for each criterion:}
- "{criterion_name}": {criterion_description}
  Verdict: PASS / FAIL
  Justification: {one sentence explaining why}

OVERALL: SHIP / REVISE
```

**Be a skeptical reviewer.** The criteria exist to catch real issues. Don't rubber-stamp.

#### C3. Act on Verdict

- **SHIP** (all criteria pass): Mark step `completed`. Record review in state. Proceed to next step.

- **REVISE** (some criteria fail, attempts < 2):
  1. Record which criteria failed and why
  2. Set step status to `revision`
  3. Re-execute Phase B (B4-B6) with additional context:
     ```
     === REVISION FEEDBACK ===
     Previous attempt failed quality review.
     Issues to address:
     - {criterion}: {failure justification}
     - {criterion}: {failure justification}

     Fix these specific issues while preserving what was good.
     ```
  4. Increment `attempts`
  5. Re-run quality review

- **FAIL** (attempts >= 2): Pause workflow. Tell the user:
  ```
  Step "{step_name}" failed quality review after {attempts} attempts.

  Failing criteria:
  - {criterion}: {issue}

  Options:
  1. Retry with your guidance
  2. Skip this step and continue
  3. Abort the workflow
  ```

#### C4. Record Review
Save to `.deepwork/sessions/{session_id}/reviews/{step_id}_review.md`:
```markdown
# Quality Review: {step_name}

**Date:** {timestamp}
**Attempt:** {N}
**Verdict:** {SHIP/REVISE/FAIL}

## Criteria Results
| Criterion | Verdict | Justification |
|-----------|---------|---------------|
| {name} | {PASS/FAIL} | {reason} |

## Notes
{any additional observations}
```

Also update `state.json → steps[step_id].review` with the structured verdict.

### Phase D: Completion

When all steps in the workflow are `completed`:

1. Set session status to `completed` and `completed_at` in state.json
2. Present the summary:

```
Workflow "{workflow_name}" complete.

Deliverables:
{for each step with outputs:}
- {step_name}: {output_path}

Quality: All {N} steps passed review.
Session: .deepwork/sessions/{session_id}/
```

---

## Parallel Steps

When the workflow step list contains an array (e.g., `[step_b, step_c]`), those steps run in parallel:

1. **Detect:** If current workflow entry is an array, it's a parallel group.
2. **Spawn sub-agents:** For each step in the group, spawn a sub-agent with the full execution context (Phase B4). Each sub-agent:
   - Executes the step work
   - Writes output files
   - Performs self-review
3. **Wait:** Do not advance until ALL steps in the parallel group are complete.
4. **Collect results:** Read each sub-agent's output files and review results. Update state for each step.
5. **Handle failures:** If any step in the group fails, report it but let others complete. Ask the user about the failed step.

For most workflows, sequential execution is the norm. Only use parallel when the job.yml explicitly defines it.

---

## Going Back (Revision)

When the user requests going back to a prior step:

1. Identify the target step
2. Set its status to `revision`
3. Set ALL downstream steps (anything that depends on it, directly or transitively) back to `pending`
4. Clear their outputs from state (but don't delete the files — they may be useful reference)
5. Re-execute from the target step following Phase B
6. Continue the workflow from there

---

## Resume Protocol

When starting a new session, always check for interrupted workflows:

1. Scan `.deepwork/sessions/*/state.json` for sessions where `status` is `running` or `paused`
2. If found, display: job name, workflow, last completed step, when it was interrupted
3. If user wants to resume:
   - Load the state
   - Find the first step with status `running` or `pending`
   - If a step was `running` (interrupted mid-execution), re-execute it from scratch
   - Continue the workflow from there

---

## Abort Protocol

If the user wants to abort:

1. Set session status to `aborted` in state.json
2. Note which steps completed and which didn't
3. Output files from completed steps are preserved (they're in the project, not temp)
4. Tell the user where partial outputs are

---

## State File Location

```
.deepwork/sessions/{job_name}_{unix_timestamp}/
├── state.json
└── reviews/
    └── {step_id}_review.md (one per reviewed step)
```

The state.json is the single source of truth. Always read it before acting. Always update it after changes.

---

## Integration

- **Create new workflows:** Use the `deepwork-builder` skill (interactive Q&A → job.yml)
- **Available jobs:** `.deepwork/jobs/*/job.yml`
- **Job schema:** `.deepwork/job.schema.json`
- **Quality methodology:** Based on `skills/qa-agent/SKILL.md` (SHIP/REVISE/FAIL verdicts)

---

## Example: Running deep_research

```
User: run deep_research on "creatine and hair loss"

Agent:
1. Loads .deepwork/jobs/deep_research/job.yml
2. Collects inputs: topic = "creatine and hair loss"
3. Sets output path: research/creatine-and-hair-loss/
4. Creates session in .deepwork/sessions/deep_research_1710580000/

Step 1/4: Collect All Claims and Concerns
→ Reads steps/collect_claims.md
→ Searches web for claims from multiple angles
→ Writes research/creatine-and-hair-loss/claims_inventory.md
→ Quality review: SHIP (all 3 criteria pass)

Step 2/4: Trace Claims to Original Sources
→ Reads claims_inventory.md as input
→ Traces each claim to primary sources
→ Writes research/creatine-and-hair-loss/source_map.md
→ Quality review: SHIP

Step 3/4: Evaluate Quality of Evidence
→ Reads source_map.md as input
→ Rates each claim by evidence hierarchy
→ Writes research/creatine-and-hair-loss/evidence_assessment.md
→ Quality review: SHIP

Step 4/4: Synthesize Final Verdict
→ Reads evidence_assessment.md as input
→ Categorizes claims as SUPPORTED/PLAUSIBLE/UNPROVEN/DEBUNKED
→ Writes research/creatine-and-hair-loss/research_report.md
→ Quality review: SHIP

Complete. 4 deliverables in research/creatine-and-hair-loss/
```
