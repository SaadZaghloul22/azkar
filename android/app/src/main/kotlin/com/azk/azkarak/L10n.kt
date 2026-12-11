package com.azk.azkarak

import android.content.Context
import org.json.JSONObject
import java.util.Locale

/**
 * Texts shown by the native parts (floating window, widget, background notifications) in the
 * language chosen in the app. The Flutter side saves it as "flutter.app_lang".
 */
object L10n {
    private val codes = setOf("ar", "en", "ur", "id", "tr", "fr")

    fun lang(context: Context): String {
        val saved = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.app_lang", null)
        if (saved != null && saved in codes) return saved
        val sys = Locale.getDefault().language.let { if (it == "in") "id" else it }
        return if (sys in codes) sys else "ar"
    }

    fun t(context: Context, key: String): String {
        val l = lang(context)
        return texts[key]?.get(l) ?: texts[key]?.get("en") ?: key
    }

    @Volatile private var content: JSONObject? = null

    /** Translated title of a bundled zekr (null in Arabic or when not translated). */
    fun zekrTitle(context: Context, id: Int): String? {
        val l = lang(context)
        if (l == "ar") return null
        return try {
            val c = content ?: JSONObject(
                context.assets.open("flutter_assets/assets/data/azkar_i18n.json")
                    .bufferedReader(Charsets.UTF_8).use { it.readText() }
            ).also { content = it }
            c.getJSONObject("items").optJSONObject(id.toString())?.optJSONObject(l)?.optString("t")
                ?.takeIf { it.isNotEmpty() }
        } catch (_: Exception) {
            null
        }
    }

    private val texts: Map<String, Map<String, String>> = mapOf(
        "close" to mapOf("ar" to "إغلاق", "en" to "Close", "ur" to "بند کریں", "id" to "Tutup", "tr" to "Kapat", "fr" to "Fermer"),
        "open_app" to mapOf("ar" to "فتح التطبيق", "en" to "Open app", "ur" to "ایپ کھولیں", "id" to "Buka aplikasi", "tr" to "Uygulamayı aç", "fr" to "Ouvrir l'appli"),
        "auto_channel" to mapOf("ar" to "الأذكار التلقائية", "en" to "Auto azkar", "ur" to "خودکار اذکار", "id" to "Dzikir otomatis", "tr" to "Otomatik zikirler", "fr" to "Adhkar automatiques"),
        "auto_channel_desc" to mapOf("ar" to "ذكر يصلك كل فترة", "en" to "A zekr that reaches you every so often", "ur" to "وقفے وقفے سے آپ تک پہنچنے والا ذکر", "id" to "Dzikir yang datang secara berkala", "tr" to "Belli aralıklarla gelen bir zikir", "fr" to "Un dhikr qui vous parvient régulièrement"),
        "enable_floating" to mapOf("ar" to "تفعيل النافذة العائمة", "en" to "Enable floating window", "ur" to "تیرتی ونڈو فعال کریں", "id" to "Aktifkan jendela mengambang", "tr" to "Kayan pencereyi etkinleştir", "fr" to "Activer la fenêtre flottante"),
        "widget_today" to mapOf("ar" to "ذكر اليوم", "en" to "Zekr of the day", "ur" to "آج کا ذکر", "id" to "Dzikir hari ini", "tr" to "Günün zikri", "fr" to "Dhikr du jour"),
        "widget_random" to mapOf("ar" to "ذكر عشوائي", "en" to "Random zekr", "ur" to "بے ترتیب ذکر", "id" to "Dzikir acak", "tr" to "Rastgele zikir", "fr" to "Dhikr aléatoire"),
        "widget_next" to mapOf("ar" to "↻ ذكر آخر", "en" to "↻ Another", "ur" to "↻ دوسرا ذکر", "id" to "↻ Dzikir lain", "tr" to "↻ Başka zikir", "fr" to "↻ Un autre"),
        "svc_channel" to mapOf("ar" to "تشغيل الأذكار التلقائية", "en" to "Auto azkar running", "ur" to "خودکار اذکار جاری ہیں", "id" to "Dzikir otomatis berjalan", "tr" to "Otomatik zikirler çalışıyor", "fr" to "Adhkar automatiques en cours"),
        "svc_channel_desc" to mapOf("ar" to "إشعار ثابت يبقي الأذكار التلقائية تعمل", "en" to "A persistent notification that keeps auto azkar running", "ur" to "مستقل اطلاع جو خودکار اذکار کو جاری رکھتی ہے", "id" to "Notifikasi tetap agar dzikir otomatis tetap berjalan", "tr" to "Otomatik zikirleri çalışır tutan kalıcı bildirim", "fr" to "Notification permanente qui maintient les adhkar automatiques"),
        "svc_title" to mapOf("ar" to "الأذكار التلقائية تعمل", "en" to "Auto azkar is on", "ur" to "خودکار اذکار فعال ہیں", "id" to "Dzikir otomatis aktif", "tr" to "Otomatik zikirler açık", "fr" to "Adhkar automatiques activés"),
        "svc_text" to mapOf("ar" to "سيظهر لك ذكر كل فترة بإذن الله", "en" to "A zekr will appear every so often, by Allah's will", "ur" to "ان شاء اللہ وقفے وقفے سے ایک ذکر ظاہر ہوگا", "id" to "Dzikir akan muncul secara berkala, insya Allah", "tr" to "İnşallah belli aralıklarla bir zikir görünecek", "fr" to "Un dhikr apparaîtra régulièrement, si Allah le veut"),
        "stop" to mapOf("ar" to "إيقاف", "en" to "Stop", "ur" to "روکیں", "id" to "Hentikan", "tr" to "Durdur", "fr" to "Arrêter"),
        "my_azkar" to mapOf("ar" to "من أذكاري", "en" to "From my azkar", "ur" to "میرے اذکار سے", "id" to "Dari dzikir saya", "tr" to "Zikirlerimden", "fr" to "De mes adhkar"),
        "upd_channel" to mapOf("ar" to "تحديثات التطبيق", "en" to "App updates", "ur" to "ایپ اپڈیٹس", "id" to "Pembaruan aplikasi", "tr" to "Uygulama güncellemeleri", "fr" to "Mises à jour"),
        "upd_channel_desc" to mapOf("ar" to "إشعار عند توفر إصدار جديد من التطبيق", "en" to "Notifies you when a new version is available", "ur" to "نیا ورژن دستیاب ہونے پر اطلاع", "id" to "Pemberitahuan saat versi baru tersedia", "tr" to "Yeni sürüm çıktığında bildirir", "fr" to "Vous avertit quand une nouvelle version est disponible"),
        "upd_title" to mapOf("ar" to "تحديث جديد لأذكار المسلم", "en" to "Muslim Azkar update", "ur" to "اذکار المسلم کا نیا اپڈیٹ", "id" to "Pembaruan Dzikir Muslim", "tr" to "Müslüman Zikirleri güncellemesi", "fr" to "Mise à jour d'Adhkar du Musulman"),
        "upd_text" to mapOf("ar" to "اضغط لتحديث التطبيق والحصول على أحدث المميزات", "en" to "Tap to update and get the latest features", "ur" to "تازہ ترین خصوصیات کے لیے اپڈیٹ کرنے کو دبائیں", "id" to "Ketuk untuk memperbarui dan dapatkan fitur terbaru", "tr" to "Güncellemek ve en yeni özellikleri almak için dokunun", "fr" to "Touchez pour mettre à jour et profiter des nouveautés"),
    )
}
