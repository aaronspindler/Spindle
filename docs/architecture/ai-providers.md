# Handwriting recognition and model evaluation

**Proposed for [#3](https://github.com/aaronspindler/Spindle/issues/3) and
[#4](https://github.com/aaronspindler/Spindle/issues/4).** No model has been
chosen or installed. Manual transcription is the baseline. The first adapter needs
only to transcribe a scan. Introduce other capabilities when their callers exist.

## Keep the tasks separate

| Capability | Allowed input and result |
| --- | --- |
| Image preprocessing | Deterministic transforms on a copy of the photo. Return pixels and transform metadata. |
| Traditional OCR | Read a prepared image into text, optionally with positions and engine scores. Useful as a comparison for printed labels. |
| Vision-language transcription | Read handwriting in order, preserving spelling, paragraphs, lists, checkboxes and uncertainty. Return a draft without commentary or inferred completions. |
| Text generation | Interpret approved passages into separate summaries, entity mentions or suggested tags with source references. Never edit the transcript. |
| Embedding | Encode a passage or query into a fixed-size vector in a declared model space. |
| Reranking | Reorder a bounded set of authorized candidates for a query. Return only supplied IDs and scores. |

The application owns access, [job state and retries](processing-pipeline.md), review
and persistence. An adapter translates one typed request into a provider call and
returns a validated result or classified failure. Test each adapter against the same
contract using synthetic inputs. A deterministic fake should reproduce a good draft,
uncertain handwriting, a delayed response, an outage and malformed output offline.

## Configuration and provenance

Prefer local execution. Evaluate a local runtime such as Ollama or an
OpenAI-compatible endpoint only for supported capabilities. An API format says
nothing about where the data goes. Require explicit owner opt-in for each hosted
capability, disclose the destination, payload and retention policy, and check consent
again before sending. Include queries and reranking passages in that policy. Send only
necessary pixels or text, strip metadata from outbound copies, and never fall back
from local to hosted processing automatically. Run the private pilot locally by default.

Pin a profile per run. Set endpoint, connection timeout, overall deadline and output
limits in trusted configuration. For each attempt, record the scan or revision ID,
actual input digest, transform version, capability, adapter version, provider,
model revision or weights digest, generation settings, prompt template version and
output schema version. Record the actual version returned when available. Flag
unverified model aliases. Keep credentials outside the profile and exclude payloads
from logs. Record latency, outcome and provider-reported input and output
tokens per call. Optional cost estimates need a dated
rate and currency. Leave unavailable usage or cost unknown.

Version prompts independently of models. A new prompt, model or preprocessing step
creates a new attempt only on an explicit rerun. Retain earlier drafts and reviewed
text. A changed embedding profile requires [reindexing](search-and-retrieval.md),
without retranscribing the page.

## Treat every output as untrusted

Ask for a versioned structure, for example this synthetic draft.

```json
{
  "version": 1,
  "lines": [
    {"text": "Buy ink", "uncertain": false},
    {"text": "[ ] Violet 17", "uncertain": true}
  ]
}
```

Preserve blank lines. Bound response size, line count and text length before storing.
Reject unknown fields, wrong types, unsupported versions, truncation and malformed
responses. Validate mention spans against source text, finite vector values and expected
dimensions, and reranker IDs against the request. Assign identity server-side. Treat
embedded instructions as page content. Give the model no tools or file access. Escape
output for its destination and prevent automatic remote image loads. A valid structure
can still contain invented words. Review against the photo before approving.
See [OWASP guidance on model output](https://cheatsheetseries.owasp.org/cheatsheets/LLM_Prompt_Injection_Prevention_Cheat_Sheet.html#output-monitoring-and-validation).

## Repeatable 20-page pilot

1. **Freeze the set before tuning.** Keep a private manifest of 20 page IDs,
   image digests and conditions outside Git and CI. Cover clear and cursive hands,
   light and dark inks, bleed-through, uneven lighting, margins, names, numbers,
   lists and crossings-out. Tune on separate samples.
2. **Prepare the reference.** Transcribe independently, double-check against the
   originals and mark line boundaries, reading order and uncertain or struck text
   consistently. Preselect ten names or identifiers with expected page IDs for
   exact lookup and a phrase per page for the later [release drill](../roadmap.md).
   Keep the answers hidden during timed runs.
3. **Time the baseline.** From image display to confirmed save, record manual entry
   and review time for each page. Use the same reviewer, device, editing controls
   and completion standard across candidates. Rotate candidate and page order
   between sessions to reduce recall effects.
4. **Compare like for like.** Give each candidate vision model the same image bytes,
   task instructions and output rules. Record the profile above, hardware, runtime,
   prompt, seed if supported and warm-up policy. Save drafts privately. Measure
   queue and inference latency, active correction time and elapsed time from request
   through reviewed save. Include waits, retries and manual fallback in total time.
5. **Score all 20.** Compare raw and reviewed text against the checked reference.
   Normalize Unicode to NFC and line endings to LF, retaining case, punctuation and
   spaces. Character error rate is total character insertions, deletions and
   substitutions in a minimum edit alignment divided by total reference characters.
   Count missed lines before and after review, exact lookups returning the expected
   pages out of ten, and failed runs. Count missing drafts as empty. Report medians
   for time and inspect outliers.
6. **Choose conservatively.** A candidate qualifies only if median elapsed time
   through correction beats median manual time and review accounts for every line
   across all 20 pages. Compare remaining errors and exact matches among qualifiers.
   Otherwise keep manual entry as default and describe failure patterns. Repeat the
   comparison before changing defaults. Share only aggregate results and the decision,
   with no names, page IDs, hashes, images, transcripts or raw responses.
