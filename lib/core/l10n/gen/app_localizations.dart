import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'[BRAND NAME] Footwear'**
  String get brandName;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInHint.
  ///
  /// In en, this message translates to:
  /// **'Use your outlet username and password.'**
  String get signInHint;

  /// No description provided for @pickOutlet.
  ///
  /// In en, this message translates to:
  /// **'Choose outlet'**
  String get pickOutlet;

  /// No description provided for @pickOutletHint.
  ///
  /// In en, this message translates to:
  /// **'You can work at these outlets.'**
  String get pickOutletHint;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @errBadCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get errBadCredentials;

  /// No description provided for @errNoOutlet.
  ///
  /// In en, this message translates to:
  /// **'No outlet is set up for this user. Ask head office.'**
  String get errNoOutlet;

  /// No description provided for @errExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again. Unsent bills are kept.'**
  String get errExpired;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check the internet and try again.'**
  String get errNetwork;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @demoUsers.
  ///
  /// In en, this message translates to:
  /// **'Demo users (mock data)'**
  String get demoUsers;

  /// No description provided for @demoUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a login to fill it in, then tap Sign in. Attendance PIN: 1234'**
  String get demoUsersHint;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this screen'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @navPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get navPurchase;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @counter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counter;

  /// No description provided for @counterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get counterOpen;

  /// No description provided for @counterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get counterClosed;

  /// No description provided for @counterClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Count the opening cash, then open the counter.'**
  String get counterClosedHint;

  /// No description provided for @openedAt.
  ///
  /// In en, this message translates to:
  /// **'Opened {time} · opening cash {cash}'**
  String openedAt(String time, String cash);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @salesInclVat.
  ///
  /// In en, this message translates to:
  /// **'Sales incl. VAT'**
  String get salesInclVat;

  /// No description provided for @bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// No description provided for @pairsSold.
  ///
  /// In en, this message translates to:
  /// **'Pairs sold'**
  String get pairsSold;

  /// No description provided for @avgBill.
  ///
  /// In en, this message translates to:
  /// **'Avg. bill'**
  String get avgBill;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @sizesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 size} other{{count} sizes}}'**
  String sizesCount(int count);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get outOfStock;

  /// No description provided for @pairsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 left} other{{count} left}}'**
  String pairsLeft(int count);

  /// No description provided for @salesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesTitle;

  /// No description provided for @billsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String billsCount(int count);

  /// No description provided for @searchBills.
  ///
  /// In en, this message translates to:
  /// **'Bill no. or phone'**
  String get searchBills;

  /// No description provided for @noBills.
  ///
  /// In en, this message translates to:
  /// **'No bills yet today'**
  String get noBills;

  /// No description provided for @pairsN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pair} other{{count} pairs}}'**
  String pairsN(int count);

  /// No description provided for @tagExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get tagExchange;

  /// No description provided for @tagReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get tagReturn;

  /// No description provided for @stockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTitle;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @lowStockOnly.
  ///
  /// In en, this message translates to:
  /// **'Low stock only'**
  String get lowStockOnly;

  /// No description provided for @sizeRange.
  ///
  /// In en, this message translates to:
  /// **'Sizes {range}'**
  String sizeRange(String range);

  /// No description provided for @sizesOut.
  ///
  /// In en, this message translates to:
  /// **'{count} out'**
  String sizesOut(int count);

  /// No description provided for @sizesLow.
  ///
  /// In en, this message translates to:
  /// **'{count} low'**
  String sizesLow(int count);

  /// No description provided for @noStyles.
  ///
  /// In en, this message translates to:
  /// **'No styles match'**
  String get noStyles;

  /// No description provided for @purchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchaseTitle;

  /// No description provided for @purchaseMeta.
  ///
  /// In en, this message translates to:
  /// **'Buying from suppliers'**
  String get purchaseMeta;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get filterOpen;

  /// No description provided for @filterRfqs.
  ///
  /// In en, this message translates to:
  /// **'RFQs'**
  String get filterRfqs;

  /// No description provided for @filterToReceive.
  ///
  /// In en, this message translates to:
  /// **'To receive'**
  String get filterToReceive;

  /// No description provided for @filterToBill.
  ///
  /// In en, this message translates to:
  /// **'To bill'**
  String get filterToBill;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// No description provided for @badgeRfq.
  ///
  /// In en, this message translates to:
  /// **'RFQ'**
  String get badgeRfq;

  /// No description provided for @badgeRfqSent.
  ///
  /// In en, this message translates to:
  /// **'RFQ sent'**
  String get badgeRfqSent;

  /// No description provided for @badgeToReceive.
  ///
  /// In en, this message translates to:
  /// **'PO · to receive'**
  String get badgeToReceive;

  /// No description provided for @badgePartlyReceived.
  ///
  /// In en, this message translates to:
  /// **'Partly received'**
  String get badgePartlyReceived;

  /// No description provided for @badgeToBill.
  ///
  /// In en, this message translates to:
  /// **'Received · to bill'**
  String get badgeToBill;

  /// No description provided for @badgeBilled.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get badgeBilled;

  /// No description provided for @badgeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get badgeCancelled;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}'**
  String expected(String date);

  /// No description provided for @challan.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get challan;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get noOrders;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @period7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get period7;

  /// No description provided for @period30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get period30;

  /// No description provided for @period12m.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get period12m;

  /// No description provided for @chartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get chartsTitle;

  /// No description provided for @chartsComing.
  ///
  /// In en, this message translates to:
  /// **'Sales trend, purchases vs sales, size curve, categories, best sellers and payment split come in the Reports phase.'**
  String get chartsComing;

  /// No description provided for @oneSize.
  ///
  /// In en, this message translates to:
  /// **'One size'**
  String get oneSize;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @soFarSuffix.
  ///
  /// In en, this message translates to:
  /// **' (so far)'**
  String get soFarSuffix;

  /// No description provided for @salesByMethod.
  ///
  /// In en, this message translates to:
  /// **'Sales by payment method'**
  String get salesByMethod;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @nagad.
  ///
  /// In en, this message translates to:
  /// **'Nagad'**
  String get nagad;

  /// No description provided for @lowStockHeading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sizes running low} =1{Out or running low · 1 size} other{Out or running low · {count} sizes}}'**
  String lowStockHeading(int count);

  /// No description provided for @waitingToSync.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill is saved on this phone and waiting to sync.} other{{count} bills are saved on this phone and waiting to sync.}}'**
  String waitingToSync(int count);

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @closeDay.
  ///
  /// In en, this message translates to:
  /// **'Close day'**
  String get closeDay;

  /// No description provided for @openCounter.
  ///
  /// In en, this message translates to:
  /// **'Open counter'**
  String get openCounter;

  /// No description provided for @openCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the counter'**
  String get openCounterTitle;

  /// No description provided for @openCounterHint.
  ///
  /// In en, this message translates to:
  /// **'Count the cash in the drawer before the first sale.'**
  String get openCounterHint;

  /// No description provided for @openingCash.
  ///
  /// In en, this message translates to:
  /// **'Opening cash'**
  String get openingCash;

  /// No description provided for @exchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange · bill {bill}'**
  String exchangeTitle(String bill);

  /// No description provided for @searchStylesHint.
  ///
  /// In en, this message translates to:
  /// **'Style, code or barcode'**
  String get searchStylesHint;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get find;

  /// No description provided for @barcodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No pair with barcode {code}'**
  String barcodeNotFound(String code);

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added: {item}'**
  String addedToCart(String item);

  /// No description provided for @noPairsLeft.
  ///
  /// In en, this message translates to:
  /// **'No pairs left in this size'**
  String get noPairsLeft;

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// No description provided for @sizeEu.
  ///
  /// In en, this message translates to:
  /// **'Size (EU)'**
  String get sizeEu;

  /// No description provided for @chooseSize.
  ///
  /// In en, this message translates to:
  /// **'Choose a size'**
  String get chooseSize;

  /// No description provided for @addSizeToCart.
  ///
  /// In en, this message translates to:
  /// **'Add size {size} to cart'**
  String addSizeToCart(String size);

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @soldOut.
  ///
  /// In en, this message translates to:
  /// **'out'**
  String get soldOut;

  /// No description provided for @nLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String nLeft(int count);

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap a style or scan a barcode to add pairs.'**
  String get cartEmpty;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer phone'**
  String get customerPhone;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @sizeN.
  ///
  /// In en, this message translates to:
  /// **'Size {size}'**
  String sizeN(String size);

  /// No description provided for @oneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get oneLess;

  /// No description provided for @oneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get oneMore;

  /// No description provided for @totalInclVat.
  ///
  /// In en, this message translates to:
  /// **'Total {total} incl. VAT {vat}'**
  String totalInclVat(String total, String vat);

  /// No description provided for @chargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Charge {amount}'**
  String chargeAmount(String amount);

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund {amount}'**
  String refundAmount(String amount);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundTitle;

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get amountDue;

  /// No description provided for @refundDue.
  ///
  /// In en, this message translates to:
  /// **'Refund due'**
  String get refundDue;

  /// No description provided for @changeToGive.
  ///
  /// In en, this message translates to:
  /// **'Change to give'**
  String get changeToGive;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refunded;

  /// No description provided for @paymentHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a method to add the remaining amount. A bill can be split across methods.'**
  String get paymentHint;

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add payment'**
  String get addPayment;

  /// No description provided for @refundWith.
  ///
  /// In en, this message translates to:
  /// **'Refund with'**
  String get refundWith;

  /// No description provided for @cashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get cashReceived;

  /// No description provided for @exact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get exact;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @trxId.
  ///
  /// In en, this message translates to:
  /// **'TrxID'**
  String get trxId;

  /// No description provided for @enterTrxId.
  ///
  /// In en, this message translates to:
  /// **'Enter the TrxID'**
  String get enterTrxId;

  /// No description provided for @collectMore.
  ///
  /// In en, this message translates to:
  /// **'Collect ৳ {amount} more'**
  String collectMore(String amount);

  /// No description provided for @confirmAndPrint.
  ///
  /// In en, this message translates to:
  /// **'Confirm & print'**
  String get confirmAndPrint;

  /// No description provided for @confirmRefund.
  ///
  /// In en, this message translates to:
  /// **'Confirm refund & print'**
  String get confirmRefund;

  /// No description provided for @chooseRefundMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose how to refund'**
  String get chooseRefundMethod;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// No description provided for @billNotFound.
  ///
  /// In en, this message translates to:
  /// **'Bill not found'**
  String get billNotFound;

  /// No description provided for @billTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill}'**
  String billTitle(String bill);

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @paidChange.
  ///
  /// In en, this message translates to:
  /// **'Paid · change {amount}'**
  String paidChange(String amount);

  /// No description provided for @refundedAmount.
  ///
  /// In en, this message translates to:
  /// **'Refunded {amount}'**
  String refundedAmount(String amount);

  /// No description provided for @billSaved.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill} saved'**
  String billSaved(String bill);

  /// No description provided for @billSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill} saved on this phone · will sync'**
  String billSavedOffline(String bill);

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @printAgain.
  ///
  /// In en, this message translates to:
  /// **'Print again'**
  String get printAgain;

  /// No description provided for @sendBySms.
  ///
  /// In en, this message translates to:
  /// **'Send by SMS'**
  String get sendBySms;

  /// No description provided for @printerNote.
  ///
  /// In en, this message translates to:
  /// **'Prints on the outlet printer ({printer}).'**
  String printerNote(String printer);

  /// No description provided for @printedOn.
  ///
  /// In en, this message translates to:
  /// **'Sent to {printer}.'**
  String printedOn(String printer);

  /// No description provided for @notPrinted.
  ///
  /// In en, this message translates to:
  /// **'Not printed. Check the printer is on the same Wi-Fi, then print again.'**
  String get notPrinted;

  /// No description provided for @shareUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sharing isn\'t available here.'**
  String get shareUnavailable;

  /// No description provided for @exchangeReturn.
  ///
  /// In en, this message translates to:
  /// **'Exchange / return'**
  String get exchangeReturn;

  /// No description provided for @nextCustomer.
  ///
  /// In en, this message translates to:
  /// **'Next customer'**
  String get nextCustomer;

  /// No description provided for @returnHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the pairs coming back.'**
  String get returnHint;

  /// No description provided for @returnOnly.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnOnly;

  /// No description provided for @exchangePickNew.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get exchangePickNew;

  /// No description provided for @todayDate.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayDate(String date);

  /// No description provided for @allBills.
  ///
  /// In en, this message translates to:
  /// **'All bills'**
  String get allBills;

  /// No description provided for @exchanges.
  ///
  /// In en, this message translates to:
  /// **'Exchanges'**
  String get exchanges;

  /// No description provided for @returnsChip.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returnsChip;

  /// No description provided for @waitingSyncTag.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get waitingSyncTag;

  /// No description provided for @refundVia.
  ///
  /// In en, this message translates to:
  /// **'{methods} refund'**
  String refundVia(String methods);

  /// No description provided for @closeDayMeta.
  ///
  /// In en, this message translates to:
  /// **'{counter} · opened {time} by {user}'**
  String closeDayMeta(String counter, String time, String user);

  /// No description provided for @pairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs'**
  String get pairs;

  /// No description provided for @salesTk.
  ///
  /// In en, this message translates to:
  /// **'Sales (৳)'**
  String get salesTk;

  /// No description provided for @paymentsByMethod.
  ///
  /// In en, this message translates to:
  /// **'Payments by method'**
  String get paymentsByMethod;

  /// No description provided for @cashInDrawer.
  ///
  /// In en, this message translates to:
  /// **'Cash in drawer'**
  String get cashInDrawer;

  /// No description provided for @plusCashSales.
  ///
  /// In en, this message translates to:
  /// **'+ Cash sales'**
  String get plusCashSales;

  /// No description provided for @minusCashRefunds.
  ///
  /// In en, this message translates to:
  /// **'− Cash refunds'**
  String get minusCashRefunds;

  /// No description provided for @expectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expectedCash;

  /// No description provided for @counted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get counted;

  /// No description provided for @countedCash.
  ///
  /// In en, this message translates to:
  /// **'Counted cash'**
  String get countedCash;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @tenLess.
  ///
  /// In en, this message translates to:
  /// **'10 taka less'**
  String get tenLess;

  /// No description provided for @tenMore.
  ///
  /// In en, this message translates to:
  /// **'10 taka more'**
  String get tenMore;

  /// No description provided for @reasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason for the difference (required)'**
  String get reasonRequired;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. short change on bill DH1-0011'**
  String get reasonHint;

  /// No description provided for @closeWarn.
  ///
  /// In en, this message translates to:
  /// **'No more sales can be added to today after closing.'**
  String get closeWarn;

  /// No description provided for @closeWaitSync.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill is still waiting to sync. Connect to the internet first.} other{{count} bills are still waiting to sync. Connect to the internet first.}}'**
  String closeWaitSync(int count);

  /// No description provided for @closeAndSignOut.
  ///
  /// In en, this message translates to:
  /// **'Close day & sign out'**
  String get closeAndSignOut;

  /// No description provided for @sendWaiting.
  ///
  /// In en, this message translates to:
  /// **'Send {count} waiting bills'**
  String sendWaiting(int count);

  /// No description provided for @syncedN.
  ///
  /// In en, this message translates to:
  /// **'{count} bills sent'**
  String syncedN(int count);

  /// No description provided for @demoOffline.
  ///
  /// In en, this message translates to:
  /// **'Simulate offline (demo)'**
  String get demoOffline;

  /// No description provided for @demoOfflineOn.
  ///
  /// In en, this message translates to:
  /// **'Demo: the server is now unreachable. New bills stay on this phone.'**
  String get demoOfflineOn;

  /// No description provided for @demoOfflineOff.
  ///
  /// In en, this message translates to:
  /// **'Demo: back online. Waiting bills were sent.'**
  String get demoOfflineOff;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get torch;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available. Type the barcode instead.'**
  String get cameraUnavailable;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point at the barcode on the shoe box'**
  String get scanHint;

  /// No description provided for @typeBarcodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get typeBarcodeInstead;

  /// No description provided for @receiveGoods.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receiveGoods;

  /// No description provided for @stylesN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 style} other{{count} styles}}'**
  String stylesN(int count);

  /// No description provided for @coloursN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 colour} other{{count} colours}}'**
  String coloursN(int count);

  /// No description provided for @sizesLowLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 size low} other{{count} sizes low}}'**
  String sizesLowLong(int count);

  /// No description provided for @freeSize.
  ///
  /// In en, this message translates to:
  /// **'Free size'**
  String get freeSize;

  /// No description provided for @pairsWord.
  ///
  /// In en, this message translates to:
  /// **'pairs'**
  String get pairsWord;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @pairsHere.
  ///
  /// In en, this message translates to:
  /// **'Pairs here'**
  String get pairsHere;

  /// No description provided for @sold30.
  ///
  /// In en, this message translates to:
  /// **'Sold (30 days)'**
  String get sold30;

  /// No description provided for @stockByColourSize.
  ///
  /// In en, this message translates to:
  /// **'Stock by colour and size'**
  String get stockByColourSize;

  /// No description provided for @tapASize.
  ///
  /// In en, this message translates to:
  /// **'tap a size'**
  String get tapASize;

  /// No description provided for @legendOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get legendOut;

  /// No description provided for @legendLow.
  ///
  /// In en, this message translates to:
  /// **'1–2 left'**
  String get legendLow;

  /// No description provided for @variantHeading.
  ///
  /// In en, this message translates to:
  /// **'{color} · size {size}'**
  String variantHeading(String color, String size);

  /// No description provided for @sameAtOtherOutlets.
  ///
  /// In en, this message translates to:
  /// **'Same colour and size at other outlets'**
  String get sameAtOtherOutlets;

  /// No description provided for @sellSize.
  ///
  /// In en, this message translates to:
  /// **'Sell size {size} · {color}'**
  String sellSize(String size, String color);

  /// No description provided for @pickASizeAbove.
  ///
  /// In en, this message translates to:
  /// **'Tap a size above to see other outlets'**
  String get pickASizeAbove;

  /// No description provided for @newRfq.
  ///
  /// In en, this message translates to:
  /// **'New RFQ'**
  String get newRfq;

  /// No description provided for @searchPoHint.
  ///
  /// In en, this message translates to:
  /// **'PO no., supplier or challan no.'**
  String get searchPoHint;

  /// No description provided for @documentsN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String documentsN(int count);

  /// No description provided for @rfqTitle.
  ///
  /// In en, this message translates to:
  /// **'RFQ {name}'**
  String rfqTitle(String name);

  /// No description provided for @poTitle.
  ///
  /// In en, this message translates to:
  /// **'PO {name}'**
  String poTitle(String name);

  /// No description provided for @supplierTo.
  ///
  /// In en, this message translates to:
  /// **'{supplier} · to {outlet}'**
  String supplierTo(String supplier, String outlet);

  /// No description provided for @stageRfq.
  ///
  /// In en, this message translates to:
  /// **'RFQ'**
  String get stageRfq;

  /// No description provided for @stagePo.
  ///
  /// In en, this message translates to:
  /// **'PO'**
  String get stagePo;

  /// No description provided for @stageChallan.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get stageChallan;

  /// No description provided for @stageBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get stageBill;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @supplierQuotation.
  ///
  /// In en, this message translates to:
  /// **'Supplier quotation'**
  String get supplierQuotation;

  /// No description provided for @expectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expectedLabel;

  /// No description provided for @deliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get deliverTo;

  /// No description provided for @challanNo.
  ///
  /// In en, this message translates to:
  /// **'Challan no.'**
  String get challanNo;

  /// No description provided for @chooseSupplier.
  ///
  /// In en, this message translates to:
  /// **'Choose supplier'**
  String get chooseSupplier;

  /// No description provided for @perPair.
  ///
  /// In en, this message translates to:
  /// **'{price} / pair'**
  String perPair(String price);

  /// No description provided for @sizeRunHint.
  ///
  /// In en, this message translates to:
  /// **'Size run · tap a size to add one pair, hold to take one off'**
  String get sizeRunHint;

  /// No description provided for @thisLine.
  ///
  /// In en, this message translates to:
  /// **'This line'**
  String get thisLine;

  /// No description provided for @addStyle.
  ///
  /// In en, this message translates to:
  /// **'Add style'**
  String get addStyle;

  /// No description provided for @colourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colourLabel;

  /// No description provided for @costPerPair.
  ///
  /// In en, this message translates to:
  /// **'Cost per pair'**
  String get costPerPair;

  /// No description provided for @untaxed.
  ///
  /// In en, this message translates to:
  /// **'Untaxed'**
  String get untaxed;

  /// No description provided for @vatPct.
  ///
  /// In en, this message translates to:
  /// **'VAT {rate}%'**
  String vatPct(String rate);

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @rfqHelper.
  ///
  /// In en, this message translates to:
  /// **'Edit sizes and prices, then send the RFQ to the supplier.'**
  String get rfqHelper;

  /// No description provided for @sentHelper.
  ///
  /// In en, this message translates to:
  /// **'Update prices from the supplier\'s quotation, then confirm the order.'**
  String get sentHelper;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get confirmOrder;

  /// No description provided for @sendRfq.
  ///
  /// In en, this message translates to:
  /// **'Send RFQ'**
  String get sendRfq;

  /// No description provided for @shareRfq.
  ///
  /// In en, this message translates to:
  /// **'Share RFQ'**
  String get shareRfq;

  /// No description provided for @cancelRfq.
  ///
  /// In en, this message translates to:
  /// **'Cancel RFQ'**
  String get cancelRfq;

  /// No description provided for @receiveGoodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive goods'**
  String get receiveGoodsTitle;

  /// No description provided for @createBill.
  ///
  /// In en, this message translates to:
  /// **'Create bill'**
  String get createBill;

  /// No description provided for @toApproveNote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a purchase manager to approve this order.'**
  String get toApproveNote;

  /// No description provided for @billPosted.
  ///
  /// In en, this message translates to:
  /// **'Bill {ref} posted'**
  String billPosted(String ref);

  /// No description provided for @supplierBillNo.
  ///
  /// In en, this message translates to:
  /// **'Supplier bill no.'**
  String get supplierBillNo;

  /// No description provided for @billAmount.
  ///
  /// In en, this message translates to:
  /// **'Bill amount'**
  String get billAmount;

  /// No description provided for @billHelper.
  ///
  /// In en, this message translates to:
  /// **'Bills the {count} pairs received and not yet billed.'**
  String billHelper(int count);

  /// No description provided for @supplierChallanNo.
  ///
  /// In en, this message translates to:
  /// **'Supplier challan no.'**
  String get supplierChallanNo;

  /// No description provided for @scanNextPair.
  ///
  /// In en, this message translates to:
  /// **'Scan next pair'**
  String get scanNextPair;

  /// No description provided for @pairsReceivedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pairs received'**
  String pairsReceivedOf(int done, int total);

  /// No description provided for @toPlace.
  ///
  /// In en, this message translates to:
  /// **'to {name}'**
  String toPlace(String name);

  /// No description provided for @validateReceipt.
  ///
  /// In en, this message translates to:
  /// **'Validate receipt ({count})'**
  String validateReceipt(int count);

  /// No description provided for @notOnPo.
  ///
  /// In en, this message translates to:
  /// **'This pair is not on {po}.'**
  String notOnPo(String po);

  /// No description provided for @alreadyFull.
  ///
  /// In en, this message translates to:
  /// **'All pairs of this size are already counted.'**
  String get alreadyFull;

  /// No description provided for @purchaseError.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Check the connection and try again.'**
  String get purchaseError;

  /// No description provided for @purchaseNotEditable.
  ///
  /// In en, this message translates to:
  /// **'This order was already confirmed elsewhere. Reloaded.'**
  String get purchaseNotEditable;

  /// No description provided for @addAStyleToStart.
  ///
  /// In en, this message translates to:
  /// **'Add a style to start.'**
  String get addAStyleToStart;

  /// No description provided for @rfqSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get rfqSaved;

  /// No description provided for @poConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed.'**
  String get poConfirmed;

  /// No description provided for @receivedSoFar.
  ///
  /// In en, this message translates to:
  /// **'{count} already received'**
  String receivedSoFar(int count);

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get nothingHere;

  /// No description provided for @expectedOn.
  ///
  /// In en, this message translates to:
  /// **'expected {date}'**
  String expectedOn(String date);

  /// No description provided for @salesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesLabel;

  /// No description provided for @purchasesLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesLabel;

  /// No description provided for @salesTrend.
  ///
  /// In en, this message translates to:
  /// **'Sales trend'**
  String get salesTrend;

  /// No description provided for @purchasesVsSales.
  ///
  /// In en, this message translates to:
  /// **'Purchases vs sales'**
  String get purchasesVsSales;

  /// No description provided for @pairsBySize.
  ///
  /// In en, this message translates to:
  /// **'Pairs sold by size'**
  String get pairsBySize;

  /// No description provided for @salesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Sales by category'**
  String get salesByCategory;

  /// No description provided for @bestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best-selling styles'**
  String get bestSellers;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethods;

  /// No description provided for @shareOfSales.
  ///
  /// In en, this message translates to:
  /// **'share of sales'**
  String get shareOfSales;

  /// No description provided for @pairsUnit.
  ///
  /// In en, this message translates to:
  /// **'pairs'**
  String get pairsUnit;

  /// No description provided for @tapBarHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar for the exact figure'**
  String get tapBarHint;

  /// No description provided for @viewAsTable.
  ///
  /// In en, this message translates to:
  /// **'View as table · export'**
  String get viewAsTable;

  /// No description provided for @allOutlets.
  ///
  /// In en, this message translates to:
  /// **'All outlets'**
  String get allOutlets;

  /// No description provided for @showReportsFor.
  ///
  /// In en, this message translates to:
  /// **'Show reports for'**
  String get showReportsFor;

  /// No description provided for @shareCsv.
  ///
  /// In en, this message translates to:
  /// **'Share CSV'**
  String get shareCsv;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdf;

  /// No description provided for @reportTable.
  ///
  /// In en, this message translates to:
  /// **'Report table'**
  String get reportTable;

  /// No description provided for @rangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String rangeLabel(String from, String to);

  /// No description provided for @noSalesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period yet.'**
  String get noSalesInPeriod;

  /// No description provided for @sizeCol.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeCol;

  /// No description provided for @styleCol.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get styleCol;

  /// No description provided for @categoryCol.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryCol;

  /// No description provided for @methodCol.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get methodCol;

  /// No description provided for @periodCol.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodCol;

  /// No description provided for @shareCol.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareCol;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing isn\'t available here.'**
  String get exportFailed;

  /// No description provided for @bkashLabel.
  ///
  /// In en, this message translates to:
  /// **'bKash'**
  String get bkashLabel;

  /// No description provided for @offlineLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Offline · last updated {time}'**
  String offlineLastUpdated(String time);

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'You were signed out after 12 hours. Please sign in again.'**
  String get errTimeout;

  /// No description provided for @serverSettings.
  ///
  /// In en, this message translates to:
  /// **'Server settings'**
  String get serverSettings;

  /// No description provided for @serverSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Set once on each phone by the admin.'**
  String get serverSettingsHint;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @databaseName.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get databaseName;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @testing.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get testing;

  /// No description provided for @connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected · Odoo {version}'**
  String connectedTo(String version);

  /// No description provided for @errNotHttps.
  ///
  /// In en, this message translates to:
  /// **'Use an address that starts with https://'**
  String get errNotHttps;

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach this server. Check the address and the connection.'**
  String get errUnreachable;

  /// No description provided for @errNoDb.
  ///
  /// In en, this message translates to:
  /// **'Enter the database name.'**
  String get errNoDb;

  /// No description provided for @serverSaved.
  ///
  /// In en, this message translates to:
  /// **'Server saved. Sign in to use it.'**
  String get serverSaved;

  /// No description provided for @demoServerNote.
  ///
  /// In en, this message translates to:
  /// **'This preview uses demo data. The address is kept for the Odoo build.'**
  String get demoServerNote;

  /// No description provided for @adminPin.
  ///
  /// In en, this message translates to:
  /// **'Admin PIN'**
  String get adminPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN.'**
  String get wrongPin;

  /// No description provided for @settingsLocked.
  ///
  /// In en, this message translates to:
  /// **'Server settings are locked in this build.'**
  String get settingsLocked;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @openAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openAction;

  /// No description provided for @errOfflineNoCopy.
  ///
  /// In en, this message translates to:
  /// **'No connection, and this screen hasn\'t been saved on this phone yet.'**
  String get errOfflineNoCopy;

  /// No description provided for @errBlocked.
  ///
  /// In en, this message translates to:
  /// **'This user is blocked. Ask the admin.'**
  String get errBlocked;

  /// No description provided for @checkInFirst.
  ///
  /// In en, this message translates to:
  /// **'Check in first, then open the counter.'**
  String get checkInFirst;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @myAttendance.
  ///
  /// In en, this message translates to:
  /// **'My attendance'**
  String get myAttendance;

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @staffCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Staff check-in'**
  String get staffCheckIn;

  /// No description provided for @notCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in'**
  String get notCheckedIn;

  /// No description provided for @inAt.
  ///
  /// In en, this message translates to:
  /// **'In {time}'**
  String inAt(String time);

  /// No description provided for @outAt.
  ///
  /// In en, this message translates to:
  /// **'Out {time}'**
  String outAt(String time);

  /// No description provided for @shiftAt.
  ///
  /// In en, this message translates to:
  /// **'Shift {shift} · {place}'**
  String shiftAt(String shift, String place);

  /// No description provided for @shiftOnly.
  ///
  /// In en, this message translates to:
  /// **'Shift {shift}'**
  String shiftOnly(String shift);

  /// No description provided for @noEmployeeLinked.
  ///
  /// In en, this message translates to:
  /// **'Your login isn\'t linked to an employee yet. Ask the admin.'**
  String get noEmployeeLinked;

  /// No description provided for @attendanceOffline.
  ///
  /// In en, this message translates to:
  /// **'Attendance needs a connection.'**
  String get attendanceOffline;

  /// No description provided for @attendanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the attendance. Try again.'**
  String get attendanceFailed;

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in at {time}'**
  String checkedInAt(String name, String time);

  /// No description provided for @checkedOutAt.
  ///
  /// In en, this message translates to:
  /// **'{name} checked out at {time}'**
  String checkedOutAt(String name, String time);

  /// No description provided for @tapYourName.
  ///
  /// In en, this message translates to:
  /// **'Tap your name'**
  String get tapYourName;

  /// No description provided for @staffN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 staff} other{{count} staff}}'**
  String staffN(int count);

  /// No description provided for @staffUnit.
  ///
  /// In en, this message translates to:
  /// **'staff'**
  String get staffUnit;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4-digit attendance PIN'**
  String get enterPin;

  /// No description provided for @wrongPinTry.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get wrongPinTry;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @deleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get deleteDigit;

  /// No description provided for @checkInAtTime.
  ///
  /// In en, this message translates to:
  /// **'Check in at {time}'**
  String checkInAtTime(String time);

  /// No description provided for @checkOutAtTime.
  ///
  /// In en, this message translates to:
  /// **'Check out at {time}'**
  String checkOutAtTime(String time);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @stPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get stPresent;

  /// No description provided for @stOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get stOnTime;

  /// No description provided for @stLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get stLate;

  /// No description provided for @stLateMin.
  ///
  /// In en, this message translates to:
  /// **'Late {min} min'**
  String stLateMin(int min);

  /// No description provided for @stAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get stAbsent;

  /// No description provided for @stLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get stLeave;

  /// No description provided for @stOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get stOff;

  /// No description provided for @stPending.
  ///
  /// In en, this message translates to:
  /// **'Not due yet'**
  String get stPending;

  /// No description provided for @stOffOrPending.
  ///
  /// In en, this message translates to:
  /// **'Off or not due yet'**
  String get stOffOrPending;

  /// No description provided for @noCheckIn.
  ///
  /// In en, this message translates to:
  /// **'No check-in'**
  String get noCheckIn;

  /// No description provided for @inOutHours.
  ///
  /// In en, this message translates to:
  /// **'In · Out · Hours'**
  String get inOutHours;

  /// No description provided for @inOut.
  ///
  /// In en, this message translates to:
  /// **'In · Out'**
  String get inOut;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// No description provided for @workDays.
  ///
  /// In en, this message translates to:
  /// **'work days'**
  String get workDays;

  /// No description provided for @daysN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysN(int count);

  /// No description provided for @hoursWorked.
  ///
  /// In en, this message translates to:
  /// **'Hours worked'**
  String get hoursWorked;

  /// No description provided for @hoursMin.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String hoursMin(int h, String m);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String hoursShort(String h);

  /// No description provided for @recentDays.
  ///
  /// In en, this message translates to:
  /// **'Recent days'**
  String get recentDays;

  /// No description provided for @tapDayHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day for its times'**
  String get tapDayHint;

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @staffToday.
  ///
  /// In en, this message translates to:
  /// **'Staff today'**
  String get staffToday;

  /// No description provided for @presentOf.
  ///
  /// In en, this message translates to:
  /// **'{here} of {all} present'**
  String presentOf(int here, int all);

  /// No description provided for @staffByOutlet.
  ///
  /// In en, this message translates to:
  /// **'Staff by outlet'**
  String get staffByOutlet;

  /// No description provided for @presentToday.
  ///
  /// In en, this message translates to:
  /// **'Present today'**
  String get presentToday;

  /// No description provided for @searchStaff.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or employee ID'**
  String get searchStaff;

  /// No description provided for @noStaffFound.
  ///
  /// In en, this message translates to:
  /// **'No employee matches'**
  String get noStaffFound;

  /// No description provided for @noOutletSet.
  ///
  /// In en, this message translates to:
  /// **'No outlet set'**
  String get noOutletSet;

  /// No description provided for @appRole.
  ///
  /// In en, this message translates to:
  /// **'App: {role}'**
  String appRole(String role);

  /// No description provided for @appLogin.
  ///
  /// In en, this message translates to:
  /// **'App login'**
  String get appLogin;

  /// No description provided for @noAppLogin.
  ///
  /// In en, this message translates to:
  /// **'No app login'**
  String get noAppLogin;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @employeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get employeeId;

  /// No description provided for @jobPosition.
  ///
  /// In en, this message translates to:
  /// **'Job position'**
  String get jobPosition;

  /// No description provided for @outletLabel.
  ///
  /// In en, this message translates to:
  /// **'Outlet'**
  String get outletLabel;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joined;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @weeklyOff.
  ///
  /// In en, this message translates to:
  /// **'Weekly off'**
  String get weeklyOff;

  /// No description provided for @managerLabel.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get managerLabel;

  /// No description provided for @appAccess.
  ///
  /// In en, this message translates to:
  /// **'App access'**
  String get appAccess;

  /// No description provided for @loginRoleLine.
  ///
  /// In en, this message translates to:
  /// **'Login {login} · {role}'**
  String loginRoleLine(String login, String role);

  /// No description provided for @noAppLoginHint.
  ///
  /// In en, this message translates to:
  /// **'This person checks in on the outlet phone with a PIN.'**
  String get noAppLoginHint;

  /// No description provided for @editEmployee.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get editEmployee;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New attendance PIN (4 digits)'**
  String get newPin;

  /// No description provided for @newPinHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current PIN'**
  String get newPinHint;

  /// No description provided for @pinFourDigits.
  ///
  /// In en, this message translates to:
  /// **'The PIN must be 4 digits.'**
  String get pinFourDigits;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check the connection and try again.'**
  String get saveFailed;

  /// No description provided for @moveOutletNote.
  ///
  /// In en, this message translates to:
  /// **'Attendance counts at the new outlet from today.'**
  String get moveOutletNote;

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users & access'**
  String get usersTitle;

  /// No description provided for @appUsersN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app user} other{{count} app users}}'**
  String appUsersN(int count);

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get addUser;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleOutletManager.
  ///
  /// In en, this message translates to:
  /// **'Outlet manager'**
  String get roleOutletManager;

  /// No description provided for @rolePurchaseOfficer.
  ///
  /// In en, this message translates to:
  /// **'Purchase officer'**
  String get rolePurchaseOfficer;

  /// No description provided for @roleManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get roleManagement;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock user'**
  String get unblockUser;

  /// No description provided for @blockAsk.
  ///
  /// In en, this message translates to:
  /// **'Block {name}? They can no longer sign in.'**
  String blockAsk(String name);

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked.'**
  String get userBlocked;

  /// No description provided for @userUnblocked.
  ///
  /// In en, this message translates to:
  /// **'User can sign in again.'**
  String get userUnblocked;

  /// No description provided for @editAccess.
  ///
  /// In en, this message translates to:
  /// **'Edit access · {login}'**
  String editAccess(String login);

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role (sets the switches below)'**
  String get roleLabel;

  /// No description provided for @outletsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Outlets this user can work at'**
  String get outletsAllowed;

  /// No description provided for @pickOneOutlet.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one outlet.'**
  String get pickOneOutlet;

  /// No description provided for @groupSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get groupSales;

  /// No description provided for @groupStock.
  ///
  /// In en, this message translates to:
  /// **'Stock and purchase'**
  String get groupStock;

  /// No description provided for @groupStaff.
  ///
  /// In en, this message translates to:
  /// **'Reports and staff'**
  String get groupStaff;

  /// No description provided for @fnSell.
  ///
  /// In en, this message translates to:
  /// **'Sell and take payment'**
  String get fnSell;

  /// No description provided for @fnExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange / return'**
  String get fnExchange;

  /// No description provided for @fnRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund without exchange'**
  String get fnRefund;

  /// No description provided for @fnRefundHint.
  ///
  /// In en, this message translates to:
  /// **'Manager approval needed when off'**
  String get fnRefundHint;

  /// No description provided for @fnCloseDay.
  ///
  /// In en, this message translates to:
  /// **'Close day'**
  String get fnCloseDay;

  /// No description provided for @fnViewStock.
  ///
  /// In en, this message translates to:
  /// **'View stock'**
  String get fnViewStock;

  /// No description provided for @fnReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive goods (challan)'**
  String get fnReceive;

  /// No description provided for @fnPurchase.
  ///
  /// In en, this message translates to:
  /// **'RFQ, PO and vendor bill'**
  String get fnPurchase;

  /// No description provided for @fnReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get fnReports;

  /// No description provided for @fnOthersAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance of others'**
  String get fnOthersAttendance;

  /// No description provided for @fnOthersAttendanceHint.
  ///
  /// In en, this message translates to:
  /// **'Own attendance is always on'**
  String get fnOthersAttendanceHint;

  /// No description provided for @fnEmployeeDetails.
  ///
  /// In en, this message translates to:
  /// **'Employee details'**
  String get fnEmployeeDetails;

  /// No description provided for @fnUserAccess.
  ///
  /// In en, this message translates to:
  /// **'Users and access'**
  String get fnUserAccess;

  /// No description provided for @nextSignInNote.
  ///
  /// In en, this message translates to:
  /// **'Changes apply the next time this user signs in.'**
  String get nextSignInNote;

  /// No description provided for @ownAccessNote.
  ///
  /// In en, this message translates to:
  /// **'You can\'t remove your own admin access or block yourself.'**
  String get ownAccessNote;

  /// No description provided for @adminOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Only an admin can change this user.'**
  String get adminOnlyNote;

  /// No description provided for @loginTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already used.'**
  String get loginTaken;

  /// No description provided for @addonMissing.
  ///
  /// In en, this message translates to:
  /// **'Odoo is missing the app\'s access add-on. Ask IT to install it.'**
  String get addonMissing;

  /// No description provided for @firstPassword.
  ///
  /// In en, this message translates to:
  /// **'First password (at least 8 characters)'**
  String get firstPassword;

  /// No description provided for @passwordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordShort;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a username without spaces.'**
  String get loginRequired;

  /// No description provided for @linkEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get linkEmployee;

  /// No description provided for @linkEmployeeHint.
  ///
  /// In en, this message translates to:
  /// **'Links the login to attendance'**
  String get linkEmployeeHint;

  /// No description provided for @notLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get notLinked;

  /// No description provided for @askManagerRefund.
  ///
  /// In en, this message translates to:
  /// **'Only a manager can refund without an exchange.'**
  String get askManagerRefund;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @paymentSplit.
  ///
  /// In en, this message translates to:
  /// **'Payment split'**
  String get paymentSplit;

  /// No description provided for @pairsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Pairs sold by category'**
  String get pairsByCategory;

  /// No description provided for @salesByOutlet.
  ///
  /// In en, this message translates to:
  /// **'Sales by outlet'**
  String get salesByOutlet;

  /// No description provided for @takaSales.
  ///
  /// In en, this message translates to:
  /// **'৳ sales'**
  String get takaSales;

  /// No description provided for @takaReceived.
  ///
  /// In en, this message translates to:
  /// **'৳ received'**
  String get takaReceived;

  /// No description provided for @outletsWord.
  ///
  /// In en, this message translates to:
  /// **'outlets'**
  String get outletsWord;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet.'**
  String get nothingYet;

  /// No description provided for @purchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get purchaseOrders;

  /// No description provided for @changeOutlet.
  ///
  /// In en, this message translates to:
  /// **'Change outlet'**
  String get changeOutlet;

  /// No description provided for @purchasesBySupplier.
  ///
  /// In en, this message translates to:
  /// **'Purchases by supplier'**
  String get purchasesBySupplier;

  /// No description provided for @takaPurchases.
  ///
  /// In en, this message translates to:
  /// **'৳ purchases'**
  String get takaPurchases;

  /// No description provided for @stockByOutlet.
  ///
  /// In en, this message translates to:
  /// **'Stock by outlet'**
  String get stockByOutlet;

  /// No description provided for @ordersWord.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersWord;

  /// No description provided for @purchasesTrend.
  ///
  /// In en, this message translates to:
  /// **'Purchases trend'**
  String get purchasesTrend;

  /// No description provided for @staffAtOutletJobs.
  ///
  /// In en, this message translates to:
  /// **'{staff} · {jobs}'**
  String staffAtOutletJobs(String staff, String jobs);

  /// No description provided for @generateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate report'**
  String get generateReport;

  /// No description provided for @generateReportHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a type, dates and outlet, then share as PDF or CSV'**
  String get generateReportHint;

  /// No description provided for @reportType.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get reportType;

  /// No description provided for @rkSales.
  ///
  /// In en, this message translates to:
  /// **'Sales report'**
  String get rkSales;

  /// No description provided for @rkPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchase report'**
  String get rkPurchases;

  /// No description provided for @rkStock.
  ///
  /// In en, this message translates to:
  /// **'Stock report'**
  String get rkStock;

  /// No description provided for @rkAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance report'**
  String get rkAttendance;

  /// No description provided for @rkSalesHint.
  ///
  /// In en, this message translates to:
  /// **'Sales, pairs, categories, payment methods, best sellers'**
  String get rkSalesHint;

  /// No description provided for @rkPurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'Confirmed orders by supplier, with challan and bill no.'**
  String get rkPurchasesHint;

  /// No description provided for @rkStockHint.
  ///
  /// In en, this message translates to:
  /// **'Pairs per style now, sizes low and out'**
  String get rkStockHint;

  /// No description provided for @rkAttendanceHint.
  ///
  /// In en, this message translates to:
  /// **'Present, late, absent, leave and hours per person'**
  String get rkAttendanceHint;

  /// No description provided for @datesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesLabel;

  /// No description provided for @customDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get customDates;

  /// No description provided for @stockAsOf.
  ///
  /// In en, this message translates to:
  /// **'Stock as of {when}'**
  String stockAsOf(String when);

  /// No description provided for @generatedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated {when}'**
  String generatedAt(String when);

  /// No description provided for @printReport.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printReport;

  /// No description provided for @summaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryLabel;

  /// No description provided for @byDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get byDay;

  /// No description provided for @byMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get byMonth;

  /// No description provided for @dateCol.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateCol;

  /// No description provided for @outletCol.
  ///
  /// In en, this message translates to:
  /// **'Outlet'**
  String get outletCol;

  /// No description provided for @amountCol.
  ///
  /// In en, this message translates to:
  /// **'Amount (৳)'**
  String get amountCol;

  /// No description provided for @supplierCol.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierCol;

  /// No description provided for @orderCol.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderCol;

  /// No description provided for @challanCol.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get challanCol;

  /// No description provided for @billCol.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billCol;

  /// No description provided for @statusCol.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusCol;

  /// No description provided for @avgOrder.
  ///
  /// In en, this message translates to:
  /// **'Avg. order'**
  String get avgOrder;

  /// No description provided for @nameCol.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameCol;

  /// No description provided for @inCol.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get inCol;

  /// No description provided for @outCol.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get outCol;

  /// No description provided for @hoursCol.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hoursCol;

  /// No description provided for @sizesLowCol.
  ///
  /// In en, this message translates to:
  /// **'Sizes low'**
  String get sizesLowCol;

  /// No description provided for @sizesOutCol.
  ///
  /// In en, this message translates to:
  /// **'Sizes out'**
  String get sizesOutCol;

  /// No description provided for @costValue.
  ///
  /// In en, this message translates to:
  /// **'Value at cost (৳)'**
  String get costValue;

  /// No description provided for @stylesLabel.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get stylesLabel;

  /// No description provided for @stockByStyle.
  ///
  /// In en, this message translates to:
  /// **'Stock by style'**
  String get stockByStyle;

  /// No description provided for @notPrintedReport.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the printer.'**
  String get notPrintedReport;

  /// No description provided for @purchasesByOutlet.
  ///
  /// In en, this message translates to:
  /// **'Purchases by delivery place'**
  String get purchasesByOutlet;

  /// No description provided for @nothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period.'**
  String get nothingInPeriod;

  /// No description provided for @typePairs.
  ///
  /// In en, this message translates to:
  /// **'Type pairs'**
  String get typePairs;

  /// No description provided for @typePairsHint.
  ///
  /// In en, this message translates to:
  /// **'Pairs for each size. Leave empty for none.'**
  String get typePairsHint;

  /// No description provided for @sameForAll.
  ///
  /// In en, this message translates to:
  /// **'Same for all sizes'**
  String get sameForAll;

  /// No description provided for @keepRfq.
  ///
  /// In en, this message translates to:
  /// **'Keep RFQ'**
  String get keepRfq;

  /// No description provided for @cancelRfqAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}? This can\'t be undone in the app.'**
  String cancelRfqAsk(String name);

  /// No description provided for @rfqCancelled.
  ///
  /// In en, this message translates to:
  /// **'RFQ cancelled.'**
  String get rfqCancelled;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this RFQ will be lost.'**
  String get unsavedBody;

  /// No description provided for @leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveAction;

  /// No description provided for @stayAction.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stayAction;

  /// No description provided for @billDate.
  ///
  /// In en, this message translates to:
  /// **'Bill date'**
  String get billDate;

  /// No description provided for @billNoRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier\'s bill no.'**
  String get billNoRequired;

  /// No description provided for @billCreated.
  ///
  /// In en, this message translates to:
  /// **'Bill {ref} created.'**
  String billCreated(String ref);

  /// No description provided for @sharePo.
  ///
  /// In en, this message translates to:
  /// **'Share PO'**
  String get sharePo;

  /// No description provided for @pickColour.
  ///
  /// In en, this message translates to:
  /// **'Pick a colour'**
  String get pickColour;

  /// No description provided for @searchStyles.
  ///
  /// In en, this message translates to:
  /// **'Style name or code'**
  String get searchStyles;

  /// No description provided for @pickStyleFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a style and colour'**
  String get pickStyleFirst;

  /// No description provided for @viewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get viewOnly;

  /// No description provided for @receivedLegend.
  ///
  /// In en, this message translates to:
  /// **'Under each size: pairs received'**
  String get receivedLegend;

  /// No description provided for @rfqStep1.
  ///
  /// In en, this message translates to:
  /// **'Supplier and delivery'**
  String get rfqStep1;

  /// No description provided for @rfqStep2.
  ///
  /// In en, this message translates to:
  /// **'Styles and pairs'**
  String get rfqStep2;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @rfqNeedSupplier.
  ///
  /// In en, this message translates to:
  /// **'Step 1: choose the supplier to go on.'**
  String get rfqNeedSupplier;

  /// No description provided for @rfqNeedDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Step 1: choose where the goods are delivered.'**
  String get rfqNeedDeliverTo;

  /// No description provided for @rfqNeedStyle.
  ///
  /// In en, this message translates to:
  /// **'Step 2: add the styles you want to buy.'**
  String get rfqNeedStyle;

  /// No description provided for @rfqNeedPairs.
  ///
  /// In en, this message translates to:
  /// **'Step 2: enter the pairs for each size.'**
  String get rfqNeedPairs;

  /// No description provided for @rfqReady.
  ///
  /// In en, this message translates to:
  /// **'Step 3: send the RFQ to the supplier, or save it as a draft for later.'**
  String get rfqReady;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @chooseDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Choose delivery place'**
  String get chooseDeliverTo;

  /// No description provided for @rfqSentName.
  ///
  /// In en, this message translates to:
  /// **'RFQ {name} sent.'**
  String rfqSentName(String name);

  /// No description provided for @rfqDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'RFQ {name} saved as a draft.'**
  String rfqDraftSaved(String name);

  /// No description provided for @rfqSentNoShare.
  ///
  /// In en, this message translates to:
  /// **'RFQ {name} is marked as sent. The PDF can\'t be shared here.'**
  String rfqSentNoShare(String name);

  /// No description provided for @rcvStep1.
  ///
  /// In en, this message translates to:
  /// **'Supplier\'s challan'**
  String get rcvStep1;

  /// No description provided for @rcvStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'The number is on the delivery note that came with the goods.'**
  String get rcvStep1Hint;

  /// No description provided for @rcvStep2.
  ///
  /// In en, this message translates to:
  /// **'Count the pairs that arrived'**
  String get rcvStep2;

  /// No description provided for @rcvStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Scan each pair, or count each size with − and +.'**
  String get rcvStep2Hint;

  /// No description provided for @allArrived.
  ///
  /// In en, this message translates to:
  /// **'All pairs arrived'**
  String get allArrived;

  /// No description provided for @allOfStyle.
  ///
  /// In en, this message translates to:
  /// **'All arrived'**
  String get allOfStyle;

  /// No description provided for @enterChallan.
  ///
  /// In en, this message translates to:
  /// **'Enter challan no.'**
  String get enterChallan;

  /// No description provided for @rcvNeedChallan.
  ///
  /// In en, this message translates to:
  /// **'Step 1: enter the supplier\'s challan no. to go on.'**
  String get rcvNeedChallan;

  /// No description provided for @rcvNeedPairs.
  ///
  /// In en, this message translates to:
  /// **'Step 2: count at least one pair to go on.'**
  String get rcvNeedPairs;

  /// No description provided for @rcvReadyFull.
  ///
  /// In en, this message translates to:
  /// **'Step 3: validate. All {po} pairs have arrived.'**
  String rcvReadyFull(String po);

  /// No description provided for @rcvReadyShort.
  ///
  /// In en, this message translates to:
  /// **'Step 3: validate. {count} pairs short stay open on {po} as a backorder.'**
  String rcvReadyShort(int count, String po);

  /// No description provided for @rcvDone.
  ///
  /// In en, this message translates to:
  /// **'{count} pairs added to stock at {place}.'**
  String rcvDone(int count, String place);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
