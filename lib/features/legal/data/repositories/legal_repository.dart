enum LegalDocumentType { termsOfService, privacyPolicy }

class LegalRepository {
  String getDocumentContent(LegalDocumentType type, String lang) {
    final safeLang = lang.length > 2 ? lang.substring(0, 2) : lang;

    if (type == LegalDocumentType.privacyPolicy) {
      return _privacy[safeLang] ?? _privacy['uz']!;
    } else {
      return _terms[safeLang] ?? _terms['uz']!;
    }
  }

  static final Map<String, String> _privacy = {
    'uz': """
# MAXFIYLIK SIYOSATI

**1. MA'LUMOTLARNI YIG'ISH**
Biz quyidagilarni yig'amiz:
- F.I.SH;
- Tug'ilgan sana;
- Yashash hududi;
- Telefon raqami va email manzili;
- Siz ishlagan test natijalari.

**2. MA'LUMOTLARDAN FOYDALANISH**
Sizning ma'lumotlaringiz quyidagi maqsadlarda ishlatiladi:
- Sizga mos kasblarni tavsiya qilish (AI yordamida);
- To'lovlarni qayta ishlash;
- Xizmat sifatini yaxshilash va tahlil qilish.

**3. SUN'IY INTELLEKT (AI)**
Sizning javoblaringiz aniqroq tahlil yaratish uchun sun'iy intellekt algoritmlari tomonidan qayta ishlanishi mumkin. Bunda shaxsingizni aniqlovchi ma'lumotlar oshkor qilinmaydi (anonimlashtiriladi).

**4. XAVFSIZLIK**
Biz ma'lumotlaringizni himoya qilish uchun barcha texnik choralarni ko'ramiz. Ma'lumotlar uchinchi shaxslarga sotilmaydi va faqat to'lov tizimlari yoki bulutli xizmatlar (Google Cloud) bilan zaruriy hollarda almashiniladi.

**5. HISOBNI O'CHIRISH**
Siz istalgan vaqtda ilova sozlamalari orqali hisobingizni va barcha shaxsiy ma'lumotlarni o'chirib tashlash huquqiga egasiz.

**6. BOG'LANISH**
Savollar bo'lsa, bizga murojaat qiling:
Email: privacy@prolab.uz
    """,
    'ru': """
# ПОЛИТИКА КОНФИДЕНЦИАЛЬНОСТИ

**1. СБОР ДАННЫХ**
Мы собираем:
- ФИО;
- Дату рождения;
- Регион;
- Номер телефона и email;
- Результаты пройденных вами тестов.

**2. ИСПОЛЬЗОВАНИЕ ДАННЫХ**
Данные используются для следующих целей:
- Предоставления рекомендаций по подходящим профессиям (через ИИ);
- Обработки платежей;
- Улучшения качества услуг и аналитики.

**3. ИСКУССТВЕННЫЙ ИНТЕЛЛЕКТ (AI)**
Ваши ответы могут быть обработаны алгоритмами ИИ для генерации точного анализа. Личные идентификаторы при этом анонимизируются.

**4. БЕЗОПАСНОСТЬ**
Мы принимаем все меры для защиты ваших данных. Данные не передаются третьим лицам, за исключением платежных систем и необходимых провайдеров облачных услуг (Google Cloud).

**5. УДАЛЕНИЕ АККАУНТА**
Вы можете удалить свой аккаунт и все связанные с ним данные через настройки приложения в любое время.

**6. КОНТАКТЫ**
Email: privacy@prolab.uz
    """,
    'en': """
# PRIVACY POLICY

**1. DATA COLLECTION**
We collect:
- Full name;
- Date of birth;
- Region;
- Phone number and email;
- Your test results.

**2. DATA USAGE**
Data is used for:
- Providing suitable career recommendations (via AI);
- Processing payments;
- Service improvement and analytics.

**3. ARTIFICIAL INTELLIGENCE (AI)**
Your answers may be processed by AI algorithms to generate accurate analysis. Personal identifiers are anonymized during this process.

**4. SECURITY**
We take all technical measures to protect your data. Data is not sold to third parties and is only shared with payment gateways or cloud service providers where necessary.

**5. ACCOUNT DELETION**
You have the right to delete your account and all associated personal data via app settings at any time.

**6. CONTACT**
Email: privacy@prolab.uz
    """,
    'kaa': """
# QUPIYALIQ SIYASATI

**1. MAǴLIWMATLARDI JIYNAW**
Biz tómendegilerdi jiynaymız:
- F.A.Á;
- Tuwılǵan sáne;
- Aymaq;
- Telefon nomer hám email;
- Siz tapsırǵan test nátiyjeleri.

**2. MAǴLIWMATLARDAN PAYDALANIW**
Maǵlıwmatlar tómendegi maqsetlerde qollanıladı:
- Sizge say kásiplerdi usınıs qılıw (AI arqalı);
- Tólemlerdi ámelge asırıw;
- Xızmet sapasın jaqsılaw hám tallaw.

**3. JASALMA INTELLEKT (AI)**
Sizdiń juwaplarıńız AI algoritmleri tárepinen anıq tallaw ushın isleniwı múmkin. Bunda shaxsıńızdı anıqlawshı maǵlıwmatlar jasırın boladı.

**4. QÁWIPSIZLIK**
Biz sizdiń maǵlıwmatlarıńızdı qorǵaw ushın barlıq sharalardı kóremiz. Maǵlıwmatlar úchinshi táreplerge satılmaydı hám tek tólem sistemaları menen zárúrli jaǵdaylarda almasıladi.

**5. ESAPTI ÓSHIRIW**
Siz qálegen waqıtta qosımsha sazlamaları arqalı óz esabıńızdı hám barlıq jeke maǵlıwmatlardı óshire alasız.

**6. BAYLANIS**
Email: privacy@prolab.uz
    """
  };

  static final Map<String, String> _terms = {
    'uz': """
# FOYDALANISH SHARTLARI

**1. UMUMIY QOIDALAR**
1.1. Ushbu Foydalanish Shartlari siz ("Foydalanuvchi") va "Prolab" mobil ilovasi ("Ilova") o'rtasidagi munosabatlarni tartibga soladi.
1.2. Ilovadan foydalanish orqali siz ushbu shartlarga to'liq rozilik bildirasiz.

**2. XIZMATLAR TAVSIFI**
2.1. Prolab - bu kasbiy yo'naltirish va shaxsiy tahlil platformasi.
2.2. Asosiy xizmatlar: Maxsus psixologik va kasbiy testlar, Sun'iy intellekt (AI) tahlili, universitetlar va kasblar bazasi.

**3. RO'YXATDAN O'TISH**
3.1. To'liq imkoniyatlardan foydalanish uchun ro'yxatdan o'tish talab qilinadi.
3.2. Kiritilgan ma'lumotlarning (F.I.SH, sana, manzil) to'g'riligiga foydalanuvchi javobgardir.

**4. TO'LOVLAR VA QAYTARISH**
4.1. Ayrim xizmatlar pullik bo'lishi mumkin. To'lovlar Click, Payme, Google Play yoki Apple Pay orqali amalga oshiriladi.
4.2. Raqamli xizmat ko'rsatilgach (natija olingach), mablag'lar qaytarilmaydi (tizimdagi texnik xatoliklar bundan mustasno).

**5. INTELLEKTUAL MULK**
5.1. Ilova tarkibi (matnlar, dizayn, logotiplar) mualliflik huquqi bilan himoyalangan. Ularni ruxsatsiz nusxalash taqiqlanadi.

**6. MAS'ULIYATNI CHEKLASH**
6.1. Ilova va AI bergan tavsiyalar faqat maslahat xarakteriga ega.
6.2. Kasb tanlash bo'yicha yakuniy qaror va uning oqibatlari uchun javobgarlik foydalanuvchi zimmasida.

**7. BOG'LANISH**
Texnik yordam: support@prolab.uz
Telegram: @prolab_support
    """,
    'ru': """
# УСЛОВИЯ ИСПОЛЬЗОВАНИЯ

**1. ОБЩИЕ ПОЛОЖЕНИЯ**
1.1. Настоящие Условия использования регулируют отношения между вами («Пользователь») и мобильным приложением «Prolab» («Приложение»).
1.2. Используя Приложение, вы соглашаетесь с настоящими Условиями.

**2. ОПИСАНИЕ УСЛУГ**
2.1. Prolab — платформа для профориентации и личностного анализа.
2.2. Услуги включают: Специальные психологические и профориентационные тесты, анализ ИИ, база данных университетов и профессий.

**3. РЕГИСТРАЦИЯ**
3.1. Для использования всех функций требуется регистрация.
3.2. Вы несете ответственность за достоверность предоставленных данных (ФИО, дата рождения, регион).

**4. ОПЛАТА И ВОЗВРАТ**
4.1. Некоторые услуги являются платными. Оплата производится через Click, Payme, Google Play или Apple Pay.
4.2. Средства за оказанные цифровые услуги (полученные результаты) не возвращаются, за исключением случаев технических сбоев.

**5. ИНТЕЛЛЕКТУАЛЬНАЯ СОБСТВЕННОСТЬ**
5.1. Все материалы Приложения защищены авторским правом. Копирование без разрешения запрещено.

**6. ОТКАЗ ОТ ОТВЕТСТВЕННОСТИ**
6.1. Рекомендации ИИ и тестов носят исключительно консультативный характер.
6.2. Окончательное решение о выборе профессии остается за Пользователем.

**7. КОНТАКТЫ**
Email: support@prolab.uz
Telegram: @prolab_support
    """,
    'en': """
# TERMS OF USE

**1. GENERAL PROVISIONS**
1.1. These Terms of Use govern the relationship between you ("User") and the "Prolab" mobile application ("App").
1.2. By using the App, you agree to these Terms.

**2. SERVICE DESCRIPTION**
2.1. Prolab is a platform for career guidance and personal analysis.
2.2. Services include: Specialized psychological and career guidance tests, AI analysis, database of universities and professions.

**3. REGISTRATION**
3.1. Registration is required to access full features.
3.2. You are responsible for the accuracy of the provided data (Name, DOB, Region).

**4. PAYMENTS AND REFUNDS**
4.1. Some services are paid. Payments are processed via Click, Payme, Google Play, or Apple Pay.
4.2. Refunds are not provided for digital services once delivered, except in cases of technical errors on our end.

**5. INTELLECTUAL PROPERTY**
5.1. All App content is protected by copyright laws. Unauthorized copying is prohibited.

**6. LIMITATION OF LIABILITY**
6.1. The analysis provided by the App and AI is advisory only.
6.2. We are not responsible for career decisions made based on the App's recommendations.

**7. CONTACT**
Email: support@prolab.uz
Telegram: @prolab_support
    """,
    'kaa': """
# PAYDALANIW SHÁRTLERI

**1. ULIWMA REJELER**
1.1. Usı Paydalanıw Shártleri siz ("Paydalanıwshı") hám "Prolab" mobil qosımshası ("Qosımsha") arasındaǵı qatnasıqlardı tártipke saladı.
1.2. Qosımshadan paydalanıw arqalı siz usı shártlerge tolıq razılıq bildiresiz.

**2. XIZMETLER TARIYPI**
2.1. Prolab - kásipke baǵdarlaw hám jeke tallaw ushın platforma.
2.2. Xızmetler: Arnawlı psixologiyalıq hám kásipke baǵdarlaw testleri, Jasama Intellekt (AI) tallawı, universitetler hám kásipler bazası.

**3. DIZIMNEN ÓTIW**
3.1. Barlıq imkaniyatlardan paydalanıw ushın dizimnen ótiw kerek.
3.2. Maǵlıwmatlardıń durıslıǵına siz juwapkarsız.

**4. TÓLEMLER HÁM QAYTARIW**
4.1. Ayırım xızmetler pullı bolıwı múmkin. Tólemler Click, Payme, Google Play yaki Apple Pay arqalı ámelge asırıladı.
4.2. Sanlı xızmetler kórsetilgennen soń (nátiyje alınǵannan keyin), pullar qaytarılmaydı (texnikalıq qátelerden tısqarı).

**5. INTELLEKTUAL MÚLK**
5.1. Qosımsha materialları avtorlıq huquqı menen qorǵalǵan. Ruxsatsız kóshiriw qadaǵan etiledi.

**6. JUWAPKERSHILIKTI SHEKLEW**
6.1. Qosımsha hám AI tárepinen berilgen máslahátler tek usınıs xarakterine iye.
6.2. Kásip tańlaw boyınsha juwmaqlawshı sheshim qabıllaw paydalanıwshınıń óz moynında.

**7. BAYLANIS**
Email: support@prolab.uz
Telegram: @prolab_support
    """
  };
}