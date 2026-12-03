---
bc-version: [all]
domain: events
keywords: [istemporary, event-subscriber, table-event, temporary-record, buffer-table, company-policy]
technologies: [al]
countries: [w1]
application-area: [all]
---

# Table event subscribers exit early on temporary records (Streichers policy)

## Description

Streichers policy. Business Central raises table events for temporary instances of a table as well as for database records. Base application code uses temporary copies of tables such as Sales Header, Sales Line, Item, and Tracking Specification for buffers, previews, copy operations, and report datasets. A subscriber written for real records then runs its logic against data that will never be committed, which wastes work and can write or delete related database records that do not match any committed data.

The policy applies only to subscribers of **table** events: `[EventSubscriber(ObjectType::Table, ...)]`. This covers trigger events (`OnBeforeInsertEvent`, `OnAfterValidateEvent`, `OnAfterDeleteEvent`, and the others) and integration events published by the table (for example `OnBeforeValidateNo`). Subscribers of codeunit, page, report, and other events are outside this policy, even when they receive a record parameter.

## Best Practice

In a table event subscriber, the first statement checks `IsTemporary()` on the subscribed table's record parameter and exits when it is true.

Omit the guard only when the subscriber must act on temporary records (for example, a table that is always temporary, or a table that a standard page fills as a temporary buffer, such as Tracking Specification in Item Tracking Lines). When the guard is omitted, a comment in the procedure states why.

See sample: [`subscriber-exits-early-on-temporary-record.good.al`](subscriber-exits-early-on-temporary-record.good.al).

## Anti Pattern

A table event subscriber that runs logic, reads related tables, or writes records without first checking `IsTemporary()` on the table's record, with no comment explaining the omission. Severity is higher when the subscriber writes or deletes other tables, because a temporary record can then change real data. Also report a guard that appears after other statements, because the earlier statements still run for temporary records.

Do not report subscribers of codeunit, page, report, or other non-table events. Do not report a table event subscriber whose body is empty, or a missing guard that is explained by a comment.

See sample: [`subscriber-exits-early-on-temporary-record.bad.al`](subscriber-exits-early-on-temporary-record.bad.al).
