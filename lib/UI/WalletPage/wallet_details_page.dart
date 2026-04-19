import 'package:atticafe/UI/NavbarPage/globalnavbar_page.dart';
import 'package:atticafe/UI/WalletPage/add_money_page.dart';
import 'package:atticafe/UI/WalletPage/transaction_page.dart';
import 'package:atticafe/UI/WalletPage/wallet_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Model/GiftcardModel/get_giftcard_transaction_model.dart';
import '../../Model/GiftcardModel/get_giftcardby_customerid_model.dart';
import '../../Model/wallet_model/transaction_model.dart';
import '../../Model/wallet_model/wallet_models.dart';
import '../../Provider/GiftCardProvider/get_giftcardby_customerid.dart';
import '../../Provider/wallet/wallet_provider.dart';
import '../../Provider/wallet/wallet_service_transaction.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/loader.dart';
import '../../app_imports.dart';
import '../GiftPage/giftcard_page.dart';
import '../GiftPage/giftcard_transaction_details_page.dart';
import '../GiftPage/giftcardsui_page.dart';
import '../LandingPage/landing_page.dart';

class WalletDetailsPage extends StatefulWidget {
  final int? initialGiftCardId;

  const WalletDetailsPage({this.initialGiftCardId, Key? key}) : super(key: key);

  @override
  State<WalletDetailsPage> createState() => _WalletDetailsPageState();
}

class _WalletDetailsPageState extends State<WalletDetailsPage> {
  int selectedCardIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.95);
  final WalletApiService _apiService = WalletApiService();
  final TransactionApiService _transactionApiService = TransactionApiService();
  late List<WalletCard> cards = [];
  List<Transaction> transactions = [];
  bool isLoading = true;
  bool isTransactionLoading = true;
  String errorMessage = '';
  List<GetGiftCardByCustomeridModel> giftCards = [];
  bool isGiftCardLoading = true;
  String? Customerid;
  List<GiftCardTransactionModel> giftCardTransactions = [];
  bool isGiftCardTxnLoading = false;
  int? lastLoadedGiftCardIndex;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_handlePageChange);
    _fetchWalletData();
    _fetchTransactions();
    _loadCustomerId();
  }

  Future<void> _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedCustomerID = await _secureStorage.read(key: "customerID");
    setState(() {
      Customerid = storedCustomerID ?? '';
    });
    await _fetchGiftCards();
    if (widget.initialGiftCardId != null) {
      final newIndex = giftCards.indexWhere((card) => card.giftCardId == widget.initialGiftCardId);
      if (newIndex != -1) {
        final indexInPageView = cards.length + newIndex;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _pageController.jumpToPage(indexInPageView);
          setState(() {
            selectedCardIndex = indexInPageView;
          });
        });
      }
    }
  }

  Future<void> _fetchGiftCards() async {
    if (Customerid == null || Customerid!.isEmpty) return;

    final provider =  Provider.of<GetGiftcardbyCustomerid>(context, listen: false);
    await provider.getGiftcardbyCustomerid(int.parse(Customerid!));
    setState(() {
      giftCards = provider.getgiftcardbycustid;
      isGiftCardLoading = false;
    });
  }

  Future<void> _fetchTransactions() async {
    try {
      final data = await _transactionApiService.fetchTransactions();
      final List<Transaction> loadedTransactions =
          data.map((transaction) => Transaction.fromJson(transaction)).toList();

      setState(() {
        transactions = loadedTransactions;
        isTransactionLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isTransactionLoading = false;
      });
    }
  }

  Future<void> _fetchWalletData() async {
    try {
      final data = await _apiService.fetchWalletDetails();

      final walletCard = WalletCard.fromJson(data['wallet']);

      setState(() {
        cards = [walletCard];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }


  void _handlePageChange() async {
    final page = _pageController.page?.round();
    if (page != null && page != selectedCardIndex) {
      setState(() => selectedCardIndex = page);

      // If it's a gift card
      if (page >= cards.length) {
        final giftCardIndex = page - cards.length;

        // Avoid re-fetching for same card
        if (lastLoadedGiftCardIndex != giftCardIndex) {
          final giftCard = giftCards[giftCardIndex];
          setState(() {
            isGiftCardTxnLoading = true;
            giftCardTransactions = [];
          });

          final provider = Provider.of<GiftcardTransactionProvider>(context, listen: false);
          await provider.giftcardTransaction(giftCard.customerGiftCardDetailsId);

          setState(() {
            giftCardTransactions = provider.giftcardtransaction;
            isGiftCardTxnLoading = false;
            lastLoadedGiftCardIndex = giftCardIndex;
          });
        }
      }
    }
  }


  @override
  void dispose() {
    _pageController
      ..removeListener(_handlePageChange)
      ..dispose();
    super.dispose();
  }

  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final height = mediaQuery.height;
    final width = mediaQuery.width;

    return GlobalNavbarWrapper(
      currentIndex: 3,
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (!didPop) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LandingPage()),
                  (route) => false,
            );
          }
        },
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            appBar: AppBar(
              scrolledUnderElevation: 0,
              elevation: 0,
              shadowColor: Colors.transparent,
              title: Text(
                selectedCardIndex < cards.length ? 'Wallet' : 'Gift Card',
                style: AppTextStyles.title(
                  fontSize: width * 0.050,
                ),
              ),
              backgroundColor: const Color(0xFFEFE8BC),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: height * 0.014),
                  child: SizedBox(
                    width: width * 0.22,
                    height: height * 0.042,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => GiftCardsPage(fromWallet: true)));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFFFFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.symmetric(vertical: height * 0.0001),
                        elevation: 0,
                      ),
                      child: Text(
                        'Add Card',
                        style: AppTextStyles.body(
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF000000),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  Container(color: const Color(0xFFEFE8BC)),
                  if (isLoading)
                    const Center(child: LoaderWidget())
                  else ...[
                    _buildBottomContainer(height, width),
                    _buildWalletCards(height),
                    _buildTransactionsSection(height, width),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomContainer(double height, double width) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SingleChildScrollView(
        child: Container(
          height: height * 0.59,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.05,
              vertical: height * 0.023,
            ),
            child: const Stack(children: []),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCards(double height) {
    final totalItems = cards.length + giftCards.length;
    return Positioned(
      top: height * 0.01,
      left: 0,
      right: 0,
      height: height * 0.28,
      child: PageView.builder(
        controller: _pageController,
        itemCount: totalItems,
        onPageChanged: (index) => setState(() => selectedCardIndex = index),
        itemBuilder: (context, index) {
          if (index < cards.length) {
            final card = cards[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: WalletCards(
                name: '${_capitalize(card.customerFirstName)} ${_capitalize(card.customerLastName)}',
                cardNumber: card.cardNumberLast4,
                balance: card.amount,
                updateTime: card.lastUpdatedDate,
                isSelected: index == selectedCardIndex,
                onAddCash: () async {
                  const FlutterSecureStorage secureStorage =
                  FlutterSecureStorage();

                  await secureStorage.write(
                    key: 'wallet_name',
                    value:
                    '${_capitalize(card.customerFirstName)} ${_capitalize(card.customerLastName)}',
                  );
                  await secureStorage.write(
                      key: 'wallet_balance', value: card.amount.toString());

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddMoneyPage(
                        customerName: '${_capitalize(card.customerFirstName)} ${_capitalize(card.customerLastName)}',
                        currentBalance: card.amount,
                      ),
                    ),
                  );
                },
                onSettings: () {},
                onRefresh: _fetchWalletData, totalamnt: card.totalAmount, giftamnt: card.totalGiftCardAmount,

              ),
            );
          } else{
            final giftCard = giftCards[index - cards.length];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GiftcardsuiPage(
                  image: giftCard.giftCardCategoryImage,
                name: giftCard.giftCardName,
                balance: "₹ ${giftCard.amount.toStringAsFixed(2)}",
                isSelected: index == selectedCardIndex,
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildTransactionsSection(double height, double width) {
    if (cards.isEmpty) return const SizedBox.shrink();

    final isGiftCardSelected = selectedCardIndex >= cards.length;

    return Positioned(
      top: height * 0.3,
      left: width * 0.065,
      right: width * 0.073,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction History',
            style:AppTextStyles.title(
              fontSize: width * 0.045,
            ),
          ),
          SizedBox(height: height * 0.02),
          if (isGiftCardSelected)
            _buildGiftCardTransactions(Size(width, height))

          else
          _buildTransactionList(
            mediaQuery: Size(width, height),
            transactions: transactions,
          ),
        ],
      ),
    );
  }

  Widget _buildGiftCardTransactions(Size mediaQuery) {
    if (isGiftCardTxnLoading) {
      return const Center(child: LoaderWidget());
    }

    if (giftCardTransactions.isEmpty) {
      return _buildEmptyState(mediaQuery);
    }
    return  SizedBox(
      height: mediaQuery.height * 0.45,
      child: ListView.builder(
        padding:  EdgeInsets.only(bottom: mediaQuery.height * 0.02),
        physics: const AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: giftCardTransactions.length,
        itemBuilder: (context, index) =>
            _buildGiftCardTransactionItem(giftCardTransactions[index],mediaQuery),
      ),
    );
  }

  Widget _buildGiftCardTransactionItem(GiftCardTransactionModel txn,Size size) {
    final isCredit = txn.transactionType == 'Credit';
    final icon = isCredit ? Icons.call_received : Icons.arrow_outward;

    final iconColor = isCredit ? Colors.green : Colors.red;

    return Padding(
      padding:  EdgeInsets.only(bottom: size.width * 0.005),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => GiftcardTransactionDetailsPage(
                transactionId: txn.referenceNumber,
                dateTime: txn.createdDate,
                amount: txn.amount.toString(),
                storeName: txn.giftCardName ?? "empty Store",
                transactionType: txn.transactionType,
                status: txn.transactionType,
              )),
        ),
        child: Container(
          padding:  EdgeInsets.symmetric(vertical: size.height * 0.0095),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: size.width * 0.052,
                backgroundColor: isCredit ? const Color(0xFFDBFFE3) :const Color(0xFFFFEBEB),
                child: Icon(icon, color: iconColor, size: size.width * 0.05),
              ),
               SizedBox(width:  size.width * 0.032),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                       txn.giftCardName!,
                      style: AppTextStyles.body(
                        fontWeight: FontWeight.w500,
                        fontSize: size.width * 0.034,
                      ),
                    ),
                     SizedBox(height:  size.height * 0.001),
                    Text(
                      txn.createdDate,
                      style: AppTextStyles.body(
                        fontSize: size.width * 0.026,
                        color: Colors.grey[600] ?? Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${isCredit ? "+" : "-"}₹${txn.amount.abs().toStringAsFixed(2)}",
                    style: AppTextStyles.body(
                      color: isCredit ? Colors.green : Colors.red,
                      fontSize: size.width * 0.032,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                   SizedBox(height: size.height * 0.001,),
                  Text(
                    txn.description,
                    style: AppTextStyles.body(
                      fontSize: size.width * 0.027,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionList({
    required Size mediaQuery,
    required List<Transaction> transactions,
  }) {
    return SizedBox(
      height: mediaQuery.height * 0.5,
      child: transactions.isEmpty
          ? _buildEmptyState(mediaQuery)
          :ListView.builder(
        padding:  EdgeInsets.only(bottom: mediaQuery.height * 0.076),
        physics: const AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: transactions.length,
        itemBuilder: (context, index) =>
            _buildTransactionItem(transactions[index],mediaQuery),
      )

    );
  }

  Widget _buildTransactionItem(Transaction txn,Size size) {
    final isCredit = txn.transactionType == 'Amount Credited';
    final icon = isCredit ? Icons.call_received : Icons.arrow_outward;
    final iconColor = isCredit ? Colors.green : Colors.red;

    return Padding(
      padding:  EdgeInsets.only(bottom: size.width * 0.005),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TransactionDetailsPage(
                    transactionId: txn.transactionNumber,
                    dateTime: txn.transactionDate,
                    amount: txn.amount.toString(),
                    storeName: txn.storeName ?? "empty Store",
                    transactionType: txn.transactionType,
                    status: txn.status,
                  )),
        ),
        child: Container(
          padding:  EdgeInsets.symmetric(vertical: size.height * 0.0095),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: size.width * 0.052,
                backgroundColor: isCredit ? const Color(0xFFDBFFE3) :const Color(0xFFFFEBEB),
                child: Icon(icon, color: iconColor, size: size.width * 0.05),
              ),
               SizedBox(width: size.width * 0.032),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCredit ?
                           txn.description
                          : txn.storeName!,
                      style: AppTextStyles.body(
                        fontWeight: FontWeight.w500,
                        fontSize: size.width * 0.034,
                      ),
                    ),
                     SizedBox(height: size.height * 0.001),
                    Text(
                      txn.transactionDate,
                      style: AppTextStyles.body(
                        fontSize: size.width * 0.026,
                        color: Colors.grey[600] ?? Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    txn.formattedAmount.isNotEmpty
                        ? txn.formattedAmount
                        : "${isCredit ? "+" : "-"}₹${txn.amount.abs().toStringAsFixed(2)}",
                    style: AppTextStyles.body(
                      color: isCredit ? Colors.green : Colors.red,
                      fontSize: size.width * 0.032,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: size.height * 0.001,),
                  Text(
                    txn.transactionType,
                    style: AppTextStyles.body(
                      fontSize: size.width * 0.027,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(Size mediaQuery) {
    return Center(
      child: Padding(
        padding:  EdgeInsets.only(top:  mediaQuery.height * 0.045),
        child: Column(
          children: [
            Container(
              height: mediaQuery.width * 0.45,
              width: mediaQuery.width * 0.45,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                image: const DecorationImage(
                  image: AssetImage('Assets/notransaction.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.025),
            Text(
              "No Transactions Found",
              style: AppTextStyles.body(
                fontSize: mediaQuery.width * 0.036,
                fontWeight: FontWeight.w400,
                color: Color(0xff595959)
              ),
            ),
          ],
        ),
      ),
    );
  }
}


