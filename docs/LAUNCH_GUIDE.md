# Launch guide

## 1. Get it on your phone
1. Put this folder in a new GitHub repo.
2. In App Store Connect, register bundle ID `com.hunterhlh.returntosender` and create the app.
3. Add three repo secrets: `ASC_KEY_P8` (the full text of the .p8 key), `ASC_KEY_ID`, `ASC_ISSUER_ID`. The key needs the Admin role.
4. Actions tab > Build phone apps > Run. The iPhone build goes to TestFlight. The Android job leaves an APK to download.

To change the bundle ID, edit it in `export_presets.cfg`.

## 2. Turn on real ads
Phone builds have no ads until this is done, and the ad buttons stay hidden.
1. In Godot, AssetLib > search "AdMob" by Poing Studios (5.x) > install > enable in Project Settings > Plugins.
2. Project > Tools > AdMob Manager > download the Android and iOS libraries. Follow its iOS and Android setup pages for your AdMob app ID. Android then needs "Use Gradle Build" switched on in the export preset, and the workflow's Android job needs the Gradle template too.
3. Test first with Google's test units, which are already in `scripts/money_native.gd`.
4. Create one Rewarded and one Interstitial unit per platform in AdMob and paste them into `UNITS`. Never tap your own live ads.
5. In AdMob > Privacy & messaging, set up the consent message. The game already asks for consent before loading ads.

## 3. Turn on the subscription
1. Install "godot-iap" by hyochan (1.2.x) the same way.
2. In App Store Connect and Play Console create two auto-renewing subscriptions with these exact IDs: `priority_club_monthly`, `priority_club_yearly`. The prices shown in the game come from the store. $4.99 and $29.99 are placeholders until then.
3. Test with an Apple sandbox account and a Play license tester: buy, restart, restore, cancel.

## 4. Before you submit
- [ ] Replace `PRIVACY_URL` in `scripts/ui.gd` with a real privacy policy page. It currently points at example.com.
- [ ] Put the privacy policy and terms links in the App Store description too. Apple asks for both on subscription apps.
- [ ] Fill in App Privacy (Apple) and Data safety (Google) for AdMob.
- [ ] Pick the age rating honestly. If you target under-13s, the ad rules change a lot. Easiest is to target 13+.
- [ ] Search both stores and a trademark database for the name "Return to Sender". It is a common phrase, so have a subtitle ready.
- [ ] Play a full session on a cheap Android phone and check it stays smooth.
