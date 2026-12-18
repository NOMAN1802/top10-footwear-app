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
      'cashier, manager, purchase অথবা management · পাসওয়ার্ড 1234';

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
  String get counterClosedHint =>
      'কাউন্টার এখনো খোলা হয়নি। ওপেনিং ক্যাশ পরের বিল্ডে আসবে।';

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
  String shortNote(int count, String po) {
    return '$count জোড়া কম এসেছে। এগুলো $po-এ ব্যাকঅর্ডার হিসেবে খোলা থাকবে।';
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
  String get challanRequired => 'নিশ্চিত করতে সরবরাহকারীর চালান নং দিন।';

  @override
  String get receivedOk => 'গ্রহণ নিশ্চিত হয়েছে। স্টক আপডেট হয়েছে।';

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
  String get rfqSent => 'RFQ পাঠানো হয়েছে।';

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
}
