# AI Agent (Command Bar)

A natural-language agent that takes action across every CMS module. Type a prompt anywhere in the admin → the agent figures out what to do, shows a preview, executes on confirmation.

## Example: Email Series

```
User: "Create a 20-email welcome series for new blog subscribers,
       send every 3 days, focus on fitness coaching"

→ Claude receives prompt + tenant context + tool definitions
→ generate_email_sequence({ topic, count: 20, frequency_days: 3, audience })
→ Server generates 20 drafts using Claude
→ create_campaign({ name, trigger: "blog_subscribe", emails: [...] })
→ UI streams a preview of all 20 emails, editable inline
→ User clicks "Create Campaign" → saved to Supabase
```

## Example: Invoice

```
User: "Invoice Chris Evans $300 for website consultation"

→ search_contacts({ query: "Chris Evans" })
→ preview_invoice({ contact_id, line_items: [...] })
→ UI shows editable invoice preview
→ User confirms → create_invoice → send_invoice
```

## Architecture

```
User prompt (browser)
        ↓
POST /api/ai/agent  (streaming)
        ↓
Claude API (claude-opus-4-7) with tool_use
  — system prompt: tenant context, modules, data summaries
  — tools: every CMS action
        ↓
Server executes tool calls against Supabase
        ↓
Claude streams summary + tool results back
        ↓
UI renders preview cards → editable → confirm button
```

Model routing:
- Default: `claude-sonnet-4-6` (fast, cheap).
- Long-form / complex: `claude-opus-4-7`.
- Fallback: OpenAI `gpt-4o`.

## Tool Registry — `lib/agentTools.ts`

Each module's API route file exports its tool definitions; `agentTools.ts` imports and merges. Adding a feature = adding tools to the export.

```ts
const tools = [
  // Contacts
  { name: "search_contacts",     inputSchema: { query: string } },
  { name: "create_contact",      inputSchema: { name, email?, phone? } },

  // Invoices
  { name: "preview_invoice",     inputSchema: { contact_id, line_items[], notes? } },
  { name: "create_invoice",      inputSchema: { contact_id, line_items[], due_date? } },
  { name: "send_invoice",        inputSchema: { invoice_id } },

  // Email
  { name: "generate_email_sequence", inputSchema: { topic, count, audience, tone? } },
  { name: "create_campaign",     inputSchema: { name, trigger, emails[], frequency_days } },

  // Bookings
  { name: "list_appointments",   inputSchema: { from?, to? } },
  { name: "cancel_appointment",  inputSchema: { appointment_id, reason? } },

  // Blog
  { name: "generate_blog_post",  inputSchema: { topic, length?, tone? } },
  { name: "create_post",         inputSchema: { title, content, excerpt? } },

  // Site
  { name: "update_page_seo",     inputSchema: { page_slug, meta_title?, meta_desc?, og_image? } },

  // Conversations
  { name: "send_message",        inputSchema: { contact_id, channel, message } },
  { name: "list_unread",         inputSchema: {} },
];
```

## Command Bar UI

- `Cmd+K` (Mac) / `Ctrl+K` (Windows) opens it from anywhere in the admin.
- Also available as a persistent chat panel (sidebar toggle).
- Streaming response: text + structured preview cards as the agent works.
- Preview cards (invoice, campaign, post) have an editable mini-form before confirm.
- Buttons: "Confirm & Save", "Edit First", "Cancel".
- History of recent prompts for re-use.
- Tenant-scoped: agent only sees the current tenant's data (or all tenants for super_admin).

## System Prompt Context (injected per request)

```
You are the AI assistant for {tenant.name}'s admin panel.
Today is {date}. The business has {contact_count} contacts,
{upcoming_appointments} upcoming appointments, and {open_invoices} unpaid invoices.

Available modules: site editor, blog, email campaigns, bookings, contacts,
conversations, invoices, payments.

Always show a preview before creating or sending anything.
Ask for clarification if the request is ambiguous.
Use search_contacts before creating a contact to avoid duplicates.
```
