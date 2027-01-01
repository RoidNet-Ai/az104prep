# Store copy: AZ-104 Prep

Final copy for both stores, both languages. Nothing here is uploaded: the repo
holds the text only, and the issue is explicit that no store upload happens
before Mohammed's review.

## Google Play

Title (limit 30): `AZ-104 Prep: Azure Admin 2027` (29) / `تحضير AZ-104 لمسؤول أزور` (24)
Short description (limit 80): `AZ-104 practice: sourced explanations, mock exams, Arabic.` (58) / `تدريب AZ-104 بأسئلة مشروحة بمصدر واختبارات تجريبية.` (51)

Full description: **3154 characters in English, 2575 in Arabic**, both inside the
2,500-3,900 range the standing rule sets. Files:
`fastlane/metadata/android/en-US/full_description.txt` and
`fastlane/metadata/android/ar/full_description.txt`. These only ever grow.

## App Store

Name (30): `AZ-104 Prep: Azure Admin 2027` / `تحضير AZ-104 لمسؤول أزور`
Subtitle (30): `Sourced AZ-104 practice` (23) / `أسئلة AZ-104 بمصدر` (18)
Keywords (100): `az104,azure,administrator,cloud,exam,practice,mock,storage,networking,rbac` (74)
Promotional text: filled in both languages.
Description: the same text as the Play full description, so the two stores cannot drift.
Files under `fastlane/metadata/ios/en-US` and `fastlane/metadata/ios/ar-SA`.

## Keywords used, and where they come from

The exam domains themselves and the words the competitor listings rank with
(see `competitors.md`): az-104, azure administrator, azure admin, cloud admin,
AZ-104 practice test, mock exam, exam questions, Microsoft Learn, Azure RBAC,
Azure storage, virtual network, NSG, Azure backup. The primary keyword for Play
is "AZ-104", in the title and in the first 200 characters of the description;
the secondary words (practice test, mock exam, explanations, Microsoft Learn,
Arabic, offline) recur naturally in the body rather than being stuffed.

## Links both stores require

- Privacy policy: https://roidnet.com/links/app-privacy.html
- Terms of use: https://roidnet.com/links/app-terms.html

## Declarations

- Contains ads: yes, in the free tier only: banner above the bottom bar,
  interstitial at a natural break, app-open on return, labelled native ad in the
  lesson list, rewarded video behind the extra lesson. Pro removes all five.
- Ads are non-personalised only; no ATT prompt, no tracking across apps.
- In-app purchases: six products, listed in `products-and-offerings.md`.
- No account, no server, no analytics, no cloud sync. Progress stays on the phone.
- Not affiliated with Microsoft; every question is original, none is a real exam item.

## The free tier, stated the same way everywhere

35% of every lesson is free, capped at 100 questions per lesson, with ads. Pro
removes the ads and opens every question.

## What this copy does not claim

- No pass guarantee, no score prediction, no "official" wording.
- No claim of a question count other than the real one (330 at this build).
- No cloud sync and no multi-device progress: the listing says progress is local.
