// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get brandName => '[BRAND NAME] ফুটওয়্যার';

  @override
  String get signInTitle => 'সাইন ইন';

  @override
  String get signInHint => 'আউটলেটের ইউজারনেম ও পাসওয়ার্ড দিন।';

  @override
  String get pickOutlet => 'আউটলেট বাছুন';

  @override
  String get pickOutletHint => 'আপনি এই আউটলেটগুলোতে কাজ করতে পারবেন।';

  @override
  String get username => 'ইউজারনেম';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get showPassword => 'পাসওয়ার্ড দেখান';

  @override
  String get hidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get errBadCredentials => 'ইউজারনেম বা পাসওয়ার্ড ভুল।';

  @override
  String get errNoOutlet =>
      'এই ইউজারের কোনো আউটলেট সেট করা নেই। হেড অফিসে জানান।';

  @override
  String get errExpired =>
      'সেশন শেষ হয়েছে। আবার সাইন ইন করুন। না-পাঠানো বিল রাখা আছে।';

  @override
  String get errNetwork =>
      'সার্ভারে যোগাযোগ করা যাচ্ছে না। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get signingIn => 'সাইন ইন হচ্ছে…';

  @override
  String get demoUsers => 'ডেমো ইউজার (নমুনা ডেটা)';

  @override
  String get demoUsersHint =>
      'লগইনে চাপুন, ঘর দুটি পূরণ হবে, তারপর সাইন ইন চাপুন। হাজিরা পিন: 1234';

  @override
  String get back => 'ফিরে যান';

  @override
  String get menu => 'মেনু';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get loadFailed => 'এই স্ক্রিন লোড করা যায়নি';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get navHome => 'হোম';

  @override
  String get navSales => 'বিক্রি';

  @override
  String get navStock => 'স্টক';

  @override
  String get navPurchase => 'ক্রয়';

  @override
  String get navReports => 'রিপোর্ট';

  @override
  String get counter => 'কাউন্টার';

  @override
  String get counterOpen => 'খোলা';

  @override
  String get counterClosed => 'বন্ধ';

  @override
  String get counterClosedHint => 'শুরুর ক্যাশ গুনে কাউন্টার খুলুন।';

  @override
  String openedAt(String time, String cash) {
    return '$time-এ খোলা · শুরুর ক্যাশ $cash';
  }

  @override
  String get today => 'আজ';

  @override
  String get salesInclVat => 'বিক্রি (ভ্যাটসহ)';

  @override
  String get bills => 'বিল';

  @override
  String get pairsSold => 'বিক্রিত জোড়া';

  @override
  String get avgBill => 'গড় বিল';

  @override
  String get returns => 'ফেরত';

  @override
  String get lowStock => 'স্টক কম';

  @override
  String sizesCount(int count) {
    return '$countটি সাইজ';
  }

  @override
  String get outOfStock => 'শেষ';

  @override
  String pairsLeft(int count) {
    return '$count জোড়া বাকি';
  }

  @override
  String get salesTitle => 'বিক্রি';

  @override
  String billsCount(int count) {
    return '$countটি বিল';
  }

  @override
  String get searchBills => 'বিল নং বা ফোন';

  @override
  String get noBills => 'আজ এখনো কোনো বিল নেই';

  @override
  String pairsN(int count) {
    return '$count জোড়া';
  }

  @override
  String get tagExchange => 'এক্সচেঞ্জ';

  @override
  String get tagReturn => 'ফেরত';

  @override
  String get stockTitle => 'স্টক';

  @override
  String get all => 'সব';

  @override
  String get lowStockOnly => 'শুধু কম স্টক';

  @override
  String sizeRange(String range) {
    return 'সাইজ $range';
  }

  @override
  String sizesOut(int count) {
    return '$countটি শেষ';
  }

  @override
  String sizesLow(int count) {
    return '$countটি কম';
  }

  @override
  String get noStyles => 'কোনো স্টাইল পাওয়া যায়নি';

  @override
  String get purchaseTitle => 'ক্রয়';

  @override
  String get purchaseMeta => 'সরবরাহকারীর কাছ থেকে কেনা';

  @override
  String get filterOpen => 'চলমান';

  @override
  String get filterRfqs => 'RFQ';

  @override
  String get filterToReceive => 'গ্রহণ বাকি';

  @override
  String get filterToBill => 'বিল বাকি';

  @override
  String get filterDone => 'সম্পন্ন';

  @override
  String get badgeRfq => 'RFQ';

  @override
  String get badgeRfqSent => 'RFQ পাঠানো';

  @override
  String get badgeToReceive => 'PO · গ্রহণ বাকি';

  @override
  String get badgePartlyReceived => 'আংশিক গৃহীত';

  @override
  String get badgeToBill => 'গৃহীত · বিল বাকি';

  @override
  String get badgeBilled => 'বিল হয়েছে';

  @override
  String get badgeCancelled => 'বাতিল';

  @override
  String expected(String date) {
    return 'আসার কথা $date';
  }

  @override
  String get challan => 'চালান';

  @override
  String get noOrders => 'এখানে কিছু নেই';

  @override
  String get reportsTitle => 'রিপোর্ট';

  @override
  String get period7 => '7 দিন';

  @override
  String get period30 => '30 দিন';

  @override
  String get period12m => '12 মাস';

  @override
  String get chartsTitle => 'চার্ট';

  @override
  String get chartsComing =>
      'বিক্রির ধারা, ক্রয় বনাম বিক্রি, সাইজ, ক্যাটাগরি, বেস্ট সেলার ও পেমেন্ট ভাগ রিপোর্ট ধাপে আসবে।';

  @override
  String get oneSize => 'এক সাইজ';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String hello(String name) {
    return 'স্বাগতম, $name';
  }

  @override
  String get yesterday => 'গতকাল';

  @override
  String get last7Days => 'গত 7 দিন';

  @override
  String get soFarSuffix => ' (এখন পর্যন্ত)';

  @override
  String get salesByMethod => 'পেমেন্ট মাধ্যম অনুযায়ী বিক্রি';

  @override
  String get cash => 'ক্যাশ';

  @override
  String get card => 'কার্ড';

  @override
  String get nagad => 'নগদ';

  @override
  String lowStockHeading(int count) {
    return 'শেষ বা কম · $countটি সাইজ';
  }

  @override
  String waitingToSync(int count) {
    return '$countটি বিল এই ফোনে সেভ আছে, সিঙ্ক হওয়ার অপেক্ষায়।';
  }

  @override
  String get newSale => 'নতুন বিক্রি';

  @override
  String get closeDay => 'দিন বন্ধ';

  @override
  String get openCounter => 'কাউন্টার খুলুন';

  @override
  String get openCounterTitle => 'কাউন্টার খুলুন';

  @override
  String get openCounterHint => 'প্রথম বিক্রির আগে ড্রয়ারের ক্যাশ গুনে লিখুন।';

  @override
  String get openingCash => 'শুরুর ক্যাশ';

  @override
  String exchangeTitle(String bill) {
    return 'এক্সচেঞ্জ · বিল $bill';
  }

  @override
  String get searchStylesHint => 'স্টাইল, কোড বা বারকোড';

  @override
  String get scanBarcode => 'বারকোড স্ক্যান';

  @override
  String get barcode => 'বারকোড';

  @override
  String get find => 'খুঁজুন';

  @override
  String barcodeNotFound(String code) {
    return '$code বারকোডের কোনো জোড়া নেই';
  }

  @override
  String addedToCart(String item) {
    return 'যোগ হয়েছে: $item';
  }

  @override
  String get noPairsLeft => 'এই সাইজে আর জোড়া নেই';

  @override
  String get colour => 'রং';

  @override
  String get sizeEu => 'সাইজ (EU)';

  @override
  String get chooseSize => 'সাইজ বাছুন';

  @override
  String addSizeToCart(String size) {
    return 'সাইজ $size কার্টে যোগ করুন';
  }

  @override
  String get addToCart => 'কার্টে যোগ করুন';

  @override
  String get soldOut => 'শেষ';

  @override
  String nLeft(int count) {
    return '$count বাকি';
  }

  @override
  String get cart => 'কার্ট';

  @override
  String get cartEmpty =>
      'জোড়া যোগ করতে স্টাইলে চাপুন বা বারকোড স্ক্যান করুন।';

  @override
  String get customerPhone => 'কাস্টমারের ফোন';

  @override
  String get phoneOptional => 'ফোন (ঐচ্ছিক)';

  @override
  String get save => 'সেভ';

  @override
  String get remove => 'বাদ দিন';

  @override
  String sizeN(String size) {
    return 'সাইজ $size';
  }

  @override
  String get oneLess => 'একটি কম';

  @override
  String get oneMore => 'একটি বেশি';

  @override
  String totalInclVat(String total, String vat) {
    return 'মোট $total (ভ্যাট $vat সহ)';
  }

  @override
  String chargeAmount(String amount) {
    return 'চার্জ $amount';
  }

  @override
  String refundAmount(String amount) {
    return 'ফেরত $amount';
  }

  @override
  String get paymentTitle => 'পেমেন্ট';

  @override
  String get refundTitle => 'ফেরত';

  @override
  String get amountDue => 'পরিশোধযোগ্য';

  @override
  String get refundDue => 'ফেরত দিতে হবে';

  @override
  String get changeToGive => 'ফেরত টাকা';

  @override
  String get remaining => 'বাকি';

  @override
  String get received => 'গৃহীত';

  @override
  String get refunded => 'ফেরত দেওয়া';

  @override
  String get paymentHint =>
      'বাকি টাকা যোগ করতে একটি মাধ্যমে চাপুন। একটি বিল একাধিক মাধ্যমে ভাগ করা যায়।';

  @override
  String get addPayment => 'পেমেন্ট যোগ করুন';

  @override
  String get refundWith => 'যেভাবে ফেরত';

  @override
  String get cashReceived => 'ক্যাশ পেয়েছি';

  @override
  String get exact => 'ঠিক টাকা';

  @override
  String get amount => 'টাকা';

  @override
  String get trxId => 'TrxID';

  @override
  String get enterTrxId => 'TrxID লিখুন';

  @override
  String collectMore(String amount) {
    return 'আরও ৳ $amount নিন';
  }

  @override
  String get confirmAndPrint => 'নিশ্চিত ও প্রিন্ট';

  @override
  String get confirmRefund => 'ফেরত নিশ্চিত ও প্রিন্ট';

  @override
  String get chooseRefundMethod => 'কীভাবে ফেরত দেবেন বাছুন';

  @override
  String get saving => 'সেভ হচ্ছে…';

  @override
  String get bill => 'বিল';

  @override
  String get billNotFound => 'বিল পাওয়া যায়নি';

  @override
  String billTitle(String bill) {
    return 'বিল $bill';
  }

  @override
  String get paid => 'পরিশোধিত';

  @override
  String paidChange(String amount) {
    return 'পরিশোধিত · ফেরত $amount';
  }

  @override
  String refundedAmount(String amount) {
    return 'ফেরত $amount';
  }

  @override
  String billSaved(String bill) {
    return 'বিল $bill সেভ হয়েছে';
  }

  @override
  String billSavedOffline(String bill) {
    return 'বিল $bill ফোনে সেভ · পরে সিঙ্ক হবে';
  }

  @override
  String get print => 'প্রিন্ট';

  @override
  String get printAgain => 'আবার প্রিন্ট';

  @override
  String get sendBySms => 'SMS পাঠান';

  @override
  String printerNote(String printer) {
    return 'আউটলেটের প্রিন্টারে প্রিন্ট হয় ($printer)।';
  }

  @override
  String printedOn(String printer) {
    return '$printer-এ পাঠানো হয়েছে।';
  }

  @override
  String get notPrinted =>
      'প্রিন্ট হয়নি। প্রিন্টার একই Wi-Fi-তে আছে কিনা দেখে আবার প্রিন্ট করুন।';

  @override
  String get shareUnavailable => 'এখানে শেয়ার করা যাচ্ছে না।';

  @override
  String get exchangeReturn => 'এক্সচেঞ্জ / ফেরত';

  @override
  String get nextCustomer => 'পরের কাস্টমার';

  @override
  String get returnHint => 'যে জোড়াগুলো ফেরত আসছে টিক দিন।';

  @override
  String get returnOnly => 'ফেরত';

  @override
  String get exchangePickNew => 'এক্সচেঞ্জ';

  @override
  String todayDate(String date) {
    return 'আজ, $date';
  }

  @override
  String get allBills => 'সব বিল';

  @override
  String get exchanges => 'এক্সচেঞ্জ';

  @override
  String get returnsChip => 'ফেরত';

  @override
  String get waitingSyncTag => 'সিঙ্ক বাকি';

  @override
  String refundVia(String methods) {
    return '$methods ফেরত';
  }

  @override
  String closeDayMeta(String counter, String time, String user) {
    return '$counter · $time-এ খুলেছেন $user';
  }

  @override
  String get pairs => 'জোড়া';

  @override
  String get salesTk => 'বিক্রি (৳)';

  @override
  String get paymentsByMethod => 'মাধ্যম অনুযায়ী পেমেন্ট';

  @override
  String get cashInDrawer => 'ড্রয়ারে ক্যাশ';

  @override
  String get plusCashSales => '+ ক্যাশ বিক্রি';

  @override
  String get minusCashRefunds => '− ক্যাশ ফেরত';

  @override
  String get expectedCash => 'প্রত্যাশিত';

  @override
  String get counted => 'গোনা হয়েছে';

  @override
  String get countedCash => 'গোনা ক্যাশ';

  @override
  String get difference => 'পার্থক্য';

  @override
  String get tenLess => '10 টাকা কম';

  @override
  String get tenMore => '10 টাকা বেশি';

  @override
  String get reasonRequired => 'পার্থক্যের কারণ (আবশ্যক)';

  @override
  String get reasonHint => 'যেমন বিল DH1-0011-এ খুচরা কম';

  @override
  String get closeWarn => 'বন্ধ করার পর আজ আর বিক্রি যোগ করা যাবে না।';

  @override
  String closeWaitSync(int count) {
    return '$countটি বিল সিঙ্ক বাকি। আগে ইন্টারনেটে যুক্ত হন।';
  }

  @override
  String get closeAndSignOut => 'দিন বন্ধ ও সাইন আউট';

  @override
  String sendWaiting(int count) {
    return '$countটি অপেক্ষমাণ বিল পাঠান';
  }

  @override
  String syncedN(int count) {
    return '$countটি বিল পাঠানো হয়েছে';
  }

  @override
  String get demoOffline => 'অফলাইন অনুকরণ (ডেমো)';

  @override
  String get demoOfflineOn =>
      'ডেমো: সার্ভার এখন পাওয়া যাচ্ছে না। নতুন বিল ফোনে থাকবে।';

  @override
  String get demoOfflineOff =>
      'ডেমো: আবার অনলাইন। অপেক্ষমাণ বিল পাঠানো হয়েছে।';

  @override
  String get torch => 'টর্চ';

  @override
  String get cameraUnavailable =>
      'ক্যামেরা চালু হচ্ছে না। বারকোড টাইপ করে দিন।';

  @override
  String get scanHint => 'জুতার বাক্সের বারকোডের দিকে ক্যামেরা ধরুন';

  @override
  String get typeBarcodeInstead => 'টাইপ করে দিন';

  @override
  String get receiveGoods => 'মাল গ্রহণ';

  @override
  String stylesN(int count) {
    return '$count স্টাইল';
  }

  @override
  String coloursN(int count) {
    return '$count রং';
  }

  @override
  String sizesLowLong(int count) {
    return '$count সাইজ কম';
  }

  @override
  String get freeSize => 'ফ্রি সাইজ';

  @override
  String get pairsWord => 'জোড়া';

  @override
  String get priceLabel => 'দাম';

  @override
  String get pairsHere => 'এখানে জোড়া';

  @override
  String get sold30 => 'বিক্রি (30 দিন)';

  @override
  String get stockByColourSize => 'রং ও সাইজ অনুযায়ী স্টক';

  @override
  String get tapASize => 'সাইজে চাপুন';

  @override
  String get legendOut => 'স্টক নেই';

  @override
  String get legendLow => '1–2টি বাকি';

  @override
  String variantHeading(String color, String size) {
    return '$color · সাইজ $size';
  }

  @override
  String get sameAtOtherOutlets => 'অন্য আউটলেটে একই রং ও সাইজ';

  @override
  String sellSize(String size, String color) {
    return 'সাইজ $size · $color বিক্রি করুন';
  }

  @override
  String get pickASizeAbove => 'অন্য আউটলেটে দেখতে উপরে একটি সাইজে চাপুন';

  @override
  String get newRfq => 'নতুন RFQ';

  @override
  String get searchPoHint => 'PO নং, সরবরাহকারী বা চালান নং';

  @override
  String documentsN(int count) {
    return '$countটি ডকুমেন্ট';
  }

  @override
  String rfqTitle(String name) {
    return 'RFQ $name';
  }

  @override
  String poTitle(String name) {
    return 'PO $name';
  }

  @override
  String supplierTo(String supplier, String outlet) {
    return '$supplier · $outlet-এ';
  }

  @override
  String get stageRfq => 'RFQ';

  @override
  String get stagePo => 'PO';

  @override
  String get stageChallan => 'চালান';

  @override
  String get stageBill => 'বিল';

  @override
  String get supplierLabel => 'সরবরাহকারী';

  @override
  String get supplierQuotation => 'সরবরাহকারীর কোটেশন';

  @override
  String get expectedLabel => 'আসার তারিখ';

  @override
  String get deliverTo => 'যেখানে আসবে';

  @override
  String get challanNo => 'চালান নং';

  @override
  String get chooseSupplier => 'সরবরাহকারী বাছুন';

  @override
  String perPair(String price) {
    return '$price / জোড়া';
  }

  @override
  String get sizeRunHint =>
      'সাইজ রান · সাইজে চাপলে এক জোড়া যোগ, চেপে ধরলে এক জোড়া কমে';

  @override
  String get thisLine => 'এই লাইন';

  @override
  String get addStyle => 'স্টাইল যোগ করুন';

  @override
  String get colourLabel => 'রং';

  @override
  String get costPerPair => 'প্রতি জোড়ার দাম';

  @override
  String get untaxed => 'ভ্যাট ছাড়া';

  @override
  String vatPct(String rate) {
    return 'ভ্যাট $rate%';
  }

  @override
  String get totalLabel => 'মোট';

  @override
  String get rfqHelper => 'সাইজ ও দাম ঠিক করে সরবরাহকারীকে RFQ পাঠান।';

  @override
  String get sentHelper =>
      'সরবরাহকারীর কোটেশন অনুযায়ী দাম ঠিক করে অর্ডার কনফার্ম করুন।';

  @override
  String get confirmOrder => 'অর্ডার কনফার্ম';

  @override
  String get sendRfq => 'RFQ পাঠান';

  @override
  String get shareRfq => 'RFQ শেয়ার';

  @override
  String get cancelRfq => 'RFQ বাতিল';

  @override
  String get receiveGoodsTitle => 'মাল গ্রহণ';

  @override
  String get createBill => 'বিল তৈরি';

  @override
  String get toApproveNote => 'পারচেজ ম্যানেজারের অনুমোদনের অপেক্ষায়।';

  @override
  String billPosted(String ref) {
    return 'বিল $ref পোস্ট হয়েছে';
  }

  @override
  String get supplierBillNo => 'সরবরাহকারীর বিল নং';

  @override
  String get billAmount => 'বিলের পরিমাণ';

  @override
  String billHelper(int count) {
    return 'গ্রহণ করা কিন্তু বিল না হওয়া $count জোড়ার বিল হবে।';
  }

  @override
  String get supplierChallanNo => 'সরবরাহকারীর চালান নং';

  @override
  String get scanNextPair => 'পরের জোড়া স্ক্যান';

  @override
  String pairsReceivedOf(int done, int total) {
    return '$total জোড়ার মধ্যে $done জোড়া এসেছে';
  }

  @override
  String toPlace(String name) {
    return '$name-এ';
  }

  @override
  String validateReceipt(int count) {
    return 'গ্রহণ নিশ্চিত ($count)';
  }

  @override
  String notOnPo(String po) {
    return 'এই জোড়া $po-এ নেই।';
  }

  @override
  String get alreadyFull => 'এই সাইজের সব জোড়া গোনা হয়ে গেছে।';

  @override
  String get purchaseError => 'হয়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get purchaseNotEditable =>
      'এই অর্ডার অন্য কোথাও কনফার্ম হয়েছে। আবার লোড হয়েছে।';

  @override
  String get addAStyleToStart => 'শুরু করতে একটি স্টাইল যোগ করুন।';

  @override
  String get rfqSaved => 'সেভ হয়েছে।';

  @override
  String get poConfirmed => 'অর্ডার কনফার্ম হয়েছে।';

  @override
  String receivedSoFar(int count) {
    return '$count জোড়া আগেই এসেছে';
  }

  @override
  String get nothingHere => '—';

  @override
  String expectedOn(String date) {
    return 'আসবে $date';
  }

  @override
  String get salesLabel => 'বিক্রি';

  @override
  String get purchasesLabel => 'কেনা';

  @override
  String get salesTrend => 'বিক্রির ধারা';

  @override
  String get purchasesVsSales => 'কেনা বনাম বিক্রি';

  @override
  String get pairsBySize => 'সাইজ অনুযায়ী বিক্রি (জোড়া)';

  @override
  String get salesByCategory => 'ক্যাটাগরি অনুযায়ী বিক্রি';

  @override
  String get bestSellers => 'সবচেয়ে বেশি বিক্রি';

  @override
  String get paymentMethods => 'পেমেন্ট মাধ্যম';

  @override
  String get shareOfSales => 'বিক্রির অংশ';

  @override
  String get pairsUnit => 'জোড়া';

  @override
  String get tapBarHint => 'সঠিক সংখ্যা দেখতে বারে চাপুন';

  @override
  String get viewAsTable => 'টেবিল দেখুন · এক্সপোর্ট';

  @override
  String get allOutlets => 'সব আউটলেট';

  @override
  String get showReportsFor => 'কোন আউটলেটের রিপোর্ট';

  @override
  String get shareCsv => 'CSV শেয়ার';

  @override
  String get sharePdf => 'PDF শেয়ার';

  @override
  String get reportTable => 'রিপোর্ট টেবিল';

  @override
  String rangeLabel(String from, String to) {
    return '$from – $to';
  }

  @override
  String get noSalesInPeriod => 'এই সময়ে এখনো বিক্রি নেই।';

  @override
  String get sizeCol => 'সাইজ';

  @override
  String get styleCol => 'স্টাইল';

  @override
  String get categoryCol => 'ক্যাটাগরি';

  @override
  String get methodCol => 'মাধ্যম';

  @override
  String get periodCol => 'সময়';

  @override
  String get shareCol => 'অংশ';

  @override
  String get exportFailed => 'এখানে শেয়ার করা যাচ্ছে না।';

  @override
  String get bkashLabel => 'বিকাশ';

  @override
  String offlineLastUpdated(String time) {
    return 'অফলাইন · সর্বশেষ আপডেট $time';
  }

  @override
  String get errTimeout => '১২ ঘণ্টা পর সাইন আউট হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get serverSettings => 'সার্ভার সেটিংস';

  @override
  String get serverSettingsHint => 'প্রতিটি ফোনে অ্যাডমিন একবার সেট করবেন।';

  @override
  String get serverAddress => 'সার্ভারের ঠিকানা';

  @override
  String get databaseName => 'ডাটাবেস';

  @override
  String get testConnection => 'সংযোগ পরীক্ষা করুন';

  @override
  String get testing => 'পরীক্ষা হচ্ছে…';

  @override
  String connectedTo(String version) {
    return 'সংযুক্ত · Odoo $version';
  }

  @override
  String get errNotHttps => 'https:// দিয়ে শুরু হওয়া ঠিকানা দিন';

  @override
  String get errUnreachable =>
      'এই সার্ভারে পৌঁছানো যাচ্ছে না। ঠিকানা ও সংযোগ দেখুন।';

  @override
  String get errNoDb => 'ডাটাবেসের নাম দিন।';

  @override
  String get serverSaved => 'সার্ভার সংরক্ষিত। ব্যবহার করতে সাইন ইন করুন।';

  @override
  String get demoServerNote =>
      'এই প্রিভিউতে ডেমো ডেটা। ঠিকানাটি Odoo বিল্ডের জন্য রাখা থাকবে।';

  @override
  String get adminPin => 'অ্যাডমিন পিন';

  @override
  String get wrongPin => 'ভুল পিন।';

  @override
  String get settingsLocked => 'এই বিল্ডে সার্ভার সেটিংস বন্ধ।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get openAction => 'খুলুন';

  @override
  String get errOfflineNoCopy =>
      'সংযোগ নেই, আর এই স্ক্রিনটি এখনও ফোনে সংরক্ষিত হয়নি।';

  @override
  String get errBlocked => 'এই ইউজার ব্লক করা আছে। অ্যাডমিনকে বলুন।';

  @override
  String get checkInFirst => 'আগে চেক ইন করুন, তারপর কাউন্টার খুলুন।';

  @override
  String get navStaff => 'স্টাফ';

  @override
  String get navUsers => 'ইউজার';

  @override
  String get attendance => 'হাজিরা';

  @override
  String get myAttendance => 'আমার হাজিরা';

  @override
  String get employees => 'কর্মচারী';

  @override
  String get checkIn => 'চেক ইন';

  @override
  String get checkOut => 'চেক আউট';

  @override
  String get staffCheckIn => 'স্টাফ চেক ইন';

  @override
  String get notCheckedIn => 'চেক ইন হয়নি';

  @override
  String inAt(String time) {
    return 'ইন $time';
  }

  @override
  String outAt(String time) {
    return 'আউট $time';
  }

  @override
  String shiftAt(String shift, String place) {
    return 'শিফট $shift · $place';
  }

  @override
  String shiftOnly(String shift) {
    return 'শিফট $shift';
  }

  @override
  String get noEmployeeLinked =>
      'আপনার লগইন এখনো কোনো কর্মচারীর সাথে যুক্ত নয়। অ্যাডমিনকে বলুন।';

  @override
  String get attendanceOffline => 'হাজিরার জন্য সংযোগ লাগবে।';

  @override
  String get attendanceFailed => 'হাজিরা সেভ হয়নি। আবার চেষ্টা করুন।';

  @override
  String checkedInAt(String name, String time) {
    return '$name চেক ইন $time';
  }

  @override
  String checkedOutAt(String name, String time) {
    return '$name চেক আউট $time';
  }

  @override
  String get tapYourName => 'আপনার নামে চাপুন';

  @override
  String staffN(int count) {
    return '$count জন';
  }

  @override
  String get staffUnit => 'জন';

  @override
  String get enterPin => '4 সংখ্যার হাজিরা পিন দিন';

  @override
  String get wrongPinTry => 'ভুল পিন। আবার দিন।';

  @override
  String get clearAll => 'মুছুন';

  @override
  String get deleteDigit => 'শেষ সংখ্যা মুছুন';

  @override
  String checkInAtTime(String time) {
    return '$time-এ চেক ইন';
  }

  @override
  String checkOutAtTime(String time) {
    return '$time-এ চেক আউট';
  }

  @override
  String get thisWeek => 'এই সপ্তাহ';

  @override
  String get thisMonth => 'এই মাস';

  @override
  String get lastMonth => 'গত মাস';

  @override
  String get stPresent => 'উপস্থিত';

  @override
  String get stOnTime => 'সময়মতো';

  @override
  String get stLate => 'দেরি';

  @override
  String stLateMin(int min) {
    return 'দেরি $min মিনিট';
  }

  @override
  String get stAbsent => 'অনুপস্থিত';

  @override
  String get stLeave => 'ছুটিতে';

  @override
  String get stOff => 'সাপ্তাহিক ছুটি';

  @override
  String get stPending => 'এখনো সময় হয়নি';

  @override
  String get stOffOrPending => 'ছুটি বা সময় হয়নি';

  @override
  String get noCheckIn => 'চেক ইন নেই';

  @override
  String get inOutHours => 'ইন · আউট · ঘণ্টা';

  @override
  String get inOut => 'ইন · আউট';

  @override
  String get daysUnit => 'দিন';

  @override
  String get workDays => 'কর্মদিবস';

  @override
  String daysN(int count) {
    return '$count দিন';
  }

  @override
  String get hoursWorked => 'কাজের ঘণ্টা';

  @override
  String hoursMin(int h, String m) {
    return '$hঘ $mমি';
  }

  @override
  String hoursShort(String h) {
    return '$h ঘণ্টা';
  }

  @override
  String get recentDays => 'সাম্প্রতিক দিন';

  @override
  String get tapDayHint => 'সময় দেখতে দিনে চাপুন';

  @override
  String get prevMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get staffToday => 'আজকের স্টাফ';

  @override
  String presentOf(int here, int all) {
    return '$all জনের মধ্যে $here জন উপস্থিত';
  }

  @override
  String get staffByOutlet => 'আউটলেট অনুযায়ী স্টাফ';

  @override
  String get presentToday => 'আজ উপস্থিত';

  @override
  String get searchStaff => 'নাম, ফোন বা কর্মচারী আইডি';

  @override
  String get noStaffFound => 'কোনো কর্মচারী পাওয়া যায়নি';

  @override
  String get noOutletSet => 'আউটলেট ঠিক করা নেই';

  @override
  String appRole(String role) {
    return 'অ্যাপ: $role';
  }

  @override
  String get appLogin => 'অ্যাপ লগইন আছে';

  @override
  String get noAppLogin => 'অ্যাপ লগইন নেই';

  @override
  String get edit => 'এডিট';

  @override
  String get change => 'বদলান';

  @override
  String get employeeId => 'কর্মচারী আইডি';

  @override
  String get jobPosition => 'পদ';

  @override
  String get outletLabel => 'আউটলেট';

  @override
  String get mobile => 'মোবাইল';

  @override
  String get joined => 'যোগদান';

  @override
  String get shift => 'শিফট';

  @override
  String get weeklyOff => 'সাপ্তাহিক ছুটি';

  @override
  String get managerLabel => 'ম্যানেজার';

  @override
  String get appAccess => 'অ্যাপ অ্যাক্সেস';

  @override
  String loginRoleLine(String login, String role) {
    return 'লগইন $login · $role';
  }

  @override
  String get noAppLoginHint => 'ইনি আউটলেটের ফোনে পিন দিয়ে চেক ইন করেন।';

  @override
  String get editEmployee => 'কর্মচারীর তথ্য এডিট';

  @override
  String get nameLabel => 'নাম';

  @override
  String get nameRequired => 'নাম দিন।';

  @override
  String get newPin => 'নতুন হাজিরা পিন (4 সংখ্যা)';

  @override
  String get newPinHint => 'খালি রাখলে আগের পিন থাকবে';

  @override
  String get pinFourDigits => 'পিন 4 সংখ্যার হতে হবে।';

  @override
  String get saved => 'সেভ হয়েছে।';

  @override
  String get saveFailed => 'সেভ হয়নি। সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get moveOutletNote => 'আজ থেকে হাজিরা নতুন আউটলেটে গণনা হবে।';

  @override
  String get usersTitle => 'ইউজার ও অ্যাক্সেস';

  @override
  String appUsersN(int count) {
    return '$count জন অ্যাপ ইউজার';
  }

  @override
  String get addUser => 'ইউজার যোগ';

  @override
  String get roleCashier => 'ক্যাশিয়ার';

  @override
  String get roleOutletManager => 'আউটলেট ম্যানেজার';

  @override
  String get rolePurchaseOfficer => 'পারচেজ অফিসার';

  @override
  String get roleManagement => 'ম্যানেজমেন্ট';

  @override
  String get roleAdmin => 'অ্যাডমিন';

  @override
  String get blocked => 'ব্লক করা';

  @override
  String get blockUser => 'ইউজার ব্লক করুন';

  @override
  String get unblockUser => 'ব্লক তুলে নিন';

  @override
  String blockAsk(String name) {
    return '$name-কে ব্লক করবেন? আর সাইন ইন করতে পারবেন না।';
  }

  @override
  String get userBlocked => 'ইউজার ব্লক হয়েছে।';

  @override
  String get userUnblocked => 'ইউজার আবার সাইন ইন করতে পারবেন।';

  @override
  String editAccess(String login) {
    return 'অ্যাক্সেস এডিট · $login';
  }

  @override
  String get roleLabel => 'ভূমিকা (নিচের সুইচ ঠিক করে)';

  @override
  String get outletsAllowed => 'যে আউটলেটে কাজ করতে পারবেন';

  @override
  String get pickOneOutlet => 'অন্তত একটি আউটলেট বাছুন।';

  @override
  String get groupSales => 'বিক্রি';

  @override
  String get groupStock => 'স্টক ও ক্রয়';

  @override
  String get groupStaff => 'রিপোর্ট ও স্টাফ';

  @override
  String get fnSell => 'বিক্রি ও পেমেন্ট নেওয়া';

  @override
  String get fnExchange => 'এক্সচেঞ্জ / ফেরত';

  @override
  String get fnRefund => 'এক্সচেঞ্জ ছাড়া টাকা ফেরত';

  @override
  String get fnRefundHint => 'বন্ধ থাকলে ম্যানেজারের অনুমতি লাগবে';

  @override
  String get fnCloseDay => 'দিন বন্ধ';

  @override
  String get fnViewStock => 'স্টক দেখা';

  @override
  String get fnReceive => 'মাল গ্রহণ (চালান)';

  @override
  String get fnPurchase => 'RFQ, PO ও ভেন্ডর বিল';

  @override
  String get fnReports => 'রিপোর্ট';

  @override
  String get fnOthersAttendance => 'অন্যদের হাজিরা';

  @override
  String get fnOthersAttendanceHint => 'নিজের হাজিরা সব সময় চালু';

  @override
  String get fnEmployeeDetails => 'কর্মচারীর তথ্য';

  @override
  String get fnUserAccess => 'ইউজার ও অ্যাক্সেস';

  @override
  String get nextSignInNote =>
      'ইউজার পরেরবার সাইন ইন করলে পরিবর্তন কার্যকর হবে।';

  @override
  String get ownAccessNote =>
      'নিজের অ্যাডমিন অ্যাক্সেস বাদ দেওয়া বা নিজেকে ব্লক করা যায় না।';

  @override
  String get adminOnlyNote => 'শুধু অ্যাডমিন এই ইউজার বদলাতে পারবেন।';

  @override
  String get loginTaken => 'এই ইউজারনেম আগে থেকেই আছে।';

  @override
  String get addonMissing =>
      'Odoo-তে অ্যাপের অ্যাক্সেস অ্যাড-অন নেই। আইটি-কে ইনস্টল করতে বলুন।';

  @override
  String get firstPassword => 'প্রথম পাসওয়ার্ড (অন্তত 8 অক্ষর)';

  @override
  String get passwordShort => 'অন্তত 8 অক্ষর দিন।';

  @override
  String get loginRequired => 'ফাঁকা ছাড়া ইউজারনেম দিন।';

  @override
  String get linkEmployee => 'কর্মচারী';

  @override
  String get linkEmployeeHint => 'লগইন হাজিরার সাথে যুক্ত হয়';

  @override
  String get notLinked => 'যুক্ত নয়';

  @override
  String get askManagerRefund =>
      'এক্সচেঞ্জ ছাড়া টাকা ফেরত শুধু ম্যানেজার দিতে পারেন।';

  @override
  String get other => 'অন্যান্য';

  @override
  String get paymentSplit => 'পেমেন্টের ভাগ';

  @override
  String get pairsByCategory => 'ক্যাটাগরি অনুযায়ী বিক্রি (জোড়া)';

  @override
  String get salesByOutlet => 'আউটলেট অনুযায়ী বিক্রি';

  @override
  String get takaSales => '৳ বিক্রি';

  @override
  String get takaReceived => '৳ গৃহীত';

  @override
  String get outletsWord => 'আউটলেট';

  @override
  String get nothingYet => 'এখনো দেখানোর কিছু নেই।';

  @override
  String get purchaseOrders => 'ক্রয় অর্ডার';

  @override
  String get changeOutlet => 'আউটলেট বদলান';

  @override
  String get purchasesBySupplier => 'সরবরাহকারী অনুযায়ী কেনা';

  @override
  String get takaPurchases => '৳ কেনা';

  @override
  String get stockByOutlet => 'আউটলেট অনুযায়ী স্টক';

  @override
  String get ordersWord => 'অর্ডার';

  @override
  String get purchasesTrend => 'কেনার ধারা';

  @override
  String staffAtOutletJobs(String staff, String jobs) {
    return '$staff · $jobs';
  }

  @override
  String get generateReport => 'রিপোর্ট তৈরি';

  @override
  String get generateReportHint =>
      'ধরন, তারিখ ও আউটলেট বেছে PDF বা CSV শেয়ার করুন';

  @override
  String get reportType => 'রিপোর্টের ধরন';

  @override
  String get rkSales => 'বিক্রির রিপোর্ট';

  @override
  String get rkPurchases => 'ক্রয়ের রিপোর্ট';

  @override
  String get rkStock => 'স্টক রিপোর্ট';

  @override
  String get rkAttendance => 'হাজিরার রিপোর্ট';

  @override
  String get rkSalesHint =>
      'বিক্রি, জোড়া, ক্যাটাগরি, পেমেন্ট মাধ্যম, বেশি বিক্রি';

  @override
  String get rkPurchasesHint =>
      'সরবরাহকারী অনুযায়ী কনফার্ম অর্ডার, চালান ও বিল নং সহ';

  @override
  String get rkStockHint => 'এখনকার জোড়া, কম ও শেষ সাইজ';

  @override
  String get rkAttendanceHint =>
      'জনপ্রতি উপস্থিত, দেরি, অনুপস্থিত, ছুটি ও ঘণ্টা';

  @override
  String get datesLabel => 'তারিখ';

  @override
  String get customDates => 'তারিখ বাছুন';

  @override
  String stockAsOf(String when) {
    return '$when পর্যন্ত স্টক';
  }

  @override
  String generatedAt(String when) {
    return 'তৈরি $when';
  }

  @override
  String get printReport => 'প্রিন্ট';

  @override
  String get summaryLabel => 'সারাংশ';

  @override
  String get byDay => 'দিন অনুযায়ী';

  @override
  String get byMonth => 'মাস অনুযায়ী';

  @override
  String get dateCol => 'তারিখ';

  @override
  String get outletCol => 'আউটলেট';

  @override
  String get amountCol => 'পরিমাণ (৳)';

  @override
  String get supplierCol => 'সরবরাহকারী';

  @override
  String get orderCol => 'অর্ডার';

  @override
  String get challanCol => 'চালান';

  @override
  String get billCol => 'বিল';

  @override
  String get statusCol => 'অবস্থা';

  @override
  String get avgOrder => 'গড় অর্ডার';

  @override
  String get nameCol => 'নাম';

  @override
  String get inCol => 'ইন';

  @override
  String get outCol => 'আউট';

  @override
  String get hoursCol => 'ঘণ্টা';

  @override
  String get sizesLowCol => 'কম সাইজ';

  @override
  String get sizesOutCol => 'শেষ সাইজ';

  @override
  String get costValue => 'ক্রয়মূল্যে দাম (৳)';

  @override
  String get stylesLabel => 'স্টাইল';

  @override
  String get stockByStyle => 'স্টাইল অনুযায়ী স্টক';

  @override
  String get notPrintedReport => 'প্রিন্টার খোলা যায়নি।';

  @override
  String get purchasesByOutlet => 'গন্তব্য অনুযায়ী কেনা';

  @override
  String get nothingInPeriod => 'এই সময়ে কিছু নেই।';

  @override
  String get typePairs => 'জোড়া টাইপ করুন';

  @override
  String get typePairsHint => 'প্রতি সাইজে কত জোড়া। না লাগলে খালি রাখুন।';

  @override
  String get sameForAll => 'সব সাইজে একই';

  @override
  String get keepRfq => 'RFQ রাখুন';

  @override
  String cancelRfqAsk(String name) {
    return '$name বাতিল করবেন? অ্যাপ থেকে ফেরানো যাবে না।';
  }

  @override
  String get rfqCancelled => 'RFQ বাতিল হয়েছে।';

  @override
  String get unsavedTitle => 'সেভ না করে বের হবেন?';

  @override
  String get unsavedBody => 'এই RFQ-এর পরিবর্তনগুলো থাকবে না।';

  @override
  String get leaveAction => 'বের হন';

  @override
  String get stayAction => 'থাকুন';

  @override
  String get billDate => 'বিলের তারিখ';

  @override
  String get billNoRequired => 'সরবরাহকারীর বিল নং দিন।';

  @override
  String billCreated(String ref) {
    return 'বিল $ref তৈরি হয়েছে।';
  }

  @override
  String get sharePo => 'PO শেয়ার';

  @override
  String get pickColour => 'রং বাছুন';

  @override
  String get searchStyles => 'স্টাইলের নাম বা কোড';

  @override
  String get pickStyleFirst => 'স্টাইল ও রং বাছুন';

  @override
  String get viewOnly => 'শুধু দেখা যাবে';

  @override
  String get receivedLegend => 'প্রতি সাইজের নিচে: গৃহীত জোড়া';

  @override
  String get rfqStep1 => 'সরবরাহকারী ও ডেলিভারি';

  @override
  String get rfqStep2 => 'স্টাইল ও জোড়া';

  @override
  String get stepDone => 'সম্পন্ন';

  @override
  String get rfqNeedSupplier => 'ধাপ ১: এগোতে সরবরাহকারী বাছুন।';

  @override
  String get rfqNeedDeliverTo => 'ধাপ ১: পণ্য কোথায় ডেলিভারি হবে তা বাছুন।';

  @override
  String get rfqNeedStyle => 'ধাপ ২: যে স্টাইল কিনবেন তা যোগ করুন।';

  @override
  String get rfqNeedPairs => 'ধাপ ২: প্রতি সাইজে কত জোড়া তা দিন।';

  @override
  String get rfqReady =>
      'ধাপ ৩: সরবরাহকারীকে RFQ পাঠান, অথবা পরে পাঠাতে ড্রাফট সেভ করুন।';

  @override
  String get saveDraft => 'ড্রাফট সেভ';

  @override
  String get chooseDeliverTo => 'ডেলিভারির জায়গা বাছুন';

  @override
  String rfqSentName(String name) {
    return 'RFQ $name পাঠানো হয়েছে।';
  }

  @override
  String rfqDraftSaved(String name) {
    return 'RFQ $name ড্রাফট হিসেবে সেভ হয়েছে।';
  }

  @override
  String rfqSentNoShare(String name) {
    return 'RFQ $name পাঠানো হিসেবে চিহ্নিত হয়েছে। PDF এখানে শেয়ার করা যাচ্ছে না।';
  }

  @override
  String get rcvStep1 => 'সরবরাহকারীর চালান';

  @override
  String get rcvStep1Hint => 'পণ্যের সঙ্গে আসা চালানের কাগজে নম্বরটি আছে।';

  @override
  String get rcvStep2 => 'কত জোড়া এসেছে গুনুন';

  @override
  String get rcvStep2Hint =>
      'প্রতি জোড়া স্ক্যান করুন, অথবা − ও + দিয়ে সাইজ ধরে গুনুন।';

  @override
  String get allArrived => 'সব জোড়া এসেছে';

  @override
  String get allOfStyle => 'সব এসেছে';

  @override
  String get enterChallan => 'চালান নং দিন';

  @override
  String get rcvNeedChallan => 'ধাপ ১: এগোতে সরবরাহকারীর চালান নং দিন।';

  @override
  String get rcvNeedPairs => 'ধাপ ২: এগোতে অন্তত এক জোড়া গুনুন।';

  @override
  String rcvReadyFull(String po) {
    return 'ধাপ ৩: নিশ্চিত করুন। $po-এর সব জোড়া এসেছে।';
  }

  @override
  String rcvReadyShort(int count, String po) {
    return 'ধাপ ৩: নিশ্চিত করুন। $count জোড়া কম, এগুলো $po-এ ব্যাকঅর্ডার হিসেবে খোলা থাকবে।';
  }

  @override
  String rcvDone(int count, String place) {
    return '$place-এর স্টকে $count জোড়া যোগ হয়েছে।';
  }
}
