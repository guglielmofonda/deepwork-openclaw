# Identify Key Competitors

## Objective

Identify 5-7 key competitors in the specified market segment. This foundational step determines which companies the rest of the analysis will focus on.

## Task

### Process

1. **Understand the market segment**
   - Review the provided `market_segment` and `product_category` inputs
   - Clarify any ambiguity before proceeding

2. **Search for competitors**
   - Search for "[market_segment] companies"
   - Search for "[product_category] alternatives"
   - Search for "best [product_category] tools/software"
   - Check industry analyst reports (Gartner, Forrester, G2)
   - Look at comparison sites and review platforms

3. **Categorize candidates**
   - **Direct competitors**: Same product category, same target market
   - **Adjacent competitors**: Different approach to solving the same problem
   - **Emerging competitors**: Newer entrants gaining traction

4. **Select final list**
   - Aim for 5-7 competitors total
   - Include mix of direct (3-4) and adjacent (2-3) competitors
   - Prioritize by market relevance, not company size

5. **Write descriptions**
   - 2-3 sentences per competitor
   - Cover: what they do, who they serve, key differentiator

### Quality Criteria

Before marking complete, ensure:

- [ ] List contains exactly 5-7 competitors
- [ ] Mix of direct and adjacent competitors
- [ ] Each competitor has a clear 2-3 sentence description
- [ ] All listed companies are real and active in the market
- [ ] No obviously irrelevant companies included

## Output Format

### competitors_list.md

```markdown
# Competitors: [Market Segment]

## Overview
Market segment: [market_segment]
Product category: [product_category]
Analysis date: [YYYY-MM-DD]

## Direct Competitors

### 1. [Company Name]
[2-3 sentence description covering what they do, who they serve, and their key differentiator]
- Website: [URL]
- Category: Direct competitor

### 2. [Company Name]
...

## Adjacent Competitors

### 5. [Company Name]
[2-3 sentence description]
- Website: [URL]
- Category: Adjacent competitor

...

## Selection Rationale
[Brief explanation of why these competitors were chosen and any notable exclusions]
```

**Location**: `competitors_list.md` (project root)

## Example

**Input**: 
- market_segment: "Enterprise CRM"
- product_category: "AI-powered sales tools"

**Output snippet**:
```markdown
### 1. Salesforce
The dominant enterprise CRM platform with extensive AI features through Einstein. 
Serves large enterprises with complex sales processes and deep pockets.
Key differentiator: Ecosystem breadth and enterprise trust.
- Website: https://salesforce.com
- Category: Direct competitor

### 5. Gong
Conversation intelligence platform that uses AI to analyze sales calls.
Different approach: focuses on call analysis rather than traditional CRM.
Key differentiator: Revenue intelligence from actual conversations.
- Website: https://gong.io
- Category: Adjacent competitor
```

## Common Mistakes to Avoid

- Listing too many competitors (dilutes focus)
- Including only big names (miss emerging threats)
- Vague descriptions ("They do CRM stuff")
- Confusing partners/integrators with competitors
- Including companies that have pivoted away from the space

## Context

This is the first step of the competitive research workflow. The competitors identified here will be the focus of all subsequent research, analysis, and recommendations. Getting this list right is critical — the rest of the workflow depends on it.
