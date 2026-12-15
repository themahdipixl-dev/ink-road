# Stage 15: ads and IAP
- FIRST search the web: AdMob plugin for Godot 4, Iranian ad networks, Bazaar/Myket IAP. Present options and risks; choose with the user.
- `ad_service.gd`: `show_rewarded(placement)`, `show_interstitial()`, `is_ready()`; mock and real implementations.
- Rewarded placements per Registry.
- Interstitials: only after level 5, at most every 3 levels, 90s+ apart, never mid-game.
- `iap_service.gd`: remove ads (rewarded stay), coin packs, simple season pass.
- Restore purchases, simple verification, privacy consent on first run.

Accept: all flows work in test mode; config table ready for real IDs.
