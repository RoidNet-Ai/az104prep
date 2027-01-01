# Competitors, their gaps, and the price we chose

Checked 1 January 2027 from the Google Play listings themselves (fetched, not
recalled) plus the App Store listing names. Every claim below names where it
came from. Keyword volumes were not available: keywords.roidnet.com did not
resolve during this build, so the keyword list in `store-copy.md` is built from
the exam domains and the words the competitors themselves rank with, not from a
volume tool.

## What the category is

Every AZ-104 app is one of two products:

1. **A question bank** (300 to 5,000 items, mock exams, progress by domain).
2. **A course** (video or text lessons, then a small quiz).

Almost none of them do the thing a real candidate needs between those two:
an answer that is explained *and* traceable to an official page, in the
candidate's own language, on a phone, offline.

## The competitors and their prices

| App (Play listing) | Question volume claimed | Free / paid | Notes |
| --- | --- | --- | --- |
| AZ-104 Exam Pass (`com.exampass.azure.administrator`) | 650+ questions, 100+ flashcards | Free download, subscription: $7.99/month, $14.99/quarter, $29.99/half-year, $49.99/year | No ads, no lifetime option, English only, states it is not affiliated with Microsoft |
| AZ-104 Pocket Study (`com.devapps.az104`) | 5,000+ questions claimed | Free with in-app purchases | 3.3 stars on Play; store text names the other AZ-104 apps it competes with |
| Azure-Administrator AZ104 Prep (`com.azureadministratorexampreppro.enoumen`) | not stated | free | 100+ downloads |
| AZ 104 Exam Prep 2026 (`aplus.exam_az104`) | not stated | contains ads | 50+ downloads |
| AZ-104 Exam 2026 (`com.trieudadlovestun.az104`) | not stated | free | 3.67 stars, 5,000+ downloads |
| Azure AZ-104 Pocket Study / Huit `jp.huit.az104prep` | not stated | $4.99 paid, no in-app | English only |

## What people complain about, in their own reviews

Read on the Pocket Study listing (3.3 stars), which is the largest of the small
apps:

1. **"The only thing that would be nice to have is synchronization with cloud,
   so that I can keep the progress on multiple devices, for now it's local
   only."** Progress is trapped on one phone.
2. **"I'm waiting for the questions to get a little bit more difficult! Only 20
   questions so far."** The advertised 5,000 questions are not what a free user
   actually reaches.
3. **"One change I would recommend is to provide a link to Microsoft Learn so I
   can review a module I may not have remembered correctly."** The explanation
   stops at the answer; there is no way to check it or read further.

Those three are the gaps this app is built against, and they are gaps a small
app can actually close:

| Their gap | What az104prep does |
| --- | --- |
| No source behind an answer | Every question carries an official Microsoft Learn URL, shown under the explanation, and the bank is checked against those pages |
| Free tier that stops at a sample | 35% of every lesson is free, capped at 100 questions per lesson, and the cap is visible on the lesson tile |
| English only | Full Arabic UI and Arabic explanations, written as simple Fusha with Latin digits, RTL first-class |
| Subscription only | A lifetime purchase beside the subscriptions, priced below a year of the closest competitor |
| Progress on one device only | Honest limit: progress is on the device and works offline; there is no account and no sync, and the listing says so rather than implying it |
| No way to see which domain is weak | Accuracy per domain, a missed-question queue, and a timed mock exam across all five domains |

## The price, and why

The only competitor with published prices is AZ-104 Exam Pass at $49.99 a year.
It has no lifetime option and no Arabic. Pocket Study sells a subscription whose
price is not shown on the listing.

| Product | Price (USD) | Why |
| --- | --- | --- |
| `pro_weekly` | 2.99 | A single exam date inside two weeks: two weeks costs less than one month of the competitor |
| `pro_monthly` | 6.99 | Under the competitor's $7.99 month |
| `pro_yearly` | 29.99 | 40% under the competitor's $49.99 year, which is the headline comparison a buyer makes |
| `pro_lifetime` | 39.99 | The answer to "I am studying for one exam": cheaper than one year of the competitor and it never renews |
| `pro_yearly_discount` | 19.99 first year | The real discount product behind the first paywall close, not a painted number |
| `pro_lifetime_discount` | 29.99 once | The second line of the same offer |

The same six products, with the same identifiers and the same US prices, are the
ones to create in Google Play, App Store Connect and RevenueCat. Nothing is
priced per store.
