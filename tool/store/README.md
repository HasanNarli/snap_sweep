# Store images

App Store (iPhone 6.9", 1290×2796) and Play Store (1080×2160, plus the
1024×500 feature graphic) images in English and Turkish, built from the
real app. Output goes to `store/`.

```bash
RAW=build/store_raw
for lang in en tr; do
  flutter test tool/screenshots --update-goldens \
    --dart-define=SHOT_LANG=$lang --dart-define=SHOT_SCALE=3 \
    --dart-define=SHOT_OUT=../../$RAW/ios_$lang
  flutter test tool/screenshots --update-goldens \
    --dart-define=SHOT_LANG=$lang --dart-define=SHOT_SCALE=3 \
    --dart-define=SHOT_DEVICE=android \
    --dart-define=SHOT_OUT=../../$RAW/android_$lang
done
python3 tool/store/compose.py $RAW store   # needs Pillow
```

Headlines live in `compose.py`. Paywall prices come from the test fake, so
re-render once the real store prices are set.
