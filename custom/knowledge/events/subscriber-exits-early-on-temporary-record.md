---
bc-version: [all]
domain: events
keywords: [istemporary, event-subscriber, temporary-record, buffer-table, company-policy]
technologies: [al]
countries: [w1]
application-area: [all]
---

# Subscribers exit early on temporary records (Streichers policy)

## Description

Streichers policy. Business Central raises table events for temporary instances as well as database records. Base application code uses temporary copies of tables such as Sales Header and Sales Line for buffers, previews, copy operations, and report datasets. A subscriber written for real records then runs its logic against data that will never be committed, which wastes work and can write related database records that do not match any committed document.

## Best Practice

When a subscriber receives a table record, the first statement checks `IsTemporary()` and exits when it is true.

Omit the guard only when the event exists to process temporary records (for example, a buffer table that is always temporary, or an event raised only while a report dataset is built) and the subscriber must act on them. When the guard is omitted, a comment in the procedure states why.

See sample: [`subscriber-exits-early-on-temporary-record.good.al`](subscriber-exits-early-on-temporary-record.good.al).

## Anti Pattern

A subscriber that receives a record parameter and runs logic, reads related tables, or writes records without first checking `IsTemporary()`, with no comment explaining the omission. Also report a guard that appears after other statements, because the earlier statements still run for temporary records.

Do not report subscribers whose parameters contain no record, or a missing guard that is explained by a comment.

See sample: [`subscriber-exits-early-on-temporary-record.bad.al`](subscriber-exits-early-on-temporary-record.bad.al).
