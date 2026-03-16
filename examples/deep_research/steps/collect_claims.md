# Collect All Claims and Concerns

## Objective

Build a comprehensive inventory of everything being said about the research topic — good, bad, and uncertain.

## Task

### 1. Web Search - Multiple Angles

Search using varied queries to capture different perspectives:
- `[topic] health risks`
- `[topic] dangers`
- `[topic] benefits`
- `[topic] safe to eat/use`
- `[topic] controversy`
- `[topic] myths debunked`
- `[topic] what doctors say`
- `[topic] reddit concerns` (captures real user questions)

### 2. Source Types to Cover

- **Mainstream health sites**: WebMD, Healthline, Cleveland Clinic, Mayo Clinic
- **News outlets**: Any articles covering the topic
- **Social media/forums**: Reddit, Twitter/X threads, Facebook groups
- **Wellness/alternative health**: Often where unfounded claims originate
- **Scientific databases**: PubMed abstracts, Google Scholar (just noting what exists)

### 3. For Each Claim Found

Record:
- **Claim text**: The exact assertion (quote if possible)
- **Polarity**: Positive (it's good), Negative (it's harmful), Neutral (informational)
- **Source URL**: Where you found it
- **Source type**: Scientific, mainstream media, wellness blog, social post, etc.
- **Prevalence**: Is this a one-off or widely repeated?

### 4. Don't Filter Yet

At this stage, capture everything — even claims that seem ridiculous. We'll evaluate later. The goal is completeness, not judgment.

## Output Format

### claims_inventory

Create a markdown file with:

```markdown
# Claims Inventory: [Topic]

## Summary
- Total claims found: X
- Negative claims: X
- Positive claims: X
- Neutral/informational: X

## Negative/Concern Claims

### Claim 1: "[exact claim text]"
- **Source**: [URL]
- **Source type**: [scientific/news/blog/social]
- **Prevalence**: [one-off / moderately common / widely repeated]
- **Notes**: [any context]

### Claim 2: ...

## Positive/Benefit Claims

...

## Neutral/Informational

...
```

## Context

This is step 1 of 4. A thorough inventory here makes the rest of the research more rigorous. Don't spend time evaluating — just collect.
