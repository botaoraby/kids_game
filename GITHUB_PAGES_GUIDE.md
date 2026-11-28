## GitHub Pages Deployment Guide
# خطوات رفع اللعبة على GitHub Pages

## الخطوة 1: إنشاء حساب GitHub
1. اذهب إلى https://github.com
2. أنشئ حساب مجاني إذا لم يكن لديك

## الخطوة 2: إنشاء Repository جديد
1. اضغط على زر "+" في أعلى الصفحة ثم "New repository"
2. اسم المشروع: kids_grade1_flutter_game
3. اختر "Public" (مهم لـ GitHub Pages المجاني)
4. لا تضغط على Initialize README
5. اضغط "Create repository"

## الخطوة 3: رفع المشروع من VS Code Terminal
شغّل هذه الأوامر بالترتيب في Terminal مشروعك:

git init
git add .
git commit -m "Initial commit: Kids Grade 1 Flutter Game"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/kids_grade1_flutter_game.git
git push -u origin main

(استبدل YOUR_USERNAME باسم حسابك على GitHub)

## الخطوة 4: تفعيل GitHub Pages
1. افتح المشروع على GitHub
2. اذهب إلى Settings > Pages
3. في خانة "Source" اختر: GitHub Actions
4. احفظ التغييرات

## الخطوة 5: انتظر التلقائية!
GitHub سيقوم تلقائياً بـ:
- تثبيت Flutter
- بناء اللعبة كـ Web App
- نشرها على الرابط:
https://YOUR_USERNAME.github.io/kids_grade1_flutter_game/

## ملاحظة مهمة:
بعد أول push، اذهب إلى:
GitHub Repository > Actions
وستجد عملية البناء جارية (تستغرق 2-3 دقائق فقط)
