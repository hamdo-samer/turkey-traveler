import { randomUUID } from 'node:crypto';
import { PrismaClient } from '@prisma/client';

const db = new PrismaClient();
type Language = 'ar'|'en'|'ru'|'de'|'fa'|'zh'|'es'|'fr';
const langs: Language[] = ['ar','en','ru','de','fa','zh','es','fr'];
const baseTranslations: Record<Language, { description: string; historical: string; tips: string }> = {
  en: { description: 'A landmark in {city}, Türkiye. Opening hours and access rules can change; check the official visitor information before travelling.', historical: 'This site is part of the layered cultural history of {city} and the wider Anatolian region.', tips: 'Check opening times before you go, dress respectfully at active religious sites, and keep your belongings secure in busy areas.' },
  ar: { description: 'معلم بارز في {city} بتركيا. قد تتغير ساعات الزيارة وقواعد الدخول؛ تحقق من المعلومات الرسمية قبل الذهاب.', historical: 'يعكس هذا الموقع طبقات التاريخ الثقافي لمدينة {city} ومنطقة الأناضول.', tips: 'تحقق من ساعات الزيارة، وارتدِ ملابس مناسبة في المواقع الدينية، وانتبه لمقتنياتك في الأماكن المزدحمة.' },
  ru: { description: 'Достопримечательность в городе {city}, Турция. Часы работы и правила посещения могут меняться; перед поездкой проверьте официальную информацию.', historical: 'Это место отражает многослойную культурную историю города {city} и Анатолии.', tips: 'Проверьте часы работы, соблюдайте дресс-код в действующих религиозных местах и следите за вещами в людных местах.' },
  de: { description: 'Eine Sehenswürdigkeit in {city}, Türkiye. Öffnungszeiten und Zugangsregeln können sich ändern; prüfen Sie vor dem Besuch die offiziellen Hinweise.', historical: 'Der Ort ist Teil der vielschichtigen Kulturgeschichte von {city} und Anatolien.', tips: 'Prüfen Sie die Öffnungszeiten, kleiden Sie sich an aktiven religiösen Orten angemessen und achten Sie in Menschenmengen auf Ihre Wertsachen.' },
  fa: { description: 'یکی از دیدنی‌های {city} در ترکیه. ساعت بازدید و قوانین ورود ممکن است تغییر کند؛ پیش از سفر اطلاعات رسمی را بررسی کنید.', historical: 'این مکان بخشی از تاریخ فرهنگی چندلایهٔ {city} و آناتولی است.', tips: 'ساعت بازدید را بررسی کنید، در مکان‌های مذهبی فعال پوشش مناسب داشته باشید و در شلوغی مراقب وسایل خود باشید.' },
  zh: { description: '土耳其{city}的一处地标。开放时间和入场规定可能变化，出行前请查看官方访客信息。', historical: '这里体现了{city}及安纳托利亚地区层叠交织的文化历史。', tips: '请先确认开放时间；参观仍在使用的宗教场所时注意着装，并在人多处看管好随身物品。' },
  es: { description: 'Un lugar emblemático de {city}, Türkiye. Los horarios y las normas de acceso pueden cambiar; consulte la información oficial antes de ir.', historical: 'Este lugar forma parte de la historia cultural de {city} y de Anatolia.', tips: 'Compruebe los horarios, vista con respeto en los lugares religiosos activos y vigile sus pertenencias en zonas concurridas.' },
  fr: { description: 'Un site remarquable de {city}, en Türkiye. Les horaires et conditions d’accès peuvent changer ; consultez les informations officielles avant votre visite.', historical: 'Ce site s’inscrit dans l’histoire culturelle plurielle de {city} et de l’Anatolie.', tips: 'Vérifiez les horaires, adoptez une tenue respectueuse dans les lieux de culte actifs et gardez vos effets personnels près de vous dans les endroits bondés.' },
};
const cityNames: Record<string, Record<Language,string>> = {
  Istanbul:{en:'Istanbul',ar:'إسطنبول',ru:'Стамбул',de:'Istanbul',fa:'استانبول',zh:'伊斯坦布尔',es:'Estambul',fr:'Istanbul'},
  Antalya:{en:'Antalya',ar:'أنطاليا',ru:'Анталья',de:'Antalya',fa:'آنتالیا',zh:'安塔利亚',es:'Antalya',fr:'Antalya'},
  Cappadocia:{en:'Cappadocia',ar:'كابادوكيا',ru:'Каппадокия',de:'Kappadokien',fa:'کاپادوکیه',zh:'卡帕多奇亚',es:'Capadocia',fr:'Cappadoce'},
  Trabzon:{en:'Trabzon',ar:'طرابزون',ru:'Трабзон',de:'Trabzon',fa:'ترابزون',zh:'特拉布宗',es:'Trabzon',fr:'Trabzon'},
};
const sites = [
  ['hagia-sophia','landmark','Istanbul',41.0086,28.9802,4,{en:'Hagia Sophia',ar:'آيا صوفيا',ru:'Собор Святой Софии',de:'Hagia Sophia',fa:'ایاصوفیه',zh:'圣索菲亚大教堂',es:'Santa Sofía',fr:'Sainte-Sophie'}],
  ['blue-mosque','landmark','Istanbul',41.0054,28.9768,3,{en:'Blue Mosque',ar:'الجامع الأزرق',ru:'Голубая мечеть',de:'Blaue Moschee',fa:'مسجد آبی',zh:'蓝色清真寺',es:'Mezquita Azul',fr:'Mosquée bleue'}],
  ['topkapi-palace','landmark','Istanbul',41.0115,28.9833,4,{en:'Topkapi Palace',ar:'قصر طوب قابي',ru:'Дворец Топкапы',de:'Topkapı-Palast',fa:'کاخ توپکاپی',zh:'托普卡帕宫',es:'Palacio de Topkapi',fr:'Palais de Topkapi'}],
  ['galata-tower','landmark','Istanbul',41.0256,28.9741,3,{en:'Galata Tower',ar:'برج غلطة',ru:'Галатская башня',de:'Galataturm',fa:'برج گالاتا',zh:'加拉塔塔',es:'Torre de Gálata',fr:'Tour de Galata'}],
  ['basilica-cistern','landmark','Istanbul',41.0084,28.9779,3,{en:'Basilica Cistern',ar:'صهريج البازيليك',ru:'Цистерна Базилика',de:'Versunkener Palast',fa:'آب‌انبار باسیلیکا',zh:'地下水宫',es:'Cisterna Basílica',fr:'Citerne Basilique'}],
  ['grand-bazaar','landmark','Istanbul',41.0106,28.9680,2,{en:'Grand Bazaar',ar:'البازار الكبير',ru:'Большой базар',de:'Großer Basar',fa:'بازار بزرگ',zh:'大巴扎',es:'Gran Bazar',fr:'Grand Bazar'}],
  ['dolmabahce-palace','landmark','Istanbul',41.0392,29.0001,4,{en:'Dolmabahce Palace',ar:'قصر دولمة بهجة',ru:'Дворец Долмабахче',de:'Dolmabahçe-Palast',fa:'کاخ دولما باغچه',zh:'多尔玛巴赫切宫',es:'Palacio de Dolmabahçe',fr:'Palais de Dolmabahçe'}],
  ['hadrians-gate','landmark','Antalya',36.8869,30.7060,2,{en:'Hadrian’s Gate',ar:'بوابة هادريان',ru:'Ворота Адриана',de:'Hadrianstor',fa:'دروازهٔ هادریان',zh:'哈德良门',es:'Puerta de Adriano',fr:'Porte d’Hadrien'}],
  ['aspendos-theatre','landmark','Antalya',36.9388,31.1741,3,{en:'Aspendos Theatre',ar:'مسرح أسبندوس',ru:'Театр Аспендоса',de:'Theater von Aspendos',fa:'تئاتر آسپندوس',zh:'阿斯潘多斯剧场',es:'Teatro de Aspendos',fr:'Théâtre d’Aspendos'}],
  ['duden-waterfalls','landmark','Antalya',36.8841,30.7242,1,{en:'Düden Waterfalls',ar:'شلالات دودن',ru:'Водопады Дюден',de:'Düden-Wasserfälle',fa:'آبشارهای دودن',zh:'杜登瀑布',es:'Cascadas Düden',fr:'Chutes de Düden'}],
  ['goreme-open-air-museum','landmark','Cappadocia',38.6404,34.8453,3,{en:'Göreme Open-Air Museum',ar:'متحف غوريمه المفتوح',ru:'Музей под открытым небом Гёреме',de:'Freilichtmuseum Göreme',fa:'موزهٔ فضای باز گورمه',zh:'格雷梅露天博物馆',es:'Museo al aire libre de Göreme',fr:'Musée en plein air de Göreme'}],
  ['uchisar-castle','landmark','Cappadocia',38.6308,34.8058,2,{en:'Uçhisar Castle',ar:'قلعة أوشيسار',ru:'Крепость Учхисар',de:'Burg Uçhisar',fa:'قلعهٔ اوچ‌حصار',zh:'乌奇希萨尔城堡',es:'Castillo de Uçhisar',fr:'Château d’Uçhisar'}],
  ['derinkuyu-underground-city','landmark','Cappadocia',38.3755,34.7340,2,{en:'Derinkuyu Underground City',ar:'مدينة ديرينكويو تحت الأرض',ru:'Подземный город Деринкую',de:'Unterirdische Stadt Derinkuyu',fa:'شهر زیرزمینی درینکویو',zh:'代林库尤地下城',es:'Ciudad subterránea de Derinkuyu',fr:'Ville souterraine de Derinkuyu'}],
  ['sumela-monastery','landmark','Trabzon',40.6900,39.6586,3,{en:'Sumela Monastery',ar:'دير سوميلا',ru:'Монастырь Сумела',de:'Sumela-Kloster',fa:'صومعهٔ سوملا',zh:'苏美拉修道院',es:'Monasterio de Sumela',fr:'Monastère de Sumela'}],
  ['ataturk-mansion','landmark','Trabzon',41.0010,39.6998,2,{en:'Atatürk Mansion',ar:'قصر أتاتورك',ru:'Особняк Ататюрка',de:'Atatürk-Pavillon',fa:'عمارت آتاتورک',zh:'阿塔图尔克故居',es:'Mansión de Atatürk',fr:'Pavillon Atatürk'}],
] as const;

const missions = [
  ['US','United States','Ankara','1480 Sokak No. 1, Çukurambar, Çankaya, Ankara','+90 312 294 0000',{official:'https://travel.state.gov/en/international-travel/travel-advisories/turkey.html'}],
  ['GB','United Kingdom','Istanbul','Meşrutiyet Caddesi No 42, Tepebaşı, Beyoğlu, Istanbul','+90 212 334 6400',{official:'https://www.gov.uk/world/organisations/british-consulate-general-istanbul'}],
  ['DE','Germany','Ankara','Atatürk Bulvarı Nr 114, 06680 Kavaklıdere, Ankara','+90 312 455 5100',{official:'https://tuerkei.diplo.de/tr-de/vertretungen/botschaft/1513984-1513984'}],
  ['RU','Russia','Istanbul','İstiklal Caddesi 219-225a, Beyoğlu, Istanbul','+90 212 292 5101',{official:'https://www.kdmid.ru/docs/turkey/russian-consular-offices/'}],
  ['FR','France','Ankara','Paris Caddesi No 70, Kavaklıdere, Ankara','+90 312 455 4545',{official:'https://lannuaire.service-public.gouv.fr/ambassades/eedb188a-ba70-4ec9-8b15-c02d06ab74fb'}],
  ['SA','Saudi Arabia','Ankara','Turan Emeksiz Sokak No 6, Gaziosmanpaşa, Ankara','+90 312 468 5540',{official:'https://tr.saudiembassy.sa/ar/Pages/default.aspx'}],
  ['IR','Iran','Istanbul','Ankara Caddesi No 1, Cağaloğlu, Istanbul','+90 212 513 8230',{official:'https://cd.mfa.gov.tr/mission/MissionDetail?CountryId=150042'}],
  ['CN','China','Istanbul','Tarabya Mahallesi, Ahi Çelebi Caddesi, Çoban Çeşme Sokak No 4, Sarıyer, Istanbul','+90 212 299 2188',{official:'https://www.mfa.gov.cn/eng/zwjg/zglsg/2491_665346/202407/t20240709_11450799.html'}],
] as const;

function deterministicId(key: string) {
  const hex = Buffer.from(key.padEnd(32,'0').slice(0,32)).toString('hex').slice(0,32);
  return `${hex.slice(0,8)}-${hex.slice(8,12)}-4${hex.slice(13,16)}-a${hex.slice(17,20)}-${hex.slice(20,32)}`;
}
async function main() {
  for (const site of sites) {
    const [slug, category, city, lat, lng, priceLevel, titles] = site;
    const id = deterministicId(slug);
    await db.$executeRaw`INSERT INTO places (id,category,city,location,rating,price_level,images_urls)
      VALUES (${id}::uuid,${category},${city},ST_SetSRID(ST_MakePoint(${lng},${lat}),4326)::geography,${4.5}::numeric,${priceLevel},ARRAY[]::text[])
      ON CONFLICT (id) DO UPDATE SET city=EXCLUDED.city,location=EXCLUDED.location,price_level=EXCLUDED.price_level`;
    for (const languageCode of langs) {
      const cityName = cityNames[city][languageCode];
      const base = baseTranslations[languageCode];
      await db.placeTranslation.upsert({ where: { placeId_languageCode: { placeId: id, languageCode } },
        create: { placeId: id, languageCode, title: titles[languageCode], description: base.description.replaceAll('{city}',cityName),
          historicalInfo: base.historical.replaceAll('{city}',cityName), visitingTips: base.tips },
        update: { title: titles[languageCode], description: base.description.replaceAll('{city}',cityName),
          historicalInfo: base.historical.replaceAll('{city}',cityName), visitingTips: base.tips } });
    }
  }
  for (const [code,name,city,address,phone,numbers] of missions) {
    await db.emergencyContact.deleteMany({ where: { countryCode: code, city } });
    await db.emergencyContact.create({ data: { countryCode: code, countryName: name, city, address, phone,
      emergencyNumbers: { police: '155', ambulance: '112', generalEmergency: '112', missionPhone: phone, source: numbers.official } } });
  }
  console.log(`Seeded ${sites.length} landmarks with ${langs.length} translations each and ${missions.length} mission contacts.`);
}
main().catch(error => { console.error(error); process.exitCode = 1; }).finally(() => db.$disconnect());
