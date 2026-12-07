# Support Ticket Triage Workflow

The package is the shape of a triage pipeline for inbound support tickets: a trigger function and one function each for classification, routing, SLA timer and escalation. The stage functions return status records and call no other service.

## Contents

1. [Quick start](#1-quick-start)
2. [What it does and does not do](#2-what-it-does-and-does-not-do)
3. [Requirements](#3-requirements)
4. [Install and configure](#4-install-and-configure)
5. [Troubleshooting](#5-troubleshooting)
6. [What it stores and where it sends data](#6-what-it-stores-and-where-it-sends-data)
7. [Limits](#7-limits)
8. [Placeholders](#8-placeholders)
9. [Where to go next](#9-where-to-go-next)

## 1. Quick start

1. Install the extension and give consent for its permissions ([Install and configure](#4-install-and-configure)).
2. Call the trigger function from server code.

Illustrative: shows the shape of the call. Replace the placeholders for your project.

```ts
import { createClient } from "@k9o/core";

const k9o = createClient({
  baseUrl: "<gateway-url>",
  apiKey: process.env.K9O_API_KEY,
  orgSlug: "<org-slug>",
  projectSlug: "<project-slug>",
});

const run = await k9o.extensions.get("support-ticket-triage-workflow").functions.ticketTrigger({
  eventType: "ticket.created",
  payload: {},
  receivedAt: new Date().toISOString(),
});
console.log(run); // { runId, status: "pending" }
```

Each function has a Platform SDK sample (`.ts`) and a curl sample (`.sh`) in [snippets/illustrative/](snippets/illustrative/).

## 2. What it does and does not do

The package contains 5 sandbox functions (runtime `bun`), served by one entry point, `src/background.ts`.

| Function | What it does |
|---|---|
| `ticket_trigger` | Accepts a `ticket.created` or `ticket.updated` event, rejects any other event type or a non-object payload, and returns a generated run id with status `pending`. |
| `triage_classify` | Returns status `completed`. Names a ticket-triage agent (urgency, category, team). |
| `triage_route` | Returns status `completed`. Names Slack. |
| `triage_sla_timer` | Returns status `completed`. Names platform cron. |
| `triage_escalate` | Returns status `awaiting_approval` with `reviewer_required: true`. |

Each stage function takes a `runId` and an optional `prevStepOutput` and returns `{ runId, step, status, output }`. The record names the service the stage is designed to be composed with.

It does not:

- Classify a ticket, post a message, start a timer or page anyone.
- Call any other service. The stage functions return fixed status records; connect the real services on the workflow canvas.
- Chain the functions. No function starts the next one.
- Ship a workflow template.
- Record runs. The trigger returns a run id and writes nothing.
- Serve the paths listed in the OpenAPI file (`POST /workflow/trigger`, `GET /workflow/runs`, `GET /workflow/runs/{run_id}`); the package registers no handler for them, and emits none of the error codes the file lists.

## 3. Requirements

- A project with the extension installed.
- Consent at install for the permissions in [Install and configure](#4-install-and-configure).
- No credential role.
- Versions: `@k9o/extension-runtime` and `@k9o/extension-manifest` `^1.7.0`; the extension version is `1.0.1`.

## 4. Install and configure

The manifest declares no settings, no credential roles and no schedules.

| Domain | Action | Qualifier |
|---|---|---|
| `documents` | `read` | `*` |
| `documents` | `write` | `*` |
| `collections` | `read` | `*` |
| `functions` | `invoke` | `*` |
| `webhooks` | `subscribe` | `ticket.created`, `ticket.updated` |

The manifest declares these feature flags (project scope, on by default). No code in the package reads them.

| Flag | Declared purpose |
|---|---|
| `enable_sentiment_escalation` | Escalate on low sentiment. |
| `enable_vip_routing` | Apply a VIP-account routing override. |
| `pagerduty_p1_escalation` | Route priority 1 tickets to PagerDuty on-call. |

## 5. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Trigger returns `rejected`, `unsupported eventType: ...` | The event type is not `ticket.created` or `ticket.updated` | Send one of those types |
| Trigger returns `rejected`, `payload must be an object` | `payload` is missing, `null` or not an object | Send an object |
| A stage returns `failed`, `runId is required` | `runId` is missing or blank | Pass the run id from the trigger |
| A stage returns `completed` and nothing changed elsewhere | The stage functions call no service | Add the real action on the workflow canvas |

## 6. What it stores and where it sends data

The package declares no tables, stores nothing and sends nothing outside the project. Each function returns its result to the caller.

## 7. Limits

The package enforces no count, size or rate limit.

## 8. Placeholders

| Placeholder | Stands for | Where to find it |
|---|---|---|
| `<gateway-url>` | Base URL of your platform API | From the operator of your deployment |
| `<org-slug>` | Your organization's slug | Your organization settings |
| `<project-slug>` | The project the extension is installed in | Your project settings |
| `{run_id}` | A run id, in the OpenAPI path | Returned by the trigger function |
| `<run-id>` | A run id | Returned by the trigger function |
| `<received-at>` | The time the event was received, as an ISO 8601 string | Your application |
| `$K9O_BASE_URL` | Base URL of your platform API (curl samples) | From the operator of your deployment |
| `$K9O_PROJECT` | The slug of your project (curl samples) | Your project settings |
| `$K9O_API_KEY` | Your project API key, read from the environment | Your project settings |

## 9. Where to go next

- [Examples](snippets/illustrative/)
