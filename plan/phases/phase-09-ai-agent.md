# Phase 9 — AI Agent (Command Bar)

**Goal:** Cmd+K natural-language agent that takes action across every module.
**Depends on:** Phase 1 + every feature module that exposes tools (3, 4, 5, 6, 7).
**Module spec:** `plan/modules/ai-agent.md`.

Six sub-phases — start with non-agent inline assists so the AI plumbing is in place before the agent itself.

---

## 9A — AI Provider Clients & Inline Assists

Get the LLM clients working in narrow, low-stakes contexts first.

- [ ] `lib/anthropic.ts` — Claude client with model routing.
- [ ] `lib/openai.ts` — OpenAI client (fallback path).
- [ ] "Improve" button on text fields in section/blog editors (sends current text → LLM → preview suggested rewrite).
- [ ] SEO suggestion button on page editor (proposes meta title + description).
- [ ] Blog draft generator (topic + length → draft post).

**Done when:** The three inline assists work end-to-end against real Claude responses.

---

## 9B — Tool Registry

Catalog of every action the agent can take.

- [ ] `lib/agentTools.ts` — tool schema definitions (see `plan/modules/ai-agent.md`).
- [ ] Each module's API route file exports its tools; `agentTools.ts` imports + merges.
- [ ] Each tool has a `handler(input, ctx)` that runs the action against Supabase.
- [ ] Test: invoke each tool by hand, confirm it returns expected shape.

**Done when:** All tools listed in the module spec are implemented and unit-tested.

---

## 9C — Streaming Agent Endpoint

The brain.

- [ ] `app/api/ai/agent/route.ts` — accepts a prompt, streams Claude responses.
- [ ] System prompt assembly: tenant context, data summaries (counts of contacts / appointments / invoices).
- [ ] Tool-use loop: receive tool_use, run handler, return tool_result, continue.
- [ ] Tenant scoping: handlers receive `ctx.tenantId`; can't read other tenants' data.
- [ ] Server-Sent Events streaming.

**Done when:** Hitting the endpoint with `curl` and a prompt streams a coherent response that calls one or more tools.

---

## 9D — Command Bar UI

The user surface.

- [ ] Cmd+K / Ctrl+K trigger from anywhere in the admin (global hotkey).
- [ ] Modal with input + streaming response area.
- [ ] Persistent chat panel toggleable from the sidebar.
- [ ] Recent prompts history.
- [ ] Streaming display: text + structured tool-call cards as they arrive.

**Done when:** I can press Cmd+K, type a prompt, and watch the response stream in.

---

## 9E — Preview & Confirmation Flow

Don't auto-commit destructive actions.

- [ ] Preview cards for: invoices, campaigns, posts, contact creates.
- [ ] Each card has an editable mini-form (the tool returns a "preview" payload before the "save" tool fires).
- [ ] Buttons: "Confirm & Save", "Edit First", "Cancel".
- [ ] Save flow re-invokes the matching `create_*` tool with possibly-edited payload.
- [ ] Audit log: every confirmed action recorded with prompt + final payload.

**Done when:** "Invoice Chris $300" produces an editable invoice preview; clicking confirm saves the exact preview values.

---

## 9F — Auto-registration of New Module Tools

Future-proofing so adding a feature doesn't require touching the agent core.

- [ ] Convention: every module exports `agentTools` from its route file.
- [ ] `lib/agentTools.ts` discovers + merges them at module load.
- [ ] Doc snippet in `CLAUDE.md` describing the convention so new features pick it up.

**Done when:** Adding a new tool to a module's route file makes it available to the agent without editing `agentTools.ts`.
