# DeepWork Builder Skill

Build rigorous, reusable AI workflows through structured conversation. Creates DeepWork-compatible `job.yml` specifications.

## When to Use

- User wants to create a repeatable workflow/automation
- User describes a multi-step process they do manually
- User says "create a workflow for...", "automate...", "I always do X then Y then Z"
- User wants to define a research/analysis/report process

## How It Works

This skill replicates DeepWork's interactive job creation flow:
1. **Understand** — Gather purpose, domain, success criteria
2. **Define** — Map out each step with inputs/outputs
3. **Validate** — Confirm the flow makes sense
4. **Review** — Add quality gates
5. **Generate** — Create the job.yml

## Interactive Flow Instructions

### Phase 1: Understand the Job Purpose

Ask these questions (adapt to context, don't read robotically):

**Goal & Domain**
- What complex task are you trying to accomplish?
- What domain is this in? (research, marketing, development, reporting, etc.)
- How often will you run this workflow?

**Success Criteria**
- What's the final deliverable or outcome?
- Who is the audience for the output?
- What quality criteria matter most?

**High-Level Phases**
- Walk me through the major stages from start to finish
- Are there any dependencies between phases?

### Phase 2: Define Each Step

For each major phase mentioned, gather:

**Purpose**
- What exactly does this step accomplish?
- What's the input? What's the output?

**Inputs** (pick the right type)
- User parameters: `{name: str, description: str}`
- Files from prior steps: `{file: str, from_step: str}`

**Outputs**
- What files/artifacts does this step produce?
- Format? (markdown, YAML, JSON, etc.)
- Where should it be saved? (use meaningful paths, not `.deepwork/`)

**Dependencies**
- Which prior steps must complete first?

**Process** (high-level)
- Key activities in this step?
- What makes a good vs. bad output?

### Phase 3: Validate the Workflow

Before generating YAML:

1. **Summarize the complete workflow** back to the user
2. **Show the data flow** — how outputs feed into subsequent steps
3. **Check for gaps**:
   - Any inputs not clearly defined?
   - Any outputs not used?
   - Circular dependencies?
4. **Confirm details**:
   - Job name (lowercase, underscores)
   - Summary (one sentence, <200 chars)
   - Version (start with 1.0.0)

### Phase 4: Define Quality Reviews

Every step with a deliverable needs reviews. Ask:

- What would make this step's output "bad"?
- What criteria should we check?
- Does this need multiple review passes?

**Review format in YAML:**
```yaml
reviews:
  - run_each: step  # or specific output name
    quality_criteria:
      "Criterion Name": "Statement describing expected state (not a question)"
```

**Common review types:**
- Claims have citations (not hallucinated)
- Follows style/tone guidelines
- Well-organized and readable
- Questions raised are answered
- Matches audience expectations

### Phase 5: Generate the Job YAML

Create `.deepwork/jobs/[job_name]/job.yml` with:

```yaml
name: job_name
version: "1.0.0"
summary: "Concise description (<200 chars)"

common_job_info_provided_to_all_steps_at_runtime: |
  Rich context shared across all steps:
  - What this workflow produces
  - Who it's for
  - Domain-specific context
  - Quality expectations

workflows:
  - name: run
    summary: "Main workflow"
    steps:
      - step_one
      - step_two
      - step_three

steps:
  - id: step_one
    name: "Human-Readable Step Name"
    description: |
      What this step accomplishes.
    instructions_file: steps/step_one.md
    inputs:
      - name: param_name
        description: "What this parameter is for"
    outputs:
      output_file.md:
        type: file
        description: "What this output contains"
        required: true
    dependencies: []
    reviews:
      - run_each: output_file.md
        quality_criteria:
          "Criterion": "Expected state"
```

Then create `steps/[step_id].md` for each step with detailed instructions.

## Patterns to Recognize

### Parallel Sub-Workflow Pattern
When: "for each X, do Y" where Y is multi-step

Create a separate workflow for Y, main workflow launches it per item:
```yaml
workflows:
  - name: full_analysis
    steps: [identify_items, process_all, synthesize]
  - name: process_one
    steps: [gather, analyze, summarize]
```

### Iterative Loop Pattern
When: "keep refining until X", "go back if Y"

Use `go_to_step` tool to loop back:
```yaml
steps:
  - review_draft  # Can call go_to_step("write_draft") if needs work
```

## Output Paths Best Practices

**DO:**
```
competitive_research/competitors_list.md
reports/2026-03/analysis.md
research/[topic]/findings.md
```

**DON'T:**
```
.deepwork/outputs/report.md  # Hidden
output.md                     # Too generic
temp/draft.md                 # Transient-sounding
```

## Example Conversation

```
User: I want to automate competitive research

Ercole: Let's build that workflow. A few questions:

1. What's the final deliverable — a written report, slides, or something else?
2. Who reads it — your team, executives, clients?
3. How many competitors do you typically analyze?

User: Written report for the product team. Usually 3-5 competitors.

Ercole: Got it. What are the major phases when you do this manually?
For example: identify competitors → research each → compare → recommend?

User: Yeah, that's close. I'd say:
1. Pick which competitors matter
2. Deep dive on each one
3. Build a comparison matrix
4. Write positioning recommendations

Ercole: Perfect. Let's define each step...

[continues through all phases, then generates YAML]
```

## Files to Create

After the conversation:

1. `.deepwork/jobs/[job_name]/job.yml` — The workflow definition
2. `.deepwork/jobs/[job_name]/steps/[step_id].md` — Instructions per step

## Running the Generated Job

### With Claude Code
```
/deepwork [job_name]
```

### With OpenClaw
Use the **deepwork-runner** skill to execute the workflow:
```
run [job_name] on [topic]
```
The runner handles step sequencing, quality gates, state persistence, and output management. See `skills/deepwork-runner/SKILL.md` for full details.

## Templates

See `templates/` for:
- `job.yml.template` — Skeleton structure
- `step.md.template` — Step instruction template
- `job.yml.example` — Fully worked example

## Tips

1. **Don't skip discovery** — The YAML quality depends on thorough questioning
2. **Use concrete examples** — Help users visualize outputs
3. **Validate before generating** — Summarize back and confirm
4. **Reviews are critical** — Every deliverable needs quality gates
5. **Match DeepWork format** — Output is compatible with `deepwork` CLI
