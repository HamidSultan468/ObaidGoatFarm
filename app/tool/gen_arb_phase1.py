# Adds the Phase 1 strings (shell, dashboard, calculator, goat farm screen) to
# both ARB files in one pass so English and Urdu always carry the same keys.
# Re-runnable: existing keys are updated in place, never duplicated.
import json
from pathlib import Path

ARB = Path(__file__).resolve().parent.parent / "lib" / "core" / "l10n" / "arb"

# (key, english, urdu, {placeholder: type})
S = []


def add(key, en, ur, ph=None):
    S.append((key, en, ur, ph or {}))


# ---- shell / app --------------------------------------------------------
add("appSubtitle", "Goat & Agriculture Manager", "بکریوں اور زراعت کا انتظام")
add("roleOwner", "Owner", "مالک")
add("roleAdmin", "Admin", "ایڈمن")
add("roleManager", "Manager", "مینیجر")
add("roleAccountant", "Accountant", "اکاؤنٹنٹ")
add("roleStaff", "Staff", "عملہ")
add("roleViewer", "Viewer", "ناظر")
add("roleSuperAdmin", "Super Admin", "سپر ایڈمن")
add("searchWorkspaceSuffix", "workspace", "ورک اسپیس")
add("renameWorkspace", "Rename workspace", "ورک اسپیس کا نام بدلیں")
add("nameLabel", "Name", "نام")
add("couldNotRenameWorkspace", "Could not rename the workspace.", "ورک اسپیس کا نام نہیں بدلا جا سکا۔")
add("switchWorkspace", "Switch workspace", "ورک اسپیس تبدیل کریں")
add("syncOffline", "Offline", "آف لائن")
add("syncOfflinePending", "Offline · {count} pending", "آف لائن · {count} زیر التواء", {"count": "int"})
add("syncNeedAttention", "{count} need attention", "{count} توجہ طلب", {"count": "int"})
add("syncSyncing", "Syncing {count}…", "{count} ہم آہنگ ہو رہے ہیں…", {"count": "int"})
add("syncPendingTitle", "Pending sync", "زیر التواء ہم آہنگی")
add("syncNow", "Sync now", "ابھی ہم آہنگ کریں")
add("syncNoConnection", "No connection right now. These will send automatically once you are back online.", "اس وقت کنکشن نہیں ہے۔ انٹرنیٹ بحال ہوتے ہی یہ خود بخود بھیج دیے جائیں گے۔")
add("syncNothingPending", "Nothing pending — everything is synced.", "کچھ زیر التواء نہیں — سب ہم آہنگ ہے۔")
add("syncRetryNow", "Retry now", "دوبارہ کوشش کریں")
add("syncDiscard", "Discard", "مسترد کریں")
add("testModeBanner", "TEST MODE — login skipped. Never ship this build for real use.", "ٹیسٹ موڈ — لاگ ان چھوڑ دیا گیا ہے۔ اس ورژن کو اصل استعمال کے لیے ہرگز جاری نہ کریں۔")
add("confidentialFooter", "{name} · CONFIDENTIAL · INTERNAL USE ONLY", "{name} · خفیہ · صرف اندرونی استعمال کے لیے", {"name": "String"})
add("bottomHome", "Home", "ہوم")
add("bottomGoats", "Goats", "بکریاں")
add("quickActions", "Quick Actions", "فوری اقدامات")
add("timeJustNow", "just now", "ابھی ابھی")
add("timeMinutesAgo", "{count} min ago", "{count} منٹ پہلے", {"count": "int"})
add("timeHoursAgo", "{count} h ago", "{count} گھنٹے پہلے", {"count": "int"})
add("timeDaysAgo", "{count} d ago", "{count} دن پہلے", {"count": "int"})
add("viewAll", "View All", "سب دیکھیں")
add("open", "Open", "کھولیں")
add("viewDetails", "View Details", "تفصیل دیکھیں")
add("done", "Done", "مکمل")
add("close", "Close", "بند کریں")
add("unknown", "Unknown", "نامعلوم")

# ---- dashboard ----------------------------------------------------------
add("kpiTotalGoats", "Total Goats", "کل بکریاں")
add("kpiHealthy", "Healthy: {count}", "صحت مند: {count}", {"count": "int"})
add("kpiNeedsAttention", "Attention: {count}", "توجہ طلب: {count}", {"count": "int"})
add("acctCash", "Cash", "نقد")
add("acctBank", "Bank Account", "بینک اکاؤنٹ")
add("acctReceivable", "Accounts Receivable", "قابلِ وصول رقوم")
add("acctPayable", "Accounts Payable", "قابلِ ادائیگی رقوم")
add("acctOwnersEquity", "Owner's Equity", "مالک کا سرمایہ")
add("acctSalesIncome", "Sales Income", "فروخت کی آمدن")
add("acctGeneralExpense", "General Expense", "عمومی خرچ")
add("kpiGrowing", "Growing", "زیرِ کاشت")
add("kpiTotalIncome", "Total Income", "کل آمدن")
add("kpiTotalExpenses", "Total Expenses", "کل اخراجات")
add("footerRights", "{name} © {year}. All rights reserved.", "{name} © {year}۔ جملہ حقوق محفوظ ہیں۔", {"name": "String", "year": "int"})
add("footerTagline", "Secure • Reliable • Professional", "محفوظ • قابلِ اعتماد • پیشہ ورانہ")
add("summaryHouseholdNet", "{amount} net", "{amount} خالص", {"amount": "String"})
add("summaryLandManagement", "Land Management", "زمین کا انتظام")
add("summaryPlots", "{count, plural, =1{1 plot} other{{count} plots}}", "{count} پلاٹ", {"count": "int"})
add("summaryMilkRecord", "Milk Record", "دودھ کا ریکارڈ")
add("summaryLitersPerDay", "{value} L/Day", "{value} لیٹر/دن", {"value": "String"})
add("summaryOpen", "Open", "کھولیں")
add("summaryGrowing", "{count} growing", "{count} زیرِ کاشت", {"count": "int"})
add("qaNewIncome", "New Income", "نئی آمدن")
add("qaNewExpense", "New Expense", "نیا خرچ")
add("qaAddGoat", "Add Goat", "بکری شامل کریں")
add("qaAddCrop", "Add Crop", "فصل شامل کریں")
add("qaScanDocument", "Scan Document", "دستاویز اسکین کریں")
add("qaInviteMember", "Invite Member", "رکن کو مدعو کریں")
add("qaBackupNow", "Backup Now", "ابھی بیک اپ لیں")
add("backupCompleted", "Backup completed.", "بیک اپ مکمل ہو گیا۔")
add("couldNotBackUp", "Could not back up right now.", "اس وقت بیک اپ نہیں لیا جا سکا۔")
add("couldNotLoadNotifications", "Could not load notifications.", "اطلاعات لوڈ نہیں ہو سکیں۔")
add("noUnreadNotifications", "No unread notifications.", "کوئی غیر پڑھی اطلاع نہیں۔")
add("couldNotLoadMilkRecords", "Could not load milk records.", "دودھ کا ریکارڈ لوڈ نہیں ہو سکا۔")
add("noMilkRecords30d", "No milk records yet in the last 30 days.", "پچھلے 30 دنوں میں دودھ کا کوئی ریکارڈ نہیں۔")
add("litersValue", "{value} L", "{value} لیٹر", {"value": "String"})
add("milkAvgPerDay", "Avg / day", "اوسط / دن")
add("milkTotal30d", "Total (30d)", "کل (30 دن)")
add("topExpensesTitle", "Top Expenses", "سب سے بڑے اخراجات")
add("couldNotLoadExpenses", "Could not load expenses.", "اخراجات لوڈ نہیں ہو سکے۔")
add("noExpensesPeriod", "No expenses recorded this period.", "اس مدت میں کوئی خرچ درج نہیں۔")
add("couldNotLoadFarmData", "Could not load farm data.", "فارم کا ڈیٹا لوڈ نہیں ہو سکا۔")
add("gfStatTotal", "Total", "کل")
add("gfStatHealthy", "Healthy", "صحت مند")
add("gfStatAttention", "Attention", "توجہ طلب")
add("gfStatBirths", "Births (Month)", "پیدائشیں (ماہ)")
add("gfNothingDue", "Nothing due in the next 30 days.", "اگلے 30 دنوں میں کچھ واجب نہیں۔")
add("gfKiddingTask", "Kidding · {dam}", "بچے کی پیدائش · {dam}", {"dam": "String"})
add("wTitle", "Weather Forecast", "موسم کی پیشگوئی")
add("wSetFarmLocation", "Set farm location", "فارم کا مقام مقرر کریں")
add("wCityCountry", "City, country", "شہر، ملک")
add("wLocationHint", "e.g. Lahore, Pakistan", "مثلاً لاہور، پاکستان")
add("wSetLocation", "Set location", "مقام مقرر کریں")
add("wCouldNotSet", "Could not set that location.", "یہ مقام مقرر نہیں ہو سکا۔")
add("wCouldNotLoad", "Could not load the weather.", "موسم کی معلومات لوڈ نہیں ہو سکیں۔")
add("wNoLocation", "No location set yet.", "ابھی تک کوئی مقام مقرر نہیں۔")
add("wHumidity", "{condition} · {percent}% humidity", "{condition} · نمی {percent}%", {"condition": "String", "percent": "int"})
add("wTaglineStorm", "Severe weather — secure the herd and shelter", "شدید موسم — ریوڑ کو محفوظ کریں اور پناہ دیں")
add("wTaglineRain", "Rain expected — plan indoor work", "بارش متوقع ہے — اندرونی کام کی منصوبہ بندی کریں")
add("wTaglineHot", "Very hot — ensure shade and water for the herd", "شدید گرمی — ریوڑ کے لیے سایہ اور پانی یقینی بنائیں")
add("wTaglineGood", "Good weather for farming", "کھیتی باڑی کے لیے اچھا موسم")
for k, en, ur in [
    ("wxClear", "Clear", "صاف"),
    ("wxMostlyClear", "Mostly clear", "زیادہ تر صاف"),
    ("wxPartlyCloudy", "Partly cloudy", "جزوی ابر آلود"),
    ("wxOvercast", "Overcast", "ابر آلود"),
    ("wxFog", "Fog", "دھند"),
    ("wxLightDrizzle", "Light drizzle", "ہلکی پھوار"),
    ("wxDrizzle", "Drizzle", "پھوار"),
    ("wxDenseDrizzle", "Dense drizzle", "گھنی پھوار"),
    ("wxLightRain", "Light rain", "ہلکی بارش"),
    ("wxRain", "Rain", "بارش"),
    ("wxHeavyRain", "Heavy rain", "موسلا دھار بارش"),
    ("wxLightSnow", "Light snow", "ہلکی برف باری"),
    ("wxSnow", "Snow", "برف باری"),
    ("wxHeavySnow", "Heavy snow", "شدید برف باری"),
    ("wxRainShowers", "Rain showers", "بارش کی بوچھاڑیں"),
    ("wxViolentShowers", "Violent showers", "شدید بوچھاڑیں"),
    ("wxThunderstorm", "Thunderstorm", "آندھی طوفان"),
    ("wxThunderstormHail", "Thunderstorm with hail", "ژالہ باری کے ساتھ آندھی"),
    ("wxUnknown", "Unknown", "نامعلوم"),
]:
    add(k, en, ur)
add("financialOverviewTitle", "Financial Overview", "مالی جائزہ")
add("periodThisMonth", "This month", "اس مہینے")
add("periodLast3Months", "Last 3 months", "پچھلے 3 مہینے")
add("periodThisYear", "This year", "اس سال")
add("couldNotLoadFinancialReport", "Could not load the financial report.", "مالی رپورٹ لوڈ نہیں ہو سکی۔")
add("noActivityPeriod", "No activity in this period yet.", "اس مدت میں ابھی کوئی سرگرمی نہیں۔")
add("legendIncome", "Income", "آمدن")
add("legendExpenses", "Expenses", "اخراجات")
add("legendProfit", "Profit", "منافع")
add("tipsTitle", "Tips", "مشورے")
add("tipBiggestExpense", "Biggest expense", "سب سے بڑا خرچ")
add("tipBiggestExpenseDetail", "{name} is your largest expense category this period.", "اس مدت میں {name} آپ کا سب سے بڑا خرچ ہے۔", {"name": "String"})
add("tipBiggestIncome", "Biggest income source", "آمدن کا سب سے بڑا ذریعہ")
add("tipBiggestIncomeDetail", "{name} is your largest income source this period.", "اس مدت میں {name} آپ کی آمدن کا سب سے بڑا ذریعہ ہے۔", {"name": "String"})
add("tipExpensesUp", "Expenses increased", "اخراجات بڑھ گئے")
add("tipExpensesUpDetail", "Expenses increased {percent}% vs last month.", "اخراجات پچھلے مہینے کے مقابلے میں {percent}% بڑھ گئے۔", {"percent": "String"})
add("tipExpensesDown", "Expenses decreased", "اخراجات کم ہو گئے")
add("tipExpensesDownDetail", "Expenses decreased {percent}% vs last month.", "اخراجات پچھلے مہینے کے مقابلے میں {percent}% کم ہو گئے۔", {"percent": "String"})
add("tipIncomeUp", "Income increased", "آمدن بڑھ گئی")
add("tipIncomeUpDetail", "Income increased {percent}% vs last month.", "آمدن پچھلے مہینے کے مقابلے میں {percent}% بڑھ گئی۔", {"percent": "String"})
add("tipIncomeDown", "Income decreased", "آمدن کم ہو گئی")
add("tipIncomeDownDetail", "Income decreased {percent}% vs last month.", "آمدن پچھلے مہینے کے مقابلے میں {percent}% کم ہو گئی۔", {"percent": "String"})
add("couldNotLoadCrops", "Could not load crops.", "فصلیں لوڈ نہیں ہو سکیں۔")
add("noCropsGrowing", "No crops growing right now.", "اس وقت کوئی فصل زیرِ کاشت نہیں۔")
add("agricultureGrowingCount", "{count} crop(s) growing", "{count} فصلیں زیرِ کاشت", {"count": "int"})
add("unitSquareFoot", "sq ft", "مربع فٹ")
add("unitSquareMeter", "sq m", "مربع میٹر")
add("unitMarla", "Marla", "مرلہ")
add("unitKanal", "Kanal", "کنال")
add("unitAcre", "Acre", "ایکڑ")
add("unitHectare", "Hectare", "ہیکٹر")
add("couldNotLoadInventory", "Could not load inventory.", "انوینٹری لوڈ نہیں ہو سکی۔")
add("allStockHealthy", "All stock levels are healthy.", "اسٹاک کی تمام سطحیں ٹھیک ہیں۔")
add("lowStockItemLow", "{name} low", "{name} کم ہے", {"name": "String"})
add("lowStockSubtitle", "{quantity} {unit} left (threshold {threshold} {unit})", "{quantity} {unit} باقی (حد {threshold} {unit})", {"quantity": "String", "unit": "String", "threshold": "String"})
add("csNotificationsTitle", "Customers & Suppliers Notifications", "گاہکوں اور سپلائرز کی اطلاعات")
add("noContactActivity", "No new customer/supplier activity.", "گاہکوں یا سپلائرز کی کوئی نئی سرگرمی نہیں۔")
add("staffNotificationsTitle", "Staff Notifications", "عملے کی اطلاعات")
add("couldNotLoadTasks", "Could not load tasks.", "کام لوڈ نہیں ہو سکے۔")
add("noOpenTasks", "No open tasks.", "کوئی کھلا کام نہیں۔")
add("staffDueStatus", "Due {date} · {status}", "آخری تاریخ {date} · {status}", {"date": "String", "status": "String"})
add("taskStatusPending", "Pending", "زیر التواء")
add("taskStatusInProgress", "In progress", "جاری")
add("taskStatusDone", "Done", "مکمل")
add("taskPriorityLow", "Low", "کم")
add("taskPriorityMedium", "Medium", "درمیانی")
add("taskPriorityHigh", "High", "زیادہ")
add("recentTransactionsTitle", "Recent Transactions", "حالیہ لین دین")
add("couldNotLoadTransactions", "Could not load transactions.", "لین دین لوڈ نہیں ہو سکا۔")
add("noTransactionsYet", "No transactions recorded yet.", "ابھی کوئی لین دین درج نہیں۔")
add("colDate", "Date", "تاریخ")
add("colDescription", "Description", "تفصیل")
add("colAmount", "Amount", "رقم")
for k, en, ur in [
    ("etManual", "Manual", "دستی"),
    ("etIncome", "Income", "آمدن"),
    ("etExpense", "Expense", "خرچ"),
    ("etTransfer", "Transfer", "منتقلی"),
    ("etInvoice", "Invoice", "انوائس"),
    ("etPaymentReceived", "Payment received", "موصول ادائیگی"),
    ("etPaymentMade", "Payment made", "کی گئی ادائیگی"),
    ("etOpeningBalance", "Opening balance", "ابتدائی بیلنس"),
    ("etRecurring", "Recurring", "بار بار"),
]:
    add(k, en, ur)
add("topBusinessesTitle", "Top 3 Businesses — Latest International Updates", "سرفہرست 3 کاروبار — تازہ ترین بین الاقوامی اپ ڈیٹس")
add("topBusinessesShortTitle", "Top 3 Businesses", "سرفہرست 3 کاروبار")
add("couldNotLoadTips", "Could not load tips.", "مشورے لوڈ نہیں ہو سکے۔")
add("noTipsYet", "No tips added yet.", "ابھی کوئی مشورہ شامل نہیں۔")
add("readMore", "Read More", "مزید پڑھیں")
add("catDairyFarm", "Dairy Farm", "ڈیری فارم")
add("layoutEditing", "Editing layout — drag widgets to rearrange", "ترتیب میں تبدیلی — ویجٹس کو گھسیٹ کر ترتیب بدلیں")
add("layoutHideShow", "Hide / Show", "چھپائیں / دکھائیں")
add("layoutReset", "Reset Layout", "ترتیب بحال کریں")
add("layoutSetDefault", "Set as Default", "ڈیفالٹ بنائیں")
add("layoutSavedDefault", "Saved as the default layout for everyone.", "سب کے لیے ڈیفالٹ ترتیب کے طور پر محفوظ ہو گئی۔")
add("layoutHideShowTitle", "Hide / Show Widgets", "ویجٹس چھپائیں / دکھائیں")
add("couldNotLoadLayout", "Could not load your dashboard layout.", "آپ کے ڈیش بورڈ کی ترتیب لوڈ نہیں ہو سکی۔")
add("couldNotLoadWidgets", "Could not load widgets.", "ویجٹس لوڈ نہیں ہو سکے۔")
add("layoutResize", "Resize", "سائز بدلیں")
add("layoutHide", "Hide", "چھپائیں")
add("layoutOptions", "{title} options", "{title} کے اختیارات", {"title": "String"})
add("sizeSmall", "Small", "چھوٹا")
add("sizeMedium", "Medium", "درمیانہ")
add("sizeLarge", "Large", "بڑا")
add("sizeFullWidth", "Full width", "پوری چوڑائی")

# ---- calculator ---------------------------------------------------------
add("calcError", "Error", "خرابی")
add("calcClear", "C", "صاف")
add("bellUnread", "{count} unread notifications", "{count} غیر پڑھی اطلاعات", {"count": "int"})
add("markAllRead", "Mark all read", "سب پڑھی ہوئی کریں")
add("allCaughtUp", "You are all caught up.", "آپ سب دیکھ چکے ہیں۔")

# ---- goat farm ----------------------------------------------------------
add("gfRecordMating", "Record mating", "جفتی درج کریں")
add("gfAddAnimal", "Add animal", "جانور شامل کریں")
add("gfChooseSection", "Choose a section", "حصہ منتخب کریں")
for k, en, ur in [
    ("gfSectionHerd", "Herd", "ریوڑ"),
    ("gfSectionBreeding", "Breeding", "افزائشِ نسل"),
    ("gfSectionVaccinations", "Vaccinations", "ٹیکہ کاری"),
    ("gfSectionTreatments", "Treatments", "علاج"),
    ("gfSectionKidding", "Kidding Records", "پیدائش کا ریکارڈ"),
    ("gfSectionDeworming", "Deworming", "کیڑے مار دوا"),
    ("gfSectionVetVisits", "Veterinary Visits", "ڈاکٹر کے دورے"),
    ("gfSectionMedications", "Medications", "ادویات"),
    ("gfSectionKids", "Kids", "بچے"),
    ("gfSectionNotes", "Important Notes", "اہم نوٹس"),
]:
    add(k, en, ur)
add("gfNoVaccinations", "No vaccinations recorded yet.", "ابھی کوئی ٹیکہ درج نہیں۔")
add("gfNoTreatments", "No treatments recorded yet.", "ابھی کوئی علاج درج نہیں۔")
add("gfNoDeworming", "No deworming records yet.", "کیڑے مار دوا کا کوئی ریکارڈ نہیں۔")
add("gfNoVetVisits", "No veterinary visits recorded yet.", "ڈاکٹر کا کوئی دورہ درج نہیں۔")
add("gfNoMedications", "No medications recorded yet.", "ابھی کوئی دوا درج نہیں۔")
add("gfCouldNotLoadRecords", "Could not load records.", "ریکارڈ لوڈ نہیں ہو سکے۔")
add("gfAddRecord", "Add record", "ریکارڈ شامل کریں")
add("gfVet", "Vet: {name}", "ڈاکٹر: {name}", {"name": "String"})
add("gfNextDue", "Next due {date} ({due})", "اگلی تاریخ {date} ({due})", {"date": "String", "due": "String"})
add("gfKiddedSummary", "Kidded {date} · {alive} alive of {born}", "بچے پیدا ہوئے {date} · {born} میں سے {alive} زندہ", {"date": "String", "alive": "int", "born": "int"})
add("gfNoKiddings", "No kiddings recorded yet. Record a mating from the header above, then record the kidding once it happens.", "ابھی کوئی پیدائش درج نہیں۔ اوپر سے جفتی درج کریں، پھر پیدائش ہونے پر اسے درج کریں۔")
add("gfCouldNotLoadKidding", "Could not load kidding records.", "پیدائش کا ریکارڈ لوڈ نہیں ہو سکا۔")
add("gfNoKids", "No kids (under 6 months) on the farm right now.", "اس وقت فارم پر 6 ماہ سے کم عمر کوئی بچہ نہیں۔")
add("gfCouldNotLoadHerd", "Could not load the herd.", "ریوڑ لوڈ نہیں ہو سکا۔")
add("gfNoNotes", "No important notes yet. Add one from an animal profile.", "ابھی کوئی اہم نوٹ نہیں۔ کسی جانور کی پروفائل سے شامل کریں۔")
add("gfCouldNotLoadNotes", "Could not load notes.", "نوٹس لوڈ نہیں ہو سکے۔")
add("gfActiveAnimals", "Active animals", "فعال جانور")
add("gfFemalesMales", "{f} F · {m} M", "{f} مادہ · {m} نر", {"f": "int", "m": "int"})
add("gfNeedAttention", "Need attention", "توجہ طلب")
add("gfHealthyCount", "{count} healthy", "{count} صحت مند", {"count": "int"})
add("gfPregnant", "Pregnant", "حاملہ")
add("gfDueIn30", "{count} due in 30 days", "{count} اگلے 30 دنوں میں متوقع", {"count": "int"})
add("gfHealthTasks", "Health tasks", "صحت کے کام")
add("gfOverdueCount", "{count} overdue", "{count} تاخیر کا شکار", {"count": "int"})
add("gfCouldNotLoadOverview", "Could not load the farm overview.", "فارم کا جائزہ لوڈ نہیں ہو سکا۔")
add("gfSearchHint", "Search tag, name, breed", "ٹیگ، نام یا نسل تلاش کریں")
add("gfFilterActive", "Active", "فعال")
add("gfFilterSold", "Sold", "فروخت شدہ")
add("gfFilterDeceased", "Deceased", "فوت شدہ")
add("gfFilterAll", "All", "سب")
add("gfNoAnimalsYet", "No animals yet. Add your first animal.", "ابھی کوئی جانور نہیں۔ اپنا پہلا جانور شامل کریں۔")
add("gfNoAnimalsMatch", "No animals match.", "کوئی جانور نہیں ملا۔")
add("gfCouldNotLoadAnimals", "Could not load animals.", "جانور لوڈ نہیں ہو سکے۔")
add("kgValue", "{value} kg", "{value} کلو", {"value": "String"})
add("gfNoMatings", "No mating records yet.", "ابھی جفتی کا کوئی ریکارڈ نہیں۔")
add("gfCouldNotLoadBreeding", "Could not load breeding records.", "افزائشِ نسل کا ریکارڈ لوڈ نہیں ہو سکا۔")
add("gfBreedingTitle", "{dam} · {status}", "{dam} · {status}", {"dam": "String", "status": "String"})
add("gfMatedSummary", "Mated {date} with {sire} · due {date2}{due}", "جفتی {date} ({sire} کے ساتھ) · متوقع {date2}{due}", {"date": "String", "sire": "String", "date2": "String", "due": "String"})
add("gfUpdate", "Update", "تازہ کریں")
add("gfConfirmPregnant", "Confirm pregnant", "حمل کی تصدیق")
add("gfNotPregnant", "Not pregnant", "حاملہ نہیں")
add("gfRecordKidding", "Record kidding", "پیدائش درج کریں")
add("gfAborted", "Aborted", "اسقاط")
add("gfCouldNotUpdateRecord", "Could not update the record.", "ریکارڈ تازہ نہیں ہو سکا۔")
for k, en, ur in [
    ("hrCheckup", "Checkup", "معائنہ"),
    ("hrIllness", "Illness", "بیماری"),
    ("hrTreatment", "Treatment", "علاج"),
    ("hrVaccination", "Vaccination", "ٹیکہ کاری"),
    ("hrDeworming", "Deworming", "کیڑے مار دوا"),
    ("hrMedication", "Medication", "دوا"),
    ("hrInjury", "Injury", "چوٹ"),
    ("hrOther", "Other", "دیگر"),
    ("sexMale", "Male", "نر"),
    ("sexFemale", "Female", "مادہ"),
    ("hsHealthy", "Healthy", "صحت مند"),
    ("hsSick", "Sick", "بیمار"),
    ("hsUnderTreatment", "Under treatment", "زیرِ علاج"),
    ("hsQuarantined", "Quarantined", "قرنطینہ"),
    ("asActive", "Active", "فعال"),
    ("asSold", "Sold", "فروخت شدہ"),
    ("asDeceased", "Deceased", "فوت شدہ"),
    ("bsMated", "Mated", "جفتی ہوئی"),
    ("bsPregnant", "Pregnant", "حاملہ"),
    ("bsNotPregnant", "Not pregnant", "حاملہ نہیں"),
    ("bsKidded", "Kidded", "بچے پیدا ہوئے"),
    ("bsAborted", "Aborted", "اسقاط"),
    ("dueToday", "today", "آج"),
    ("dueTomorrow", "tomorrow", "کل"),
    ("dueOverdue1", "1 day overdue", "1 دن کی تاخیر"),
]:
    add(k, en, ur)
add("dueInDays", "in {count} days", "{count} دن میں", {"count": "int"})
add("dueOverdueDays", "{count} days overdue", "{count} دن کی تاخیر", {"count": "int"})
add("ageDays", "{count}d", "{count} دن", {"count": "int"})
add("ageMonths", "{count}m", "{count} ماہ", {"count": "int"})
add("ageYears", "{count}y", "{count} سال", {"count": "int"})
add("ageYearsMonths", "{years}y {months}m", "{years} سال {months} ماہ", {"years": "int", "months": "int"})


def meta(ph):
    return {"placeholders": {n: {"type": t} for n, t in ph.items()}}


def update(path, idx):
    data = json.loads(path.read_text(encoding="utf-8"))
    for key, en, ur, ph in S:
        data[key] = (en, ur)[idx]
        if idx == 0 and ph:
            data["@" + key] = meta(ph)
    if idx == 1:
        data["navAiAssistant"] = "مصنوعی ذہانت معاون"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


update(ARB / "app_en.arb", 0)
update(ARB / "app_ur.arb", 1)
print(f"{len(S)} keys written to both ARB files")
