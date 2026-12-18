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
  /// **'cashier, manager, purchase or management · password 1234'**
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
  /// **'Counter is not open yet. Opening cash comes in the next build.'**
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

  /// No description provided for @shortNote.
  ///
  /// In en, this message translates to:
  /// **'{count} pairs short. They stay open on {po} as a backorder.'**
  String shortNote(int count, String po);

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

  /// No description provided for @challanRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier\'s challan no. to validate.'**
  String get challanRequired;

  /// No description provided for @receivedOk.
  ///
  /// In en, this message translates to:
  /// **'Receipt validated. Stock is updated.'**
  String get receivedOk;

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

  /// No description provided for @rfqSent.
  ///
  /// In en, this message translates to:
  /// **'RFQ sent.'**
  String get rfqSent;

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
