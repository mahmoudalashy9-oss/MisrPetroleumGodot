# محطة مصر للبترول — نسخة Godot 4.3 (مجانية 100% بدون رخصة أو Secrets)

## خطوات التشغيل على GitHub Actions (3 دقائق فقط):
1. ارفع محتويات الفولدر ده في **جذر Repository جديد** على GitHub (مثلاً `MisrPetroleumGodot`).
2. انسخ الـ 16 مجسم (`.fbx` أو `.glb`) جوه فولدر **`models/`** بنفس الأسماء دي:
   - `worker_player`, `canopy`, `price_totem`, `pump_92`, `kiosk_market`, `car_wash`, `mobil1_shop`
   - `tuktuk`, `dabbaba`, `taxi`, `microbus`, `heavy_truck`, `loader`, `excavator`, `motorcycle`, `tanker_truck`
   *(الكود بيدعم `.glb` و `.fbx` تلقائيًا، ولو أي مجسم ناقص بيحط بديل مؤقت).*
3. ادخل تاب **Actions** في GitHub، اختار **Build Misr Petroleum Godot APK** ودوس **Run workflow**.
   **مفيش أي Secrets ولا رخصة ولا حساب مطلوب!** بعد دقايق هتلاقي ملف `MisrPetroleumStation.apk` جاهز للتحميل من **Artifacts**.
