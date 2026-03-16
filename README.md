# DeepWork for OpenClaw

Multi-step AI workflow orchestration for Claude Code. Define workflows through conversation, execute them with quality gates.

---

## What is this?

DeepWork for OpenClaw is a two-skill system that lets you:

1. **Define** complex multi-step workflows through an interactive Q&A conversation
2. **Execute** them with step-by-step orchestration, quality reviews, and resumable state

No MCP server, no Python dependencies, no external tools. Just two SKILL.md files that tell Claude Code how to orchestrate workflows using the tools it already has.

Inspired by [Unsupervisedcom/deepwork](https://github.com/Unsupervisedcom/deepwork).

---

## How It Works

```
                    DEFINE                                    EXECUTE
        ┌──────────────────────────┐            ┌──────────────────────────────┐
        │   deepwork-builder       │            │   deepwork-runner            │
        │                          │            │                              │
        │  1. Understand goal      │  produces  │  1. Load job.yml             │
        │  2. Define each step     │ ────────►  │  2. Collect user inputs      │
        │  3. Validate flow        │  job.yml   │  3. Execute step-by-step     │
        │  4. Add quality reviews  │  + steps/  │  4. Quality review each step │
        │  5. Generate spec        │            │  5. Output deliverables      │
        └──────────────────────────┘            └──────────────────────────────┘
```

**Builder** creates structured workflow definitions (`job.yml` + step instruction files) through conversation.

**Runner** reads those definitions and orchestrates execution: loading instructions, running each step, reviewing outputs against quality criteria, and managing state for resume.

---

## Installation

### 1. Copy the skills into your project

```bash
# Clone this repo
git clone https://github.com/guglielmofondq/deepwork-openclaw.git

# Copy skills into your project
cp -r deepwork-openclaw/skills/deepwork-builder /path/to/your/project/skills/
cp -r deepwork-openclaw/skills/deepwork-runner /path/to/your/project/skills/
```

### 2. Set up the DeepWork directory

```bash
cd /path/to/your/project

# Create the jobs and sessions directories
mkdir -p .deepwork/jobs .deepwork/sessions

# Copy the schema for validation
cp deepwork-openclaw/schema/job.schema.json .deepwork/

# Make scripts executable
chmod +x skills/deepwork-runner/scripts/*.sh
```

### 3. (Optional) Copy example workflows

```bash
# Copy example jobs to try immediately
cp -r deepwork-openclaw/examples/deep_research .deepwork/jobs/
cp -r deepwork-openclaw/examples/competitive_research .deepwork/jobs/
```

### Directory structure after installation

```
your-project/
├── .deepwork/
│   ├── job.schema.json          # Schema validation
│   ├── jobs/                    # Your workflow definitions go here
│   │   └── deep_research/       # Example job
│   │       ├── job.yml
│   │       └── steps/
│   │           └── *.md
│   └── sessions/                # Runtime state (auto-created)
│
└── skills/
    ├── deepwork-builder/        # Workflow creation skill
    │   ├── SKILL.md
    │   └── templates/
    └── deepwork-runner/         # Workflow execution skill
        ├── SKILL.md
        ├── scripts/
        └── templates/
```

---

## Quick Start

### List available workflows

```
> What workflows are available?
```

The agent runs `list-jobs.sh` and shows all jobs in `.deepwork/jobs/`.

### Create a new workflow

```
> I want to create a workflow for competitive analysis
```

The builder skill activates and walks you through 5 phases of interactive Q&A:
1. What's the goal? Who's the audience? What's the final deliverable?
2. What are the steps? What goes in, what comes out?
3. Does the flow make sense? Any gaps?
4. What quality criteria matter for each output?
5. Generate the `job.yml` and step instruction files

### Run a workflow

```
> Run deep_research on "creatine and hair loss"
```

The runner skill activates and executes each step:

```
Job: deep_research v1.0.0
Workflow: run (4 steps)
Steps: collect_claims -> trace_sources -> evaluate_evidence -> synthesize_verdict
Input: topic = "creatine and hair loss"
Output path: research/creatine-and-hair-loss/

Step 1/4: Collect All Claims and Concerns
  -> Searches web from multiple angles
  -> Writes research/creatine-and-hair-loss/claims_inventory.md
  -> Quality review: SHIP (3/3 criteria pass)

Step 2/4: Trace Claims to Original Sources
  -> Reads claims_inventory.md as input
  -> Traces each claim to primary sources
  -> Writes research/creatine-and-hair-loss/source_map.md
  -> Quality review: SHIP

Step 3/4: Evaluate Quality of Evidence
  -> Reads source_map.md as input
  -> Rates each claim by evidence hierarchy
  -> Writes research/creatine-and-hair-loss/evidence_assessment.md
  -> Quality review: SHIP

Step 4/4: Synthesize Final Verdict
  -> Reads evidence_assessment.md as input
  -> Categorizes as SUPPORTED / PLAUSIBLE / UNPROVEN / DEBUNKED
  -> Writes research/creatine-and-hair-loss/research_report.md
  -> Quality review: SHIP

Complete. 4 deliverables in research/creatine-and-hair-loss/
```

---

## Creating Workflows (Builder)

The builder skill (`skills/deepwork-builder/SKILL.md`) guides you through a structured conversation to define a workflow. It activates when you say things like:

- "Create a workflow for..."
- "I want to automate..."
- "Build me a process for..."

### The 5 Phases

**Phase 1: Understand** — Goal, domain, success criteria, high-level phases

**Phase 2: Define Each Step** — For each phase: purpose, inputs, outputs, dependencies, process

**Phase 3: Validate** — Summarize the workflow, check data flow, confirm details

**Phase 4: Quality Reviews** — Define review criteria for each deliverable

**Phase 5: Generate** — Create the `job.yml` and step instruction markdown files

### What it produces

```
.deepwork/jobs/your_workflow/
├── job.yml              # The workflow definition
└── steps/
    ├── step_one.md      # Detailed instructions for step 1
    ├── step_two.md      # Detailed instructions for step 2
    └── step_three.md    # Detailed instructions for step 3
```

### Templates

The builder includes templates to ensure consistency:
- `templates/job.yml.template` — Skeleton structure with all required fields
- `templates/step.md.template` — Step instruction format (Objective, Process, Inputs, Quality Criteria, Output Format, Example, Common Mistakes)

---

## Running Workflows (Runner)

The runner skill (`skills/deepwork-runner/SKILL.md`) orchestrates execution of workflow definitions. It activates when you say:

- "Run [job_name]"
- "Execute [workflow] on [topic]"
- "Continue the [workflow]" (resume)

### Execution Protocol

1. **Initialize** — Load job.yml, collect user inputs, create session state
2. **Execute each step** — Load instructions, gather inputs (user params + outputs from prior steps), do the work, write output files
3. **Quality review** — Evaluate outputs against criteria defined in job.yml
4. **Advance or revise** — Pass = next step. Fail = revise (up to 2 attempts), then ask user
5. **Complete** — Show all deliverables and quality summary

### State Management

All state persists in `.deepwork/sessions/{session_id}/state.json`. This means:

- **Resume**: If a workflow is interrupted, it can be resumed from the last completed step
- **Visibility**: You can inspect `state.json` at any time to see progress
- **History**: Quality review records are saved as markdown files

### Quality Reviews

After each step, outputs are reviewed against the criteria defined in the job:

| Verdict | Meaning | Action |
|---------|---------|--------|
| **SHIP** | All criteria pass | Advance to next step |
| **REVISE** | Some criteria fail | Re-execute with specific feedback (max 2 attempts) |
| **FAIL** | Exceeded max attempts | Pause and ask the user |

Quality criteria are defined as statements of expected state, not questions:
```yaml
quality_criteria:
  "Comprehensive Coverage": "Claims captured from multiple source types (social, news, scientific)"
  "Source Attribution": "Each claim has at least one source URL"
```

---

## Job Definition Format

A job is defined in `job.yml` with this structure:

```yaml
name: my_workflow                  # lowercase, underscores only
version: "1.0.0"                   # semantic versioning
summary: "What this workflow does"  # <200 characters

# Context shared with every step at runtime
common_job_info_provided_to_all_steps_at_runtime: |
  Background information all steps need:
  - What this workflow produces
  - Who the audience is
  - Domain-specific context

# Execution order
workflows:
  - name: run
    summary: "Main workflow"
    steps:
      - step_one
      - step_two
      - [step_three, step_four]    # Array = parallel execution
      - step_five

# Step definitions
steps:
  - id: step_one
    name: "Human-Readable Name"
    description: |
      What this step accomplishes.
    instructions_file: steps/step_one.md    # Detailed instructions
    inputs:
      - name: topic                          # User-provided parameter
        description: "The subject to research"
      # OR
      - file: output_from_prior.md           # File from a previous step
        from_step: prior_step_id
    outputs:
      my_output:
        type: file        # "file" (single) or "files" (multiple)
        description: "What this output contains"
        required: true
    dependencies:
      - prior_step_id    # Steps that must complete first
    reviews:
      - run_each: my_output    # "step" for all outputs, or specific output name
        quality_criteria:
          "Criterion Name": "Statement describing expected state"
```

Full schema: [`schema/job.schema.json`](schema/job.schema.json)

---

## Step Instructions Format

Each step has a markdown instruction file (referenced by `instructions_file` in job.yml):

```markdown
# Step Name

## Objective
What this step accomplishes and why it matters.

## Task

### Process
1. **First action** — details
2. **Second action** — details
3. **Third action** — details

### Inputs
- **topic**: How to use this input

### Quality Criteria
Before marking complete, ensure:
- [ ] Criterion 1
- [ ] Criterion 2

## Output Format
Expected structure of the output file.

**Location**: `output/path/file.md`

## Example
Concrete example of good output.

## Common Mistakes to Avoid
- Mistake 1
- Mistake 2
```

---

## Advanced Features

### Parallel Steps

Define steps that run concurrently using array syntax in the workflow:

```yaml
workflows:
  - name: run
    steps:
      - gather_data           # Sequential
      - [analyze_a, analyze_b] # Parallel — both run simultaneously
      - synthesize             # Sequential — waits for both to finish
```

The runner spawns sub-agents for parallel steps and waits for all to complete before advancing.

### Resume Interrupted Workflows

```
> Resume deep_research
```

The runner checks `.deepwork/sessions/` for active sessions and picks up where it left off. Any step that was `running` when interrupted is re-executed from scratch.

### Go Back to Revise a Step

```
> Go back to step collect_claims
```

The runner marks the target step for revision and resets all downstream steps to `pending`. Re-executes from the revised step with all dependencies refreshed.

### Abort a Workflow

```
> Abort the current workflow
```

Session status is set to `aborted`. Completed outputs are preserved in the project directory — nothing is deleted.

---

## Examples

### Deep Research

Evidence-based investigation workflow for health/science claims.

4 steps: Collect Claims -> Trace Sources -> Evaluate Evidence -> Synthesize Verdict

[View job definition](examples/deep_research/job.yml) | [View step instructions](examples/deep_research/steps/)

### Competitive Research

Market competitive analysis workflow.

4 steps: Identify Competitors -> Research Each -> Comparative Analysis -> Positioning

[View job definition](examples/competitive_research/job.yml) | [View step instructions](examples/competitive_research/steps/)

---

## Project Structure

```
deepwork-openclaw/
├── skills/
│   ├── deepwork-builder/          # DEFINE workflows via conversation
│   │   ├── SKILL.md               # Interactive Q&A protocol
│   │   └── templates/             # Job & step templates
│   └── deepwork-runner/           # EXECUTE workflows with quality gates
│       ├── SKILL.md               # Orchestration protocol
│       ├── scripts/               # Helper scripts (list, init, validate)
│       └── templates/             # State file template
├── schema/
│   └── job.schema.json            # Job definition validation schema
└── examples/
    ├── deep_research/             # Evidence-based research workflow
    └── competitive_research/      # Competitive analysis workflow
```

---

## How It Differs from Original DeepWork

| Feature | Original DeepWork | DeepWork for OpenClaw |
|---------|-------------------|----------------------|
| Architecture | MCP server + Python package | Pure SKILL.md instructions |
| Dependencies | Python 3.11+, uvx, fastmcp | None (just Claude Code) |
| Execution | MCP tools (start_workflow, finished_step) | Agent follows SKILL.md protocol |
| State | MCP server manages in-memory + disk | JSON files on disk only |
| Quality Gates | External subprocess review | Self-review by executing agent |
| Installation | `uvx deepwork serve` + hooks | Copy two folders |

The core workflow model is identical: jobs with steps, inputs/outputs flowing between steps, quality reviews at each gate, resumable state. The difference is implementation — OpenClaw replaces the MCP server with agent instructions.

---

## Credits

- Inspired by [Unsupervisedcom/deepwork](https://github.com/Unsupervisedcom/deepwork)
- Built for use with [Claude Code](https://claude.ai/claude-code) and the OpenClaw agent framework

## License

MIT
