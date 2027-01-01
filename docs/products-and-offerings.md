# Products, prices, and what is still blocked

Written 2027-01-01. The product set is identical across Google Play, App Store
Connect and RevenueCat: same six identifiers, same US prices, same entitlement.
Nothing has been created in any store or in RevenueCat yet, because none of the
three has an app record for this package and the issue forbids store work before
Mohammed's review.

## The six products

| Purpose | Play product id | App Store id | Type | US price |
| --- | --- | --- | --- | --- |
| Pro week | `pro_weekly` (base plan `weekly`) | `com.roidnet.az104prep.pro_weekly` | auto-renewable, 1 week | 2.99 |
| Pro month | `pro_monthly` (base plan `monthly`) | `com.roidnet.az104prep.pro_monthly` | auto-renewable, 1 month | 6.99 |
| Pro year | `pro_yearly` (base plan `yearly`) | `com.roidnet.az104prep.pro_yearly` | auto-renewable, 1 year | 29.99 |
| Pro lifetime | `pro_lifetime` | `com.roidnet.az104prep.pro_lifetime` | one-time, non-consumable | 39.99 |
| Welcome year | `pro_yearly_discount` (base plan `yearly-discount`) | `com.roidnet.az104prep.pro_yearly_discount` | auto-renewable, 1 year | 19.99 |
| Welcome lifetime | `pro_lifetime_discount` | `com.roidnet.az104prep.pro_lifetime_discount` | one-time, non-consumable | 29.99 |

The App Store ids carry the bundle prefix because an Apple product identifier is
unique across the developer account. Play keeps the bare id. The app's matcher in
`lib/core/billing/billing.dart` accepts both shapes (`contains`), because Play
appends the base plan to a subscription id.

## RevenueCat

- Entitlement: `pro`.
- Offering `default`: the four regular products.
- Offering `welcome`: `pro_yearly_discount` and `pro_lifetime_discount`. The
  paywall swaps to this offering when the first paywall is closed, which is the
  real-discount-on-close behaviour the standing rule asks for.
- Public SDK keys are injected at build time (`RC_ANDROID_KEY`, `RC_IOS_KEY`),
  never committed. A build with no key has billing off and gates nothing.

## Why these prices

See `competitors.md`. Short version: the only competitor with published prices
sells $49.99 a year with no lifetime option and no Arabic, so the year sits 40%
under it, the month sits under its $7.99 month, and the lifetime exists for the
person studying for one exam.

## Blocked, and by what

1. **Google Play products** need the app record to exist in Play Console, and the
   `roidnet-ci` service account to be added to it. Neither can be done by API and
   neither is done yet for this package.
2. **App Store products** need the app record and the IAP key in App Store
   Connect; same blocker.
3. **RevenueCat** products can be created only against a store app that exists,
   so the project is prepared here and created after the store records.
4. **AdMob** has no application and no ad units for this package. The app is wired
   for all five formats and reads them from `--dart-define`; until the units
   exist, `AdConfig.isConfigured` is false and the app runs with ads off. This is
   the one item where "the five formats really appear" cannot be proven yet.
