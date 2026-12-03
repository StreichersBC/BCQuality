---
bc-version: [all]
domain: style
keywords: [label, comment, placeholder, strsubstno, translation, company-policy]
technologies: [al]
countries: [w1]
application-area: [all]
---

# Every label placeholder has a Comment, even when its meaning seems obvious (Streichers policy)

## Description

Streichers policy, stricter than the shared guidance. The shared article allows a label without a `Comment` when the placeholder meaning is obvious from the text. At Streichers, every `Label` that contains `%1` or later placeholders carries a `Comment` that names each placeholder, with no exception for obvious cases. Reviewers then check one simple rule instead of judging what is obvious.

The format string passed to `StrSubstNo`, `Error`, `Message`, or `ErrorInfo.Create` is always a `Label`, never a literal, a `Text` variable, or a concatenation. Label names use the suffix that matches their use: `Err`, `Qst`, `Msg`, `Txt`, or `Tok` with `Locked = true`.

## Best Practice

Write `Comment = '%1 = <meaning>, %2 = <meaning>'` with one entry per placeholder, in order. The number of placeholders matches the number of values passed. A `Locked = true` label with a `Tok` suffix does not need a `Comment`.

See sample: [`label-comment-on-every-placeholder.good.al`](label-comment-on-every-placeholder.good.al).

## Anti Pattern

A label with any placeholder and no `Comment`, including single-placeholder labels such as `'Customer %1'`. A `Comment` that does not name each placeholder. A label whose suffix does not match its use.

See sample: [`label-comment-on-every-placeholder.bad.al`](label-comment-on-every-placeholder.bad.al).
