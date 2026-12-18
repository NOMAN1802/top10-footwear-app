// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brandName => '[BRAND NAME] Footwear';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInHint => 'Use your outlet username and password.';

  @override
  String get pickOutlet => 'Choose outlet';

  @override
  String get pickOutletHint => 'You can work at these outlets.';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get errBadCredentials => 'Wrong username or password.';

  @override
  String get errNoOutlet =>
      'No outlet is set up for this user. Ask head office.';

  @override
  String get errExpired =>
      'Your session ended. Please sign in again. Unsent bills are kept.';

  @override
  String get errNetwork =>
      'Can\'t reach the server. Check the internet and try again.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get demoUsers => 'Demo users (mock data)';

  @override
  String get demoUsersHint =>
      'cashier, manager, purchase or management · password 1234';

  @override
  String get back => 'Back';

  @override
  String get menu => 'Menu';

  @override
  String get signOut => 'Sign out';

  @override
  String get loadFailed => 'Couldn\'t load this screen';

  @override
  String get retry => 'Try again';

  @override
  String get navHome => 'Home';

  @override
  String get navSales => 'Sales';

  @override
  String get navStock => 'Stock';

  @override
  String get navPurchase => 'Purchase';

  @override
  String get navReports => 'Reports';

  @override
  String get counter => 'Counter';

  @override
  String get counterOpen => 'Open';

  @override
  String get counterClosed => 'Closed';

  @override
  String get counterClosedHint =>
      'Counter is not open yet. Opening cash comes in the next build.';

  @override
  String openedAt(String time, String cash) {
    return 'Opened $time · opening cash $cash';
  }

  @override
  String get today => 'Today';

  @override
  String get salesInclVat => 'Sales incl. VAT';

  @override
  String get bills => 'Bills';

  @override
  String get pairsSold => 'Pairs sold';

  @override
  String get avgBill => 'Avg. bill';

  @override
  String get returns => 'Returns';

  @override
  String get lowStock => 'Low stock';

  @override
  String sizesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sizes',
      one: '1 size',
    );
    return '$_temp0';
  }

  @override
  String get outOfStock => 'Out';

  @override
  String pairsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
    );
    return '$_temp0';
  }

  @override
  String get salesTitle => 'Sales';

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String get searchBills => 'Bill no. or phone';

  @override
  String get noBills => 'No bills yet today';

  @override
  String pairsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs',
      one: '1 pair',
    );
    return '$_temp0';
  }

  @override
  String get tagExchange => 'Exchange';

  @override
  String get tagReturn => 'Return';

  @override
  String get stockTitle => 'Stock';

  @override
  String get all => 'All';

  @override
  String get lowStockOnly => 'Low stock only';

  @override
  String sizeRange(String range) {
    return 'Sizes $range';
  }

  @override
  String sizesOut(int count) {
    return '$count out';
  }

  @override
  String sizesLow(int count) {
    return '$count low';
  }

  @override
  String get noStyles => 'No styles match';

  @override
  String get purchaseTitle => 'Purchase';

  @override
  String get purchaseMeta => 'Buying from suppliers';

  @override
  String get filterOpen => 'Open';

  @override
  String get filterRfqs => 'RFQs';

  @override
  String get filterToReceive => 'To receive';

  @override
  String get filterToBill => 'To bill';

  @override
  String get filterDone => 'Done';

  @override
  String get badgeRfq => 'RFQ';

  @override
  String get badgeRfqSent => 'RFQ sent';

  @override
  String get badgeToReceive => 'PO · to receive';

  @override
  String get badgePartlyReceived => 'Partly received';

  @override
  String get badgeToBill => 'Received · to bill';

  @override
  String get badgeBilled => 'Billed';

  @override
  String get badgeCancelled => 'Cancelled';

  @override
  String expected(String date) {
    return 'Expected $date';
  }

  @override
  String get challan => 'Challan';

  @override
  String get noOrders => 'Nothing here';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get period7 => '7 days';

  @override
  String get period30 => '30 days';

  @override
  String get period12m => '12 months';

  @override
  String get chartsTitle => 'Charts';

  @override
  String get chartsComing =>
      'Sales trend, purchases vs sales, size curve, categories, best sellers and payment split come in the Reports phase.';

  @override
  String get oneSize => 'One size';

  @override
  String get close => 'Close';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get soFarSuffix => ' (so far)';

  @override
  String get salesByMethod => 'Sales by payment method';

  @override
  String get cash => 'Cash';

  @override
  String get card => 'Card';

  @override
  String get nagad => 'Nagad';

  @override
  String lowStockHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Out or running low · $count sizes',
      one: 'Out or running low · 1 size',
      zero: 'No sizes running low',
    );
    return '$_temp0';
  }

  @override
  String waitingToSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills are saved on this phone and waiting to sync.',
      one: '1 bill is saved on this phone and waiting to sync.',
    );
    return '$_temp0';
  }

  @override
  String get newSale => 'New sale';

  @override
  String get closeDay => 'Close day';

  @override
  String get openCounter => 'Open counter';

  @override
  String get openCounterTitle => 'Open the counter';

  @override
  String get openCounterHint =>
      'Count the cash in the drawer before the first sale.';

  @override
  String get openingCash => 'Opening cash';

  @override
  String exchangeTitle(String bill) {
    return 'Exchange · bill $bill';
  }

  @override
  String get searchStylesHint => 'Style, code or barcode';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get barcode => 'Barcode';

  @override
  String get find => 'Find';

  @override
  String barcodeNotFound(String code) {
    return 'No pair with barcode $code';
  }

  @override
  String addedToCart(String item) {
    return 'Added: $item';
  }

  @override
  String get noPairsLeft => 'No pairs left in this size';

  @override
  String get colour => 'Colour';

  @override
  String get sizeEu => 'Size (EU)';

  @override
  String get chooseSize => 'Choose a size';

  @override
  String addSizeToCart(String size) {
    return 'Add size $size to cart';
  }

  @override
  String get addToCart => 'Add to cart';

  @override
  String get soldOut => 'out';

  @override
  String nLeft(int count) {
    return '$count left';
  }

  @override
  String get cart => 'Cart';

  @override
  String get cartEmpty => 'Tap a style or scan a barcode to add pairs.';

  @override
  String get customerPhone => 'Customer phone';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get save => 'Save';

  @override
  String get remove => 'Remove';

  @override
  String sizeN(String size) {
    return 'Size $size';
  }

  @override
  String get oneLess => 'One less';

  @override
  String get oneMore => 'One more';

  @override
  String totalInclVat(String total, String vat) {
    return 'Total $total incl. VAT $vat';
  }

  @override
  String chargeAmount(String amount) {
    return 'Charge $amount';
  }

  @override
  String refundAmount(String amount) {
    return 'Refund $amount';
  }

  @override
  String get paymentTitle => 'Payment';

  @override
  String get refundTitle => 'Refund';

  @override
  String get amountDue => 'Amount due';

  @override
  String get refundDue => 'Refund due';

  @override
  String get changeToGive => 'Change to give';

  @override
  String get remaining => 'Remaining';

  @override
  String get received => 'Received';

  @override
  String get refunded => 'Refunded';

  @override
  String get paymentHint =>
      'Tap a method to add the remaining amount. A bill can be split across methods.';

  @override
  String get addPayment => 'Add payment';

  @override
  String get refundWith => 'Refund with';

  @override
  String get cashReceived => 'Cash received';

  @override
  String get exact => 'Exact';

  @override
  String get amount => 'Amount';

  @override
  String get trxId => 'TrxID';

  @override
  String get enterTrxId => 'Enter the TrxID';

  @override
  String collectMore(String amount) {
    return 'Collect ৳ $amount more';
  }

  @override
  String get confirmAndPrint => 'Confirm & print';

  @override
  String get confirmRefund => 'Confirm refund & print';

  @override
  String get chooseRefundMethod => 'Choose how to refund';

  @override
  String get saving => 'Saving…';

  @override
  String get bill => 'Bill';

  @override
  String get billNotFound => 'Bill not found';

  @override
  String billTitle(String bill) {
    return 'Bill $bill';
  }

  @override
  String get paid => 'Paid';

  @override
  String paidChange(String amount) {
    return 'Paid · change $amount';
  }

  @override
  String refundedAmount(String amount) {
    return 'Refunded $amount';
  }

  @override
  String billSaved(String bill) {
    return 'Bill $bill saved';
  }

  @override
  String billSavedOffline(String bill) {
    return 'Bill $bill saved on this phone · will sync';
  }

  @override
  String get print => 'Print';

  @override
  String get printAgain => 'Print again';

  @override
  String get sendBySms => 'Send by SMS';

  @override
  String printerNote(String printer) {
    return 'Prints on the outlet printer ($printer).';
  }

  @override
  String printedOn(String printer) {
    return 'Sent to $printer.';
  }

  @override
  String get notPrinted =>
      'Not printed. Check the printer is on the same Wi-Fi, then print again.';

  @override
  String get shareUnavailable => 'Sharing isn\'t available here.';

  @override
  String get exchangeReturn => 'Exchange / return';

  @override
  String get nextCustomer => 'Next customer';

  @override
  String get returnHint => 'Tick the pairs coming back.';

  @override
  String get returnOnly => 'Return';

  @override
  String get exchangePickNew => 'Exchange';

  @override
  String todayDate(String date) {
    return 'Today, $date';
  }

  @override
  String get allBills => 'All bills';

  @override
  String get exchanges => 'Exchanges';

  @override
  String get returnsChip => 'Returns';

  @override
  String get waitingSyncTag => 'Waiting to sync';

  @override
  String refundVia(String methods) {
    return '$methods refund';
  }

  @override
  String closeDayMeta(String counter, String time, String user) {
    return '$counter · opened $time by $user';
  }

  @override
  String get pairs => 'Pairs';

  @override
  String get salesTk => 'Sales (৳)';

  @override
  String get paymentsByMethod => 'Payments by method';

  @override
  String get cashInDrawer => 'Cash in drawer';

  @override
  String get plusCashSales => '+ Cash sales';

  @override
  String get minusCashRefunds => '− Cash refunds';

  @override
  String get expectedCash => 'Expected';

  @override
  String get counted => 'Counted';

  @override
  String get countedCash => 'Counted cash';

  @override
  String get difference => 'Difference';

  @override
  String get tenLess => '10 taka less';

  @override
  String get tenMore => '10 taka more';

  @override
  String get reasonRequired => 'Reason for the difference (required)';

  @override
  String get reasonHint => 'e.g. short change on bill DH1-0011';

  @override
  String get closeWarn => 'No more sales can be added to today after closing.';

  @override
  String closeWaitSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bills are still waiting to sync. Connect to the internet first.',
      one: '1 bill is still waiting to sync. Connect to the internet first.',
    );
    return '$_temp0';
  }

  @override
  String get closeAndSignOut => 'Close day & sign out';

  @override
  String sendWaiting(int count) {
    return 'Send $count waiting bills';
  }

  @override
  String syncedN(int count) {
    return '$count bills sent';
  }

  @override
  String get demoOffline => 'Simulate offline (demo)';

  @override
  String get demoOfflineOn =>
      'Demo: the server is now unreachable. New bills stay on this phone.';

  @override
  String get demoOfflineOff => 'Demo: back online. Waiting bills were sent.';

  @override
  String get torch => 'Torch';

  @override
  String get cameraUnavailable =>
      'The camera isn\'t available. Type the barcode instead.';

  @override
  String get scanHint => 'Point at the barcode on the shoe box';

  @override
  String get typeBarcodeInstead => 'Type it instead';

  @override
  String get receiveGoods => 'Receive';

  @override
  String stylesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count styles',
      one: '1 style',
    );
    return '$_temp0';
  }

  @override
  String coloursN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count colours',
      one: '1 colour',
    );
    return '$_temp0';
  }

  @override
  String sizesLowLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sizes low',
      one: '1 size low',
    );
    return '$_temp0';
  }

  @override
  String get freeSize => 'Free size';

  @override
  String get pairsWord => 'pairs';

  @override
  String get priceLabel => 'Price';

  @override
  String get pairsHere => 'Pairs here';

  @override
  String get sold30 => 'Sold (30 days)';

  @override
  String get stockByColourSize => 'Stock by colour and size';

  @override
  String get tapASize => 'tap a size';

  @override
  String get legendOut => 'Out of stock';

  @override
  String get legendLow => '1–2 left';

  @override
  String variantHeading(String color, String size) {
    return '$color · size $size';
  }

  @override
  String get sameAtOtherOutlets => 'Same colour and size at other outlets';

  @override
  String sellSize(String size, String color) {
    return 'Sell size $size · $color';
  }

  @override
  String get pickASizeAbove => 'Tap a size above to see other outlets';

  @override
  String get newRfq => 'New RFQ';

  @override
  String get searchPoHint => 'PO no., supplier or challan no.';

  @override
  String documentsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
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
    return '$supplier · to $outlet';
  }

  @override
  String get stageRfq => 'RFQ';

  @override
  String get stagePo => 'PO';

  @override
  String get stageChallan => 'Challan';

  @override
  String get stageBill => 'Bill';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get supplierQuotation => 'Supplier quotation';

  @override
  String get expectedLabel => 'Expected';

  @override
  String get deliverTo => 'Deliver to';

  @override
  String get challanNo => 'Challan no.';

  @override
  String get chooseSupplier => 'Choose supplier';

  @override
  String perPair(String price) {
    return '$price / pair';
  }

  @override
  String get sizeRunHint =>
      'Size run · tap a size to add one pair, hold to take one off';

  @override
  String get thisLine => 'This line';

  @override
  String get addStyle => 'Add style';

  @override
  String get colourLabel => 'Colour';

  @override
  String get costPerPair => 'Cost per pair';

  @override
  String get untaxed => 'Untaxed';

  @override
  String vatPct(String rate) {
    return 'VAT $rate%';
  }

  @override
  String get totalLabel => 'Total';

  @override
  String get rfqHelper =>
      'Edit sizes and prices, then send the RFQ to the supplier.';

  @override
  String get sentHelper =>
      'Update prices from the supplier\'s quotation, then confirm the order.';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get sendRfq => 'Send RFQ';

  @override
  String get shareRfq => 'Share RFQ';

  @override
  String get cancelRfq => 'Cancel RFQ';

  @override
  String get receiveGoodsTitle => 'Receive goods';

  @override
  String get createBill => 'Create bill';

  @override
  String get toApproveNote =>
      'Waiting for a purchase manager to approve this order.';

  @override
  String billPosted(String ref) {
    return 'Bill $ref posted';
  }

  @override
  String get supplierBillNo => 'Supplier bill no.';

  @override
  String get billAmount => 'Bill amount';

  @override
  String billHelper(int count) {
    return 'Bills the $count pairs received and not yet billed.';
  }

  @override
  String get supplierChallanNo => 'Supplier challan no.';

  @override
  String get scanNextPair => 'Scan next pair';

  @override
  String pairsReceivedOf(int done, int total) {
    return '$done of $total pairs received';
  }

  @override
  String toPlace(String name) {
    return 'to $name';
  }

  @override
  String shortNote(int count, String po) {
    return '$count pairs short. They stay open on $po as a backorder.';
  }

  @override
  String validateReceipt(int count) {
    return 'Validate receipt ($count)';
  }

  @override
  String notOnPo(String po) {
    return 'This pair is not on $po.';
  }

  @override
  String get alreadyFull => 'All pairs of this size are already counted.';

  @override
  String get challanRequired =>
      'Enter the supplier\'s challan no. to validate.';

  @override
  String get receivedOk => 'Receipt validated. Stock is updated.';

  @override
  String get purchaseError =>
      'That didn\'t go through. Check the connection and try again.';

  @override
  String get purchaseNotEditable =>
      'This order was already confirmed elsewhere. Reloaded.';

  @override
  String get addAStyleToStart => 'Add a style to start.';

  @override
  String get rfqSaved => 'Saved.';

  @override
  String get rfqSent => 'RFQ sent.';

  @override
  String get poConfirmed => 'Order confirmed.';

  @override
  String receivedSoFar(int count) {
    return '$count already received';
  }

  @override
  String get nothingHere => '—';

  @override
  String expectedOn(String date) {
    return 'expected $date';
  }

  @override
  String get salesLabel => 'Sales';

  @override
  String get purchasesLabel => 'Purchases';

  @override
  String get salesTrend => 'Sales trend';

  @override
  String get purchasesVsSales => 'Purchases vs sales';

  @override
  String get pairsBySize => 'Pairs sold by size';

  @override
  String get salesByCategory => 'Sales by category';

  @override
  String get bestSellers => 'Best-selling styles';

  @override
  String get paymentMethods => 'Payment methods';

  @override
  String get shareOfSales => 'share of sales';

  @override
  String get pairsUnit => 'pairs';

  @override
  String get tapBarHint => 'Tap a bar for the exact figure';

  @override
  String get viewAsTable => 'View as table · export';

  @override
  String get allOutlets => 'All outlets';

  @override
  String get showReportsFor => 'Show reports for';

  @override
  String get shareCsv => 'Share CSV';

  @override
  String get sharePdf => 'Share PDF';

  @override
  String get reportTable => 'Report table';

  @override
  String rangeLabel(String from, String to) {
    return '$from – $to';
  }

  @override
  String get noSalesInPeriod => 'No sales in this period yet.';

  @override
  String get sizeCol => 'Size';

  @override
  String get styleCol => 'Style';

  @override
  String get categoryCol => 'Category';

  @override
  String get methodCol => 'Method';

  @override
  String get periodCol => 'Period';

  @override
  String get shareCol => 'Share';

  @override
  String get exportFailed => 'Sharing isn\'t available here.';

  @override
  String get bkashLabel => 'bKash';

  @override
  String offlineLastUpdated(String time) {
    return 'Offline · last updated $time';
  }

  @override
  String get errTimeout =>
      'You were signed out after 12 hours. Please sign in again.';

  @override
  String get serverSettings => 'Server settings';

  @override
  String get serverSettingsHint => 'Set once on each phone by the admin.';

  @override
  String get serverAddress => 'Server address';

  @override
  String get databaseName => 'Database';

  @override
  String get testConnection => 'Test connection';

  @override
  String get testing => 'Testing…';

  @override
  String connectedTo(String version) {
    return 'Connected · Odoo $version';
  }

  @override
  String get errNotHttps => 'Use an address that starts with https://';

  @override
  String get errUnreachable =>
      'Can\'t reach this server. Check the address and the connection.';

  @override
  String get errNoDb => 'Enter the database name.';

  @override
  String get serverSaved => 'Server saved. Sign in to use it.';

  @override
  String get demoServerNote =>
      'This preview uses demo data. The address is kept for the Odoo build.';

  @override
  String get adminPin => 'Admin PIN';

  @override
  String get wrongPin => 'Wrong PIN.';

  @override
  String get settingsLocked => 'Server settings are locked in this build.';

  @override
  String get cancel => 'Cancel';

  @override
  String get openAction => 'Open';

  @override
  String get errOfflineNoCopy =>
      'No connection, and this screen hasn\'t been saved on this phone yet.';
}
