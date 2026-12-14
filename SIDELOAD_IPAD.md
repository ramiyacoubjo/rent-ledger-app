# تثبيت دفتر الإيجارات على iPad بدون Mac

المسار: **Codemagic (يبني IPA على سحابة Mac)** → **Sideloadly (يثبّت من ويندوز)**

Bundle ID: `com.soofra.rentLedgerApp`

---

## أ) مرة واحدة على الكمبيوتر

### 1) Sideloadly
1. حمّل من: https://sideloadly.io  
2. ثبّته وافتحه  
3. وصّل الـ iPad بـ USB  
4. على الآيباد: Settings → Privacy & Security → **Developer Mode** = ON (ثم إعادة تشغيل إذا طلب)

### 2) حسابات مجانية تحتاجها
- **Apple ID** (عادي مجاني) — لـ Sideloadly  
- **GitHub** — لرفع الكود  
- **Codemagic** — https://codemagic.io (سجّل بـ GitHub)

> ملاحظة: التوقيع المجاني من Apple يدوم حوالي **7 أيام**؛ بعدين تعيد التثبيت من Sideloadly بنفس الـ IPA.

---

## ب) رفع المشروع لـ GitHub

من مجلد `flutter`:

```bat
git init
git add .
git commit -m "Rent ledger Flutter app for Sideloadly IPA"
```

أنشئ مستودع فارغ على GitHub ثم:

```bat
git remote add origin https://github.com/USER/REPO.git
git branch -M main
git push -u origin main
```

(بدّل USER/REPO باسمك)

---

## ج) بناء IPA على Codemagic

1. ادخل https://codemagic.io واربط GitHub  
2. Add application → اختر مستودع المشروع  
3. Project type: **Flutter** / أو استخدم ملف `codemagic.yaml` الموجود  
4. Workflow: **iOS IPA for Sideloadly** (`ios_sideload`)  
5. Start new build  
6. بعد النجاح: حمّل الملف **`RentLedger-sideload.ipa`**

لا تحتاج اشتراك Apple Developer المدفوع لهذه الطريقة مع Sideloadly.

---

## د) التثبيت على الآيباد

1. افتح **Sideloadly**  
2. اسحب `RentLedger-sideload.ipa`  
3. اختر جهاز الـ iPad  
4. Apple ID + كلمة المرور (وقد يطلب App-Specific Password إذا 2FA)  
5. Start  
6. على الآيباد: Settings → General → VPN & Device Management → ثق بالمطوّر  
7. افتح التطبيق

---

## إذا فشل البناء على Codemagic
أرسل سطر الخطأ من الـ build log، ونعدّل `codemagic.yaml`.
