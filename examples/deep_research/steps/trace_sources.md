# Trace Claims to Original Sources

## Objective

For each significant claim, trace it back to its origin and identify how (or if) it got distorted along the way.

## Task

### 1. Prioritize Claims

Focus on:
- Widely repeated claims (high prevalence)
- Claims about serious harm or significant benefit
- Claims that cite "studies" or "research" or "experts"

Low priority:
- Obvious anecdotes ("my cousin said...")
- Claims already widely debunked in mainstream sources

### 2. Trace Each Claim

**If it cites a study:**
- Search PubMed, Google Scholar for the actual paper
- Note: title, authors, journal, year, DOI if available
- Read the abstract at minimum
- Compare: Does the claim accurately represent the study's findings?

**If it cites "experts" or "doctors":**
- Identify specific names if given
- Check their credentials (MD? PhD? Wellness influencer?)
- Verify they actually said this (find primary quote)

**If it's a viral claim with no citation:**
- Search for earliest instance you can find (patient zero)
- Note the trajectory: where did it spread, how did it mutate?
- Flag if it appears to be pure fabrication

### 3. Document Distortion

Many health claims are "telephone game" distortions:
- Study on rats → "Causes cancer in humans"
- In vitro at 100x normal dose → "This food is poison"
- One small study → "Science proves..."

Note any misrepresentation:
- **Accurate**: Claim matches source
- **Exaggerated**: Claim amplifies findings
- **Misattributed**: Claim doesn't match what study actually found
- **Fabricated**: No source exists or source says opposite

## Output Format

### source_map

```markdown
# Source Tracing: [Topic]

## Claims with Traceable Sources

### Claim: "[claim text]"
- **Original source**: [Paper title / Expert name / Article]
- **Citation**: [DOI, URL, or "not found"]
- **What source actually says**: [summary]
- **Distortion level**: [Accurate / Exaggerated / Misattributed / Fabricated]
- **Distortion notes**: [how it changed]

...

## Claims Without Traceable Sources

### Claim: "[claim text]"
- **Search attempts**: [what you tried]
- **Earliest instance found**: [URL and date if any]
- **Assessment**: [likely origin speculation]

...

## Key Findings

- X claims traced to legitimate research
- X claims are distortions of real research  
- X claims appear to have no scientific basis
```

## Context

This step is detective work. The goal is to find what (if anything) these claims are actually based on. This evidence will be evaluated for quality in the next step.
