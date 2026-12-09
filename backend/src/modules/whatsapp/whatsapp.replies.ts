import type { ReplyLanguage } from './whatsapp.intents.js';

/**
 * Every fixed WhatsApp reply in the three languages a farmer may write in.
 * The reply language follows the message (see detectLanguage), so a Roman
 * Urdu question gets a Roman Urdu answer.
 */
const REPLIES = {
  help: {
    en:
      'Chawli Smart Farms on WhatsApp:\n' +
      '• Ask: "how much feed today?", "bank transactions today?", "milk this week?", "how many goats?", "expenses this month?", "cash and bank balance?", "my tasks?"\n' +
      '• Record: "2 goats sold for 90,000" — a draft is made and saved only after approval in the app.\n' +
      '• Photo: send a picture with a caption such as "G-12" (goat tag), a land name, or "receipt" to file it in that folder.\n' +
      '• Voice notes work too (when voice is turned on).',
    roman:
      'Chawli Smart Farms WhatsApp par:\n' +
      '• Poochain: "aaj kitna chara laga?", "aaj bank se kitni transactions hui?", "is hafte kitna doodh?", "kitni bakriyan hain?", "is mahine kitna kharcha?", "cash aur bank balance kya hai?", "mere kaam kitne hain?"\n' +
      '• Record: "2 bakriyan 90 hazar me bechi" — draft banega, app mein approve karne ke baad hi save hoga.\n' +
      '• Tasveer: caption ke saath bhejain, jaise "G-12" (bakri ka tag), zameen ka naam, ya "raseed" — usi folder mein save hogi.\n' +
      '• Voice note bhi chalta hai (jab voice on ho).',
    ur:
      'چاولی سمارٹ فارمز واٹس ایپ پر:\n' +
      '• پوچھیں: "آج کتنا چارہ لگا؟"، "آج بینک سے کتنی ٹرانزیکشن ہوئی؟"، "اس ہفتے کتنا دودھ؟"، "کتنی بکریاں ہیں؟"، "اس مہینے کتنا خرچ؟"\n' +
      '• ریکارڈ: "2 بکریاں 90 ہزار میں بیچیں" — ڈرافٹ بنے گا، ایپ میں منظوری کے بعد ہی محفوظ ہوگا۔\n' +
      '• تصویر: کیپشن کے ساتھ بھیجیں، جیسے "G-12" یا زمین کا نام یا "رسید" — اسی فولڈر میں محفوظ ہوگی۔\n' +
      '• وائس نوٹ بھی چلتا ہے (جب وائس آن ہو)۔',
  },
  linked: { en: 'Linked. Send HELP to see what you can do.', roman: 'Link ho gaya. HELP bhej kar dekhain kya kar sakte hain.', ur: 'لنک ہو گیا۔ HELP بھیج کر دیکھیں کیا کر سکتے ہیں۔' },
  badCode: {
    en: 'That code is not valid or has expired. Get a new code in the app (Settings → WhatsApp).',
    roman: 'Yeh code ghalat hai ya purana ho gaya. App mein naya code lain (Settings → WhatsApp).',
    ur: 'یہ کوڈ غلط ہے یا پرانا ہو گیا۔ ایپ میں نیا کوڈ لیں (Settings → WhatsApp)۔',
  },
  notLinked: {
    en: 'This number is not linked to an account. Open the app, go to Settings → WhatsApp, and follow the steps.',
    roman: 'Yeh number kisi account se link nahi. App kholain, Settings → WhatsApp mein steps follow karain.',
    ur: 'یہ نمبر کسی اکاؤنٹ سے لنک نہیں۔ ایپ کھولیں، Settings → WhatsApp میں ہدایات پر عمل کریں۔',
  },
  unsupported: {
    en: 'This kind of message is not supported. Send text, a voice note, or a photo.',
    roman: 'Is qisam ka message nahi chalta. Text, voice note ya tasveer bhejain.',
    ur: 'اس قسم کا پیغام نہیں چلتا۔ ٹیکسٹ، وائس نوٹ یا تصویر بھیجیں۔',
  },
  voiceOff: {
    en: 'Voice notes are not turned on yet. Please type your message.',
    roman: 'Voice note abhi on nahi. Meharbani karke likh kar bhejain.',
    ur: 'وائس نوٹ ابھی آن نہیں۔ براہ کرم لکھ کر بھیجیں۔',
  },
  voiceFailed: {
    en: 'Sorry, I could not understand the voice note. Please try again or type it.',
    roman: 'Maazrat, voice note samajh nahi aaya. Dobara bhejain ya likh dain.',
    ur: 'معذرت، وائس نوٹ سمجھ نہیں آیا۔ دوبارہ بھیجیں یا لکھ دیں۔',
  },
  heard: { en: '🎤 Heard: "{text}"', roman: '🎤 Suna: "{text}"', ur: '🎤 سنا: "{text}"' },
  blockedDestructive: {
    en: 'For safety, deleting or reversing records is not done over WhatsApp. Please do it in the app, where it asks you to confirm.',
    roman: 'Hifazat ke liye record delete ya reverse WhatsApp se nahi hota. Yeh app mein karain, wahan tasdeeq poochi jati hai.',
    ur: 'حفاظت کے لیے ریکارڈ ڈیلیٹ یا ریورس واٹس ایپ سے نہیں ہوتا۔ یہ ایپ میں کریں، وہاں تصدیق پوچھی جاتی ہے۔',
  },
  blockedTransfer: {
    en: 'For safety, money is never sent or transferred from WhatsApp. To record a transfer, do it in the app and confirm it there.',
    roman: 'Hifazat ke liye WhatsApp se paise nahi bheje jate. Transfer app mein darj karain aur wahan tasdeeq karain.',
    ur: 'حفاظت کے لیے واٹس ایپ سے پیسے نہیں بھیجے جاتے۔ ٹرانسفر ایپ میں درج کریں اور وہاں تصدیق کریں۔',
  },
  noPermission: {
    en: 'Your role in this farm cannot see this information.',
    roman: 'Is farm mein aap ka role yeh maloomat nahi dekh sakta.',
    ur: 'اس فارم میں آپ کا رول یہ معلومات نہیں دیکھ سکتا۔',
  },
  notWriter: {
    en: 'Your role in this farm cannot add records. Ask the owner for access.',
    roman: 'Is farm mein aap ka role record nahi bana sakta. Owner se ijazat lain.',
    ur: 'اس فارم میں آپ کا رول ریکارڈ نہیں بنا سکتا۔ مالک سے اجازت لیں۔',
  },
  draftCreated: {
    en: 'Draft created: {summary}. It will be saved only after someone approves it in the app.',
    roman: 'Draft ban gaya: {summary}. App mein approve hone ke baad hi save hoga.',
    ur: 'ڈرافٹ بن گیا: {summary}۔ ایپ میں منظوری کے بعد ہی محفوظ ہوگا۔',
  },
  draftFailed: { en: 'Could not create a draft: {reason}', roman: 'Draft nahi ban saka: {reason}', ur: 'ڈرافٹ نہیں بن سکا: {reason}' },
  photoSaved: { en: '📁 Photo saved to: {folder}', roman: '📁 Tasveer save ho gayi: {folder}', ur: '📁 تصویر محفوظ ہو گئی: {folder}' },
  photoFailed: { en: 'Could not save the photo: {reason}', roman: 'Tasveer save nahi ho saki: {reason}', ur: 'تصویر محفوظ نہیں ہو سکی: {reason}' },
  receiptDraft: {
    en: 'A draft was also made from the receipt: {summary}. Approve it in the app.',
    roman: 'Raseed se draft bhi ban gaya: {summary}. App mein approve karain.',
    ur: 'رسید سے ڈرافٹ بھی بن گیا: {summary}۔ ایپ میں منظور کریں۔',
  },
  folderGeneral: { en: 'General documents', roman: 'General documents', ur: 'عام دستاویزات' },
  folderAnimal: { en: 'Goat {tag}', roman: 'Bakri {tag}', ur: 'بکری {tag}' },
  folderLand: { en: 'Land: {name}', roman: 'Zameen: {name}', ur: 'زمین: {name}' },
  folderReceipts: { en: 'General documents (receipt)', roman: 'General documents (raseed)', ur: 'عام دستاویزات (رسید)' },
} satisfies Record<string, Record<ReplyLanguage, string>>;

export type ReplyKey = keyof typeof REPLIES;

export function reply(language: ReplyLanguage, key: ReplyKey, vars: Record<string, string> = {}): string {
  return REPLIES[key][language].replace(/\{(\w+)\}/g, (_, name: string) => vars[name] ?? '');
}
