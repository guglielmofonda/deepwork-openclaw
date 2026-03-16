# Evaluate Quality of Evidence

## Objective

Assess the scientific rigor of each claim's supporting evidence using established evidence hierarchy.

## Task

### 1. Evidence Hierarchy

Rate each claim's best supporting evidence:

| Level | Type | Description | Weight |
|-------|------|-------------|--------|
| 1 | Meta-analysis / Systematic review | Aggregates multiple studies | Highest |
| 2 | Randomized Controlled Trial (RCT) | Gold standard for causation | High |
| 3 | Cohort study | Follows groups over time | Moderate |
| 4 | Case-control study | Compares cases to controls | Moderate-Low |
| 5 | Case series / Case report | Individual observations | Low |
| 6 | Expert opinion | Authority-based, no data | Very Low |
| 7 | Anecdotal / None | Personal stories, no evidence | None |

### 2. For Each Study, Evaluate

**Sample & Power:**
- How many subjects?
- Human or animal/in vitro?
- Statistical significance (p-values, confidence intervals)?

**Design Quality:**
- Randomized? Blinded? Controlled?
- Appropriate control group?
- Duration adequate for outcome?

**Relevance to Claim:**
- Does the study actually test what the claim says?
- Dose/exposure levels realistic for normal use?
- Population studied similar to general public?

**Bias & Conflicts:**
- Who funded the study?
- Authors' affiliations
- Journal quality (peer-reviewed? predatory?)

**Replication:**
- Has this been independently confirmed?
- Any contradicting studies?

### 3. Common Red Flags

⚠️ **In vitro only**: Test tube results don't equal human effects
⚠️ **Animal studies**: May not translate to humans
⚠️ **Unrealistic doses**: 100x normal consumption isn't relevant
⚠️ **Cherry-picked data**: One study contradicted by many others
⚠️ **Predatory journals**: Pay-to-publish, no real peer review
⚠️ **Industry funding**: Conflict of interest in food/supplement studies
⚠️ **Old single study**: Science has moved on

## Output Format

### evidence_assessment

```markdown
# Evidence Assessment: [Topic]

## Evidence Summary Table

| Claim | Evidence Level | Quality | Key Limitation |
|-------|----------------|---------|----------------|
| [claim 1] | Level X | High/Med/Low | [main issue] |
| ... | ... | ... | ... |

## Detailed Assessments

### Claim: "[claim text]"

**Best evidence**: [study/source]
**Evidence level**: Level X - [type]
**Quality assessment**: High / Medium / Low

**Study details** (if applicable):
- Sample: X humans/animals/cells
- Design: [RCT / observational / etc.]
- Duration: [timeframe]
- Key finding: [what it actually showed]

**Strengths:**
- [list]

**Limitations:**
- [list]

**Conflicts of interest**: [none found / industry funded / etc.]

**Replication status**: [confirmed / not replicated / contradicted]

**Bottom line**: [one sentence assessment]

---

### Claim: "[claim 2]"
...

## Overall Evidence Landscape

- Strong evidence exists for: [X claims]
- Weak/limited evidence for: [X claims]
- No credible evidence for: [X claims]
```

## Context

Be rigorous but fair. The goal isn't to debunk everything — it's to accurately represent what we know and don't know. Uncertainty is honest.
