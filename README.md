# Powderyard

Powderyard is a one-tap snow arcade. You hop a chicken across fresh gaps between drifts. Each landing ages the snow you left, so packed footprints cannot be used again. Depth is how many columns the run has crossed. It is for people who want a quiet offline hop with a readable miss, on the phone, with no account and no network.

## Architecture

State is a Powder ADT fold with three phases: Perch, Arc, and Sink. Those phases live on one `RunLedger` root. The yard is not a list of records. It is the fold of the live run.

A tap in Perch, when the leading gap is inside hop range and its tile still has footprint age zero, appends a HopMark and folds Perch into Arc. Landing on that virgin gap appends a LandMark, increments yard depth, stamps a FootMark on the tile you left, and folds Arc back to Perch. Landing on a drift or on packed snow appends a SinkMark and folds Arc into Sink. A tap before the gap is in range appends an EarlyMark and stays in Perch. A tap during Arc appends a DoubleMark and is refused, so depth cannot change in the air. An empty yard appends a Flurry.

This fits the product because every frame is one of three physical situations, and the illegal ones are transitions the reducer will not take. `YardPresentation` only copies that fold for the chrome. Screens never write the file. `RunLedgerStore` keeps the ledger in memory and projects it to an atomic file plus the UserDefaults key `pyd.ledger.v1` after a short debounce. Simulator launches seed once behind `pyd.demo.v1`.

## Gap-then-land

The reason to pick this app is the footprint. You may hop only virgin snow in the current gap window. Old landings fade and then refuse you. The first tap on a seeded yard is already live: the chicken is perched on column zero and the next gap is in range. Missing onto a drift or onto aged snow ends the run. Tapping again while the hop is in the air does not start a second hop.

## Art

Style: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting.

Exact prompts:

- `pyd_Onboarding1`: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting., a person or object that is this product in one glance
- `pyd_Onboarding2`: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting., the primary action of this product, mid-gesture
- `pyd_Onboarding3`: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting., a later moment when the product has accumulated meaning
- `pyd_EmptyHome`: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting., a solid closed bowl, crate or folded cloth waiting to be used — ceramic, wood or fabric, fully opaque, not glass
- `pyd_TwistHero`: Liquid chrome metallic render blended with tactile mixed-media paper and frosted relief textures, sculpted with crisp specular highlights, clean alpha cutout silhouettes, and high-contrast studio lighting., an emblem representing this app's signature feature
- `pyd_Splash`: Full-canvas vertical launch backdrop in liquid chrome metallic render and layered mixed-media texture depicting a quiet winter yard with receding drift ridges and crisp metallic specular arcs.
- `pyd_CardBackdrop`: Wide horizontal card surface in liquid chrome metallic render with subtle mixed-media grain, sculpted ridge contours, and soft specular sheen suitable for behind high-contrast typography.

## How this differs

Portfolio apps that charge a jump or hop traffic gaps are a different verb. Powderyard never holds to charge, never crosses a road, and never keeps score in a browser. The persisted act is deepening yard depth through hop and land marks.

## Build

```sh
xcodegen generate
xcodebuild build-for-testing -scheme Powderyard -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

Unit tests cover the virgin-gap invariant, refused mid-air taps, the fold, a save and reload, and the `-ReviewScreen` argument parser.
