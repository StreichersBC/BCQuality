---
bc-version: [all]
domain: events
keywords: [singleinstance, event-subscriber, subscriber-codeunit, global-variables, company-policy]
technologies: [al]
countries: [w1]
application-area: [all]
---

# Subscriber codeunits declare SingleInstance = true (Streichers policy)

## Description

Streichers policy. Every codeunit that contains `[EventSubscriber]` procedures declares `SingleInstance = true`. Without it, the platform creates a new codeunit instance for each event raise, so a global variable (a flag that prevents double processing, a cached setup record) is reset to its default on every call. With `SingleInstance = true`, one instance lives for the session and globals keep their values between event raises.

Subscriber codeunits are placed in `src/Subscribers/`, contain only subscriber procedures, and call management or integration codeunits for business logic. One codeunit exists per subscribed BC object.

The same persistence that makes a guard flag work makes other globals dangerous. On a SingleInstance codeunit, a global `Record` variable keeps its filters, its `SetLoadFields` selection, and its current record from one event raise to the next, for the whole session. A global value computed in one call (a quantity, an amount, a status) is still there in the next call. Code that was correct without `SingleInstance` can therefore read stale filters or stale values after the property is added. The shared article on bounded globals in SingleInstance subscribers also applies.

## Best Practice

Declare `SingleInstance = true` on every subscriber codeunit. Keep globals to flags that are meant to persist, a setup record, or a bounded cache, and clear any collection at a defined reset point.

Declare `Record` variables and per-call values (quantities, amounts, intermediate results) as local variables in the subscriber procedure, not as globals.

When adding `SingleInstance = true` to an existing codeunit, first move every global `Record` variable and every per-call value into the procedures that use them. Only then add the property.

See sample: [`subscriber-codeunit-declares-singleinstance.good.al`](subscriber-codeunit-declares-singleinstance.good.al).

## Anti Pattern

A codeunit with `[EventSubscriber]` procedures and no `SingleInstance` property. Report it as a policy finding even when the codeunit has no globals. When the codeunit has global `Record` variables or per-call values, say in the finding that they must be moved to locals before the property is added, so the fix does not introduce stale filters or values.

A SingleInstance subscriber codeunit with a global `Record` variable that a subscriber filters or reads, or a global per-call value that a subscriber sets and later reads. Report it as a defect: the second event raise in a session sees the first raise's filters or value.

Do not report the absence of `SingleInstance` on a codeunit with `EventSubscriberInstance = Manual`. Its lifetime is controlled by `BindSubscription`.

See sample: [`subscriber-codeunit-declares-singleinstance.bad.al`](subscriber-codeunit-declares-singleinstance.bad.al).
