---
bc-version: [23..]
domain: error-handling
keywords: [errorinfo, title, detailedmessage, addnavigationaction, addaction, err-suffix, company-policy]
technologies: [al]
countries: [w1]
application-area: [all]
---

# User-facing errors use ErrorInfo with a title, a detail, and an action where one applies (Streichers policy)

## Description

Streichers policy, stricter than the shared ErrorInfo guidance. The shared article recommends ErrorInfo for recoverable failures. At Streichers, every new or changed user-facing validation error in application code is raised as an `ErrorInfo` so that the user learns why it happened, where the data is, and how to fix it.

The message text comes from a `Label` whose name ends in `Err` (for example `MissingSetupErr`). The older form `Err...Lbl` is not used. Because `ErrorInfo.Message` takes finished text, building the message with `StrSubstNo(SomeErr, ...)` before passing it to `ErrorInfo.Create` is the accepted form here.

## Best Practice

Each user-facing error sets:

- A `Title`: sentence case, no trailing period, at most 50 characters.
- A `DetailedMessage` that states the business rule and how to correct the data.
- When the offending record exists: `RecordId`, `PageNo`, and `AddNavigationAction`.
- When a corrective procedure exists: `AddAction`, whose target method accepts an `ErrorInfo` parameter.

When the record does not exist yet, set `PageNo` to the list page and add a navigation action to the list, or omit navigation. Do not add navigation that points at an empty `RecordId`.

See sample: [`errorinfo-carries-title-detail-and-navigation.good.al`](errorinfo-carries-title-detail-and-navigation.good.al).

## Anti Pattern

A new or changed user-facing `Error` with only a message, an `ErrorInfo` without `Title` or `DetailedMessage`, a navigation action without a page and record, or an error label named with the `Lbl` suffix.

Do not apply this policy to `Error('')` used to roll back silently, to errors in test codeunits, or to errors raised by installation and upgrade code that no user sees. Existing code is upgraded only when it is changed.

See sample: [`errorinfo-carries-title-detail-and-navigation.bad.al`](errorinfo-carries-title-detail-and-navigation.bad.al).
