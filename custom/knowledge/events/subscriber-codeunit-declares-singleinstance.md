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

This policy does not remove the duty to keep globals small. The shared article on bounded globals in SingleInstance subscribers still applies.

## Best Practice

Declare `SingleInstance = true` on every subscriber codeunit, including codeunits that hold no globals today. Keep globals to flags, a setup record, or a bounded cache, and clear any collection at a defined reset point.

See sample: [`subscriber-codeunit-declares-singleinstance.good.al`](subscriber-codeunit-declares-singleinstance.good.al).

## Anti Pattern

A codeunit with `[EventSubscriber]` procedures and no `SingleInstance` property. Report it as a policy finding even when the codeunit has no globals, because a later change that adds a guard flag would fail silently.

Do not report the absence of `SingleInstance` on a codeunit with `EventSubscriberInstance = Manual`. Its lifetime is controlled by `BindSubscription`.

See sample: [`subscriber-codeunit-declares-singleinstance.bad.al`](subscriber-codeunit-declares-singleinstance.bad.al).
