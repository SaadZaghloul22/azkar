"""Builds assets/data/azkar_i18n.json from the per-category translation files."""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
LANGS = ['en', 'ur', 'id', 'tr', 'fr']
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..') + '/'

C = {}
for m in ['c_morning', 'c_evening', 'c_sleep', 'c_home', 'c_duas']:
    for k, v in __import__(m).C.items():
        assert k not in C, k
        C[k] = v

CATS = {
    'morning': ('Morning azkar', 'صبح کے اذکار', 'Dzikir pagi', 'Sabah zikirleri', 'Adhkar du matin'),
    'evening': ('Evening azkar', 'شام کے اذکار', 'Dzikir petang', 'Akşam zikirleri', 'Adhkar du soir'),
    'sleep': ('Sleep azkar', 'سونے کے اذکار', 'Dzikir sebelum tidur', 'Uyku zikirleri', 'Adhkar du coucher'),
    'wakeup': ('Waking up', 'جاگنے کے اذکار', 'Dzikir bangun tidur', 'Uyanınca okunanlar', 'Adhkar du réveil'),
    'after_prayer': ('After prayer', 'نماز کے بعد کے اذکار', 'Dzikir setelah salat', 'Namazdan sonra', 'Après la prière'),
    'home': ('At home', 'گھر کے اذکار', 'Dzikir di rumah', 'Ev zikirleri', 'À la maison'),
    'food': ('Eating', 'کھانے کے اذکار', 'Dzikir makan', 'Yemek zikirleri', 'Le repas'),
    'travel': ('Travel', 'سفر کے اذکار', 'Dzikir safar', 'Yolculuk zikirleri', 'Le voyage'),
    'quran_duas': ('Quranic supplications', 'قرآنی دعائیں', 'Doa-doa Al-Qur\'an', 'Kur\'an\'dan dualar', 'Invocations coraniques'),
    'sunnah_duas': ('Prophetic supplications', 'مسنون دعائیں', 'Doa-doa Nabi', 'Peygamber\'in duaları', 'Invocations prophétiques'),
    'tasbih': ('Tasbih and istighfar', 'تسبیح اور استغفار', 'Tasbih dan istighfar', 'Tesbih ve istiğfar', 'Tasbih et istighfar'),
}

# ---- sources
NAMES = {
    'الحاكم': ('al-Hakim', 'حاکم', 'al-Hakim', 'Hâkim', 'al-Hakim'),
    'النسائي في السنن الكبرى': ("an-Nasa'i in al-Sunan al-Kubra", 'نسائی (السنن الکبریٰ)', "an-Nasa'i dalam as-Sunan al-Kubra", "Nesâî (es-Sünenü'l-Kübrâ)", "an-Nasa'i dans as-Sounan al-Koubra"),
    'النسائي': ("an-Nasa'i", 'نسائی', "an-Nasa'i", 'Nesâî', "an-Nasa'i"),
    'أبو داود': ('Abu Dawud', 'ابو داود', 'Abu Dawud', 'Ebû Dâvûd', 'Abou Dawoud'),
    'الترمذي': ('at-Tirmidhi', 'ترمذی', 'at-Tirmidzi', 'Tirmizî', 'at-Tirmidhi'),
    'مسلم': ('Muslim', 'مسلم', 'Muslim', 'Müslim', 'Mouslim'),
    'البخاري': ('al-Bukhari', 'بخاری', 'al-Bukhari', 'Buhârî', 'al-Boukhari'),
    'أحمد': ('Ahmad', 'احمد', 'Ahmad', 'Ahmed', 'Ahmad'),
    'ابن ماجه': ('Ibn Majah', 'ابن ماجہ', 'Ibnu Majah', 'İbn Mâce', 'Ibn Majah'),
}
SURAH = {  # Arabic name -> number
    'البقرة': 2, 'آل عمران': 3, 'الأعراف': 7, 'إبراهيم': 14, 'طه': 20, 'الأنبياء': 21,
    'الفرقان': 25, 'النمل': 27, 'الإسراء': 17,
}
SURAH_TR = {2: 'Bakara', 3: 'Âl-i İmrân', 7: "A'râf", 14: 'İbrâhîm', 20: 'Tâhâ', 21: 'Enbiyâ',
            25: 'Furkân', 27: 'Neml', 17: 'İsrâ'}
SURAH_UR = {2: 'البقرہ', 3: 'آل عمران', 7: 'الاعراف', 14: 'ابراہیم', 20: 'طٰہٰ', 21: 'الانبیاء',
            25: 'الفرقان', 27: 'النمل', 17: 'الاسراء'}
latin_src = open(ROOT + 'lib/l10n/content.dart').read()
LATIN = re.findall(r"'((?:[^'\\]|\\.)*)'", latin_src[latin_src.index('const surahLatin'):])
LATIN = [x.replace("\\'", "'") for x in LATIN]
assert len(LATIN) == 114

AR_DIGITS = str.maketrans('٠١٢٣٤٥٦٧٨٩', '0123456789')


def join(items, lang):
    if len(items) == 1:
        return items[0]
    sep, last = {'en': (', ', ' and '), 'ur': ('، ', ' اور '), 'id': (', ', ' dan '),
                 'tr': (', ', ' ve '), 'fr': (', ', ' et ')}[lang]
    return sep.join(items[:-1]) + last + items[-1]


def source(ar):
    out = {}
    s = ar.translate(AR_DIGITS)
    m = re.match(r'^سورة (.+?): ([\d\-]+)( — والفضل رواه الترمذي)?$', s)
    if m:
        n = SURAH[m.group(1)]
        v = m.group(2).replace('-', '–')
        extra = bool(m.group(3))
        out['en'] = f'Quran, {LATIN[n-1]} {n}:{v}' + (' — the virtue: narrated by at-Tirmidhi' if extra else '')
        out['ur'] = f'سورۃ {SURAH_UR[n]}: {v}' + (' — فضیلت: ترمذی نے روایت کی' if extra else '')
        out['id'] = f'QS. {LATIN[n-1]}: {v}' + (' — keutamaannya: HR. at-Tirmidzi' if extra else '')
        out['tr'] = f'{SURAH_TR[n]} Suresi, {v}' + (' — fazileti: Tirmizî rivayet etmiştir' if extra else '')
        out['fr'] = f'Coran, sourate {LATIN[n-1]}, {v}' + (' — le mérite : rapporté par at-Tirmidhi' if extra else '')
        return out
    assert s.startswith('رواه '), ar
    body = s[5:]
    albani = body.endswith('، وصححه الألباني')
    body = body.replace('، وصححه الألباني', '')
    mawquf = 'موقوفًا على أبي الدرداء رضي الله عنه' in body
    body = body.replace(' موقوفًا على أبي الدرداء رضي الله عنه', '')
    # split on " و" before a known name
    parts = []
    rest = body
    while rest:
        for name in sorted(NAMES, key=len, reverse=True):
            if rest.startswith(name):
                parts.append(name)
                rest = rest[len(name):]
                if rest.startswith(' و'):
                    rest = rest[2:]
                break
        else:
            raise ValueError('cannot parse source: ' + ar + ' | ' + rest)
    for i, lang in enumerate(LANGS):
        names = [NAMES[p][i] for p in parts]
        lst = join(names, lang)
        if lang == 'en':
            t = 'Narrated by ' + lst + (" as a saying of Abu ad-Darda' (may Allah be pleased with him)" if mawquf else '') + ('; graded sahih by al-Albani' if albani else '')
        elif lang == 'ur':
            t = lst + ' نے روایت کیا' + ('، ابو الدرداء رضی اللہ عنہ کے قول کے طور پر' if mawquf else '') + ('، البانی نے صحیح کہا' if albani else '')
        elif lang == 'id':
            t = 'HR. ' + lst + (", mauquf pada Abu ad-Darda' radhiyallahu 'anhu" if mawquf else '') + (', disahihkan al-Albani' if albani else '')
        elif lang == 'tr':
            t = lst + (", Ebu'd-Derdâ'nın (r.a.) sözü olarak" if mawquf else '') + ' rivayet etmiştir' + ('; Elbânî sahih demiştir' if albani else '')
        else:
            t = 'Rapporté par ' + lst + (" comme parole d'Abou ad-Darda' (qu'Allah l'agrée)" if mawquf else '') + ('; authentifié par al-Albani' if albani else '')
        out[lang] = t
    return out


SAW = {'en': '(peace be upon him)', 'fr': '(paix et bénédictions sur lui)', 'tr': '(s.a.v.)'}


def fix_saw(text, lang, title=False):
    if text is None or lang not in SAW or 'ﷺ' not in text:
        return text
    if title:
        return text.replace(' ﷺ', '').replace('ﷺ', '')
    return text.replace('ﷺ', SAW[lang])


def main():
    data = json.load(open(ROOT + 'assets/data/azkar.json'))
    items = {}
    errors = []
    for ci, c in enumerate(data['categories']):
        for i, z in enumerate(c['items']):
            zid = (ci + 1) * 1000 + i + 1
            e = C.get(zid)
            if e is None:
                errors.append(f'missing {zid} {z["title"]}')
                continue
            base = e
            if 'same' in e:
                base = C[e['same']]
                # a copy must have identical Arabic text
                src_ci, src_i = divmod(e['same'], 1000)
                src_z = data['categories'][src_ci - 1]['items'][src_i - 1]
                if src_z['content'] != z['content']:
                    errors.append(f'{zid} same-as {e["same"]} but text differs')
            has_v = bool(z.get('virtue'))
            out = {}
            tl = base.get('tl')
            if tl:
                out['tl'] = tl
            src = source(z['source']) if z.get('source') else {}
            for lang in LANGS:
                t, m, v = base[lang]
                if 'title' in e:
                    t = e['title'][lang]
                if 'virtue' in e:
                    v = e['virtue'][lang]
                if has_v and not v:
                    errors.append(f'{zid} {lang}: virtue missing')
                if not has_v and v:
                    errors.append(f'{zid} {lang}: virtue given but none in Arabic')
                rec = {'t': fix_saw(t, lang, title=True), 'm': fix_saw(m, lang)}
                if has_v:
                    rec['v'] = fix_saw(v, lang)
                if lang in src:
                    rec['s'] = src[lang]
                for k2, val in rec.items():
                    if not val or not val.strip():
                        errors.append(f'{zid} {lang} empty {k2}')
                    if lang != 'ur' and re.search('[؀-ۿ]', val.replace('ﷺ', '')):
                        errors.append(f'{zid} {lang} arabic script in {k2}: {val[:40]}')
                out[lang] = rec
            items[str(zid)] = out
    extra = set(C) - {int(k) for k in items} - {k for k in C if 'same' in C[k]}
    extra = {k for k in extra if not any(isinstance(v, dict) and v.get('same') == k for v in C.values())} - set(int(k) for k in items)
    if errors:
        print('\n'.join(errors))
        sys.exit(1)
    cats = {k: dict(zip(LANGS, v)) for k, v in CATS.items()}
    keys = [c['id'] for c in data['categories']]
    assert set(keys) == set(cats), (keys, list(cats))
    out = {'version': 1, 'cats': cats, 'items': items}
    json.dump(out, open(ROOT + 'assets/data/azkar_i18n.json', 'w'), ensure_ascii=False, separators=(',', ':'))
    print('items', len(items), 'bytes', len(json.dumps(out, ensure_ascii=False).encode()))


if __name__ == '__main__':
    main()
