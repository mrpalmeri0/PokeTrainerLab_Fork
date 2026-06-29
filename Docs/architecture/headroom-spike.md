# Headroom Spike

This is a documentation-only spike for evaluating [Headroom](https://github.com/headroomlabs-ai/headroom) in PokeTrainerLab. It does not install Headroom, add scripts, change Makefile targets, configure MCP, or introduce a proxy.

## What Headroom Does

Headroom is a context compression layer for AI agents and LLM applications. It sits between tool outputs and the model, then compresses long content such as logs, command output, search results, file reads, JSON, diffs, RAG chunks, and longer conversation history before those tokens reach the LLM.

The upstream README describes several integration modes:

- library usage from Python or TypeScript
- proxy mode with `headroom proxy`
- agent wrapping such as `headroom wrap claude` or `headroom wrap codex`
- MCP tools for compression, retrieval, and stats
- local reversible compression using a cache/retrieval flow

The important point for this repo: Headroom is not an indexer and it is not a source-of-truth system. It is a filter/compressor for context that would otherwise be too large or noisy.

## Difference From CodeGraph

CodeGraph and Headroom solve different problems.

CodeGraph builds a semantic graph of the repository. It helps answer questions such as:

- Where is this type defined?
- Who calls this use case?
- What is the path from ViewModel to persistence?
- What files are in the blast radius of changing this symbol?

Headroom compresses context that an agent is about to read. It helps when command output or tool output is too large:

- long `xcodebuild` output
- verbose `swift test` runs
- repeated SwiftLint output
- broad `rg` results
- large file reads
- long diffs

In practice, CodeGraph helps decide what to inspect. Headroom could help keep the inspected output smaller.

## Where It Could Help In PokeTrainerLab

Headroom is most relevant when an agent is already using the normal repo workflow but gets very large outputs:

- `xcodebuild test` logs where the useful signal is a small set of errors, warnings, or test summaries
- `swift test` output from package-level runs
- `swiftlint` output when the repo has many warnings but only a few serious violations
- broad `rg` searches across `Features/`, `PokeTrainerLabDomain/`, and `PokeTrainerLabData/`
- large generated project, package, or fixture reads
- long multi-turn debugging sessions where previous command output remains in context

The best evaluation target is not source code itself. It is noisy tool output. For example, a full `make test` run can produce thousands of lines where the agent usually needs the failing target, error lines, and final summary.

## When It Does Not Make Sense

Do not use Headroom when exact source text matters:

- editing Swift code
- reviewing migrations
- checking hardcoded strings
- verifying generated `project.yml` behavior
- auditing subtle Swift concurrency or SwiftUI ownership code
- comparing exact test expectations
- reading short files or narrow command output

Headroom documentation says source code usually passes through unchanged by default, and this is the right behavior for this repo. Agents should still read source files directly when making code changes.

Do not use Headroom as a replacement for:

- `Docs/agents/` hand-written guidance
- CodeGraph symbol exploration
- targeted `rg`
- tests, lint, or build verification

## Risks

- Compression can hide a detail that matters, especially in compiler diagnostics, migration logic, or test assertions.
- A proxy layer can make debugging harder because failures may involve the agent, provider, proxy, cache, or compression settings.
- MCP or proxy setup can become another local-state dependency if it is treated as required.
- Reversible compression helps, but only if the agent notices that it needs to retrieve the original.
- Local cache/retrieval state can expire or differ between machines.
- Maximum-compression modes may introduce latency or extra model/runtime dependencies.

## Proposed Adoption

Keep Headroom opt-in and local only.

Recommended policy:

- no repository install command
- no Makefile target yet
- no committed MCP configuration
- no mandatory proxy
- no generated Headroom cache in git
- no use for exact source-code review unless explicitly requested

If evaluated later, use a local experiment outside the repo:

1. Install Headroom manually following upstream docs.
2. Run an agent through Headroom only for one session.
3. Compare a known noisy workflow such as `make test`, `swift test`, `make lint`, or broad `rg`.
4. Check whether errors, line numbers, and failing targets remain visible.
5. Disable it for source-editing turns when exact code matters.

Adopt more formally only if it consistently preserves diagnostics while reducing context pressure in real PokeTrainerLab workflows.

## Recommendation

Do not integrate Headroom into the repository yet. It is worth a local opt-in experiment for long command output, especially `xcodebuild`, `swift test`, and SwiftLint logs. It should remain separate from build/test/lint and separate from mandatory agent setup.
