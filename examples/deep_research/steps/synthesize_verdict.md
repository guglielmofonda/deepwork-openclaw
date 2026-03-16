# Synthesize Final Verdict

## Objective

Produce a clear, actionable research report that a non-expert can understand and act on.

## Task

### 1. Assign Verdict Categories

For each significant claim:

| Category | Criteria | Icon |
|----------|----------|------|
| **SUPPORTED** | Multiple high-quality studies confirm | ✅ |
| **PLAUSIBLE** | Some evidence supports, but not conclusive | ⚠️ |
| **UNPROVEN** | No good evidence either way | ❓ |
| **DEBUNKED** | Evidence contradicts the claim | ❌ |

### 2. Write Verdicts

For each claim:
- **Verdict icon and category**
- **One-sentence summary** (plain English, no jargon)
- **Key evidence** (or absence thereof)
- **Practical implication** (what should someone actually do?)

### 3. Overall Assessment

Answer the core question:
- What's the bottom line?
- Should someone be concerned?
- What actions (if any) are warranted?

Be honest about uncertainty. "We don't know" is a valid answer.

### 4. Context & Caveats

Include:
- Who should care more/less (e.g., pregnant women, people with allergies)
- Dose considerations (how much would you need to consume for effects)
- Comparison to baseline risks (is this a rounding error compared to other risks?)

## Output Format

### research_report

```markdown
# Research Report: [Topic]

## TL;DR

[2-3 sentence summary answering the main question]

## Verdict Summary

| Claim | Verdict | One-Line Summary |
|-------|---------|------------------|
| [claim 1] | ✅/⚠️/❓/❌ | [summary] |
| ... | ... | ... |

## Detailed Findings

### ✅ SUPPORTED: [claim if any]

**Summary**: [plain English explanation]

**Evidence**: [key study/studies]

**What this means**: [practical implication]

---

### ⚠️ PLAUSIBLE: [claim if any]

**Summary**: [what we know and don't know]

**Evidence**: [what exists and its limitations]

**What this means**: [reasonable precaution, if any]

---

### ❓ UNPROVEN: [claim if any]

**Summary**: [why we can't say either way]

**Evidence gap**: [what research would be needed]

---

### ❌ DEBUNKED: [claim if any]

**Summary**: [why this is false]

**Origin**: [how this myth started, if known]

**What actually happens**: [the truth]

---

## Overall Assessment

[Synthesis paragraph answering: Should you be worried? What should you do?]

## Context & Perspective

- **Who should pay more attention**: [specific populations if any]
- **Dose context**: [realistic exposure vs. studied amounts]
- **Risk comparison**: [how does this compare to everyday risks?]

## Methodology Note

This report was compiled by:
1. Collecting claims from [X sources]
2. Tracing [X claims] to original research
3. Evaluating evidence using standard scientific hierarchy
4. Synthesizing findings with explicit uncertainty acknowledgment

Research conducted: [date]
```

## Context

This is the deliverable. Write for someone who needs to make a decision. Be direct, be honest, and don't hedge with so many caveats that the answer becomes useless.
