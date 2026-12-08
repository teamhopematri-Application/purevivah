import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:url_launcher/url_launcher.dart';

import 'membership_api_service.dart';
import 'messaging_page.dart';
import 'notifications_page.dart';

const Color kPrimary = Color(0xffE91E63);
const Color kBackground = Color(0xffFFF8FB);
const Color kCardBorder = Color(0xffF1DDEA);
const Color kTextDark = Color(0xff111827);
const Color kTextMuted = Color(0xff6B7280);

class MembershipPlansPage extends StatefulWidget {
  const MembershipPlansPage({super.key});

  @override
  State<MembershipPlansPage> createState() => _MembershipPlansPageState();
}

class _MembershipPlansPageState extends State<MembershipPlansPage> {
  int selectedBottomIndex = 0;
  String billingMode = 'monthly'; // monthly / yearly
  String selectedPlanId = 'pro';
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  final MembershipApiService _membershipApi = MembershipApiService();
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  final Set<String> _processingPurchases = {};
  final Map<String, ProductDetails> _storeProducts = {};
  final Map<String, MembershipStoreProduct> _storeProductConfig = {};
  bool _storeAvailable = false;
  bool _purchasePending = false;
  String _currentPlanName = 'Free Membership';
  String? _currentPlanExpiry;

  final List<MembershipPlan> plans = [
    MembershipPlan(
      id: 'free',
      name: 'Free Membership',
      subtitle: 'Start here',
      icon: Icons.star_border,
      color: Color(0xff6B7280),
      monthlyPrice: 0,
      yearlyPrice: 0,
      features: [
        'Unlimited browsing and search',
        '5 interests per day',
        '5 messages per day after mutual interest',
        'Basic filters',
        'Basic privacy settings',
        'Profile approval before visibility',
        'Community/basic support',
      ],
      isPopular: false,
    ),
    MembershipPlan(
      id: 'plus',
      name: 'Plus Plan',
      subtitle: 'Affordable serious search',
      icon: Icons.verified_outlined,
      color: Color(0xff2563EB),
      monthlyPrice: 399,
      yearlyPrice: 3799,
      features: [
        'Unlimited browsing and search',
        '25 interests per day',
        '500 messages/month',
        '10 contact access requests/month',
        'Advanced filters',
        'Basic compatibility insights',
        'Free guardian/wali add-on',
        'Basic support',
      ],
    ),
    MembershipPlan(
      id: 'pro',
      name: 'Pro Plan',
      subtitle: 'Most popular',
      icon: Icons.workspace_premium_outlined,
      color: Color(0xffE91E63),
      monthlyPrice: 799,
      yearlyPrice: 7599,
      features: [
        'Unlimited browsing and search',
        '50 interests per day',
        'Unlimited messages after mutual interest',
        '25 contact access requests/month',
        'Advanced compatibility reports',
        'Red/green flag insights',
        'Priority profile visibility',
        'See who viewed or shortlisted you',
        'Free guardian/wali add-on',
        'Priority support',
      ],
      isPopular: true,
    ),
    MembershipPlan(
      id: 'till_nikah',
      name: '10-Year Access',
      subtitle: 'One-time access for 10 years',
      icon: Icons.favorite_border,
      color: Color(0xff7C3AED),
      oneTimePrice: 11999,
      features: [
        'Pro plan benefits',
        '50 interests per day',
        'Unlimited messages after mutual interest',
        '25 contact access requests/month',
        'Advanced compatibility reports',
        'Priority profile visibility',
        'Red/green flag insights',
        'Profile review every 3 months',
        'Free guardian/wali add-on',
        'Priority support',
        'Access for 10 years',
      ],
      isOneTime: true,
    ),
    MembershipPlan(
      id: 'consultant',
      name: 'Relationship Consultant',
      subtitle: 'Guided support',
      icon: Icons.support_agent_outlined,
      color: Color(0xff9333EA),
      monthlyPrice: 3999,
      yearlyPrice: 10999,
      features: [
        'Pro plan benefits',
        'Dedicated relationship consultant',
        '5 curated matching profiles weekly',
        '3 mutual introductions monthly',
        '2 consultation sessions monthly',
        'Profile improvement guidance',
        'Family/wali coordination support',
        'Monthly progress review',
        'Priority support',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _purchaseSubscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        debugPrint('Store purchase stream error: $error');
        _showMessage('The store could not complete the purchase.');
      },
    );
    _loadMembershipData();
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  String? get _storePlatform {
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    if (defaultTargetPlatform == TargetPlatform.android) return 'android';
    return null;
  }

  Future<void> _loadMembershipData() async {
    await _refreshCurrentPlan();
    final platform = _storePlatform;
    if (platform == null) return;

    try {
      final available = await _inAppPurchase.isAvailable();
      final configuredProducts = await _membershipApi.fetchStoreProducts(
        platform,
      );
      if (!available || configuredProducts.isEmpty) {
        if (mounted) setState(() => _storeAvailable = false);
        return;
      }

      final response = await _inAppPurchase.queryProductDetails(
        configuredProducts.map((product) => product.productId).toSet(),
      );
      final matchedProducts = <String, ProductDetails>{};
      for (final config in configuredProducts) {
        for (final candidate in response.productDetails) {
          if (candidate.id != config.productId) continue;
          if (platform == 'android' && config.productType == 'subscription') {
            if (candidate is! GooglePlayProductDetails) continue;
            final index = candidate.subscriptionIndex;
            final offers = candidate.productDetails.subscriptionOfferDetails;
            if (index == null || offers == null || index >= offers.length) {
              continue;
            }
            if (offers[index].basePlanId != config.basePlanId) continue;
          }
          matchedProducts[config.lookupKey] = candidate;
          break;
        }
      }
      if (!mounted) return;
      setState(() {
        _storeAvailable = matchedProducts.isNotEmpty;
        _storeProductConfig
          ..clear()
          ..addEntries(
            configuredProducts.map(
              (product) => MapEntry(product.lookupKey, product),
            ),
          );
        _storeProducts
          ..clear()
          ..addAll(matchedProducts);
      });
    } catch (error) {
      debugPrint('Could not load store products: $error');
      if (mounted) setState(() => _storeAvailable = false);
    }
  }

  Future<void> _refreshCurrentPlan() async {
    try {
      final response = await _membershipApi.fetchMySubscription();
      final subscription = response['subscription'] is Map
          ? Map<String, dynamic>.from(response['subscription'] as Map)
          : null;
      final plan = response['plan'] is Map
          ? Map<String, dynamic>.from(response['plan'] as Map)
          : null;
      final name = (subscription?['plan_name'] ?? plan?['plan_name'] ?? 'Free')
          .toString();
      final displayName = name.toLowerCase().contains('till nikah')
          ? '10-Year Access'
          : name.toLowerCase() == 'free'
          ? 'Free Membership'
          : name;
      if (!mounted) return;
      setState(() {
        _currentPlanName = displayName;
        _currentPlanExpiry = subscription?['expiry_date']?.toString();
      });
    } catch (error) {
      debugPrint('Could not load current membership plan: $error');
    }
  }

  MembershipStoreProduct? _productConfigFor(MembershipPlan plan) {
    final period = plan.isOneTime ? 'lifetime' : billingMode;
    return _storeProductConfig.values
        .cast<MembershipStoreProduct?>()
        .firstWhere(
          (config) =>
              config?.planKey == plan.id &&
              config?.billingPeriod == period &&
              _storeProducts.containsKey(config?.lookupKey),
          orElse: () => null,
        );
  }

  ProductDetails? _productFor(MembershipPlan plan) {
    final config = _productConfigFor(plan);
    return config == null ? null : _storeProducts[config.lookupKey];
  }

  Future<void> _startPurchase(MembershipPlan plan) async {
    if (_purchasePending) {
      return;
    }
    if (plan.id == 'free') {
      _showMessage('The free plan does not require a store purchase.');
      return;
    }
    final product = _productFor(plan);
    final config = _productConfigFor(plan);
    if (_storePlatform == null || !_storeAvailable || product == null) {
      _showMessage('This plan is not available in the current store.');
      return;
    }
    try {
      PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
      if (_storePlatform == 'android') {
        if (product is! GooglePlayProductDetails) {
          throw Exception('The Google Play product details are invalid.');
        }
        final offerToken = product.offerToken;
        if (config?.productType == 'subscription' && offerToken == null) {
          throw Exception('The Google Play subscription offer is unavailable.');
        }
        purchaseParam = GooglePlayPurchaseParam(
          productDetails: product,
          offerToken: config?.productType == 'subscription' ? offerToken : null,
        );
      }
      final started = await _inAppPurchase.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      if (!started) {
        _showMessage('The store could not start this purchase.');
      }
    } catch (error) {
      _showMessage(error.toString());
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.pending) {
        if (mounted) setState(() => _purchasePending = true);
        continue;
      }
      if (purchase.status == PurchaseStatus.canceled) {
        if (mounted) setState(() => _purchasePending = false);
        continue;
      }
      if (purchase.status == PurchaseStatus.error) {
        if (mounted) setState(() => _purchasePending = false);
        _showMessage(purchase.error?.message ?? 'The store purchase failed.');
        continue;
      }
      if (purchase.status != PurchaseStatus.purchased &&
          purchase.status != PurchaseStatus.restored) {
        continue;
      }

      final platform = _storePlatform;
      final processingKey =
          '${purchase.productID}:${purchase.purchaseID ?? purchase.transactionDate ?? ''}';
      if (platform == null || !_processingPurchases.add(processingKey)) {
        continue;
      }
      if (mounted) setState(() => _purchasePending = true);

      try {
        final payload = <String, String>{'productId': purchase.productID};
        if (platform == 'ios') {
          final transactionId = purchase.purchaseID;
          if (transactionId == null || transactionId.isEmpty) {
            throw Exception('The App Store transaction ID is missing.');
          }
          payload['transactionId'] = transactionId;
        } else {
          final token = purchase.verificationData.serverVerificationData;
          if (token.isEmpty) {
            throw Exception('The Play purchase token is missing.');
          }
          payload['purchaseToken'] = token;
        }

        await _membershipApi.verifyPurchase(platform, payload);
        await _refreshCurrentPlan();
        if (purchase.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchase);
        }
        _showMessage('Your membership is active.');
      } catch (error) {
        _showMessage(error.toString());
      } finally {
        _processingPurchases.remove(processingKey);
        if (mounted) setState(() => _purchasePending = false);
      }
    }
  }

  Future<void> _restorePurchases() async {
    if (_storePlatform == null || !_storeAvailable) {
      _showMessage('Purchases are unavailable on this device.');
      return;
    }
    try {
      await _inAppPurchase.restorePurchases();
    } catch (error) {
      _showMessage(error.toString());
    }
  }

  Future<void> _openPolicy(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) _showMessage('Could not open the policy page.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : kBackground,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 118),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(isDark),
                  const SizedBox(height: 14),
                  _buildBillingToggle(isDark),
                  const SizedBox(height: 14),
                  _buildCurrentPlanCard(isDark),
                  const SizedBox(height: 16),
                  Text(
                    'Membership Plans',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : kTextDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...plans.map(
                    (plan) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _PlanCard(
                        plan: plan,
                        isDark: isDark,
                        billingMode: billingMode,
                        isSelected: selectedPlanId == plan.id,
                        storePrice: plan.id == 'free'
                            ? 'Free'
                            : _productFor(plan)?.price,
                        isAvailable:
                            plan.id == 'free' || _productFor(plan) != null,
                        onTap: () {
                          setState(() => selectedPlanId = plan.id);
                          _startPurchase(plan);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildPurchaseDisclosure(isDark),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomNavBar(
                isDark: isDark,
                currentIndex: selectedBottomIndex,
                onTap: (index) {
                  if (index == 3) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MessagingPage()),
                    );
                    return;
                  }
                  if (index == 4) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(),
                      ),
                    );
                    return;
                  }
                  setState(() => selectedBottomIndex = index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Your Plan',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : kTextDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Upgrade your account and start matching smarter',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : kTextMuted,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : kCardBorder,
            ),
          ),
          child: IconButton(
            tooltip: 'Restore purchases',
            onPressed: _restorePurchases,
            icon: Icon(Icons.restore, color: isDark ? Colors.white : kTextDark),
          ),
        ),
      ],
    );
  }

  Widget _buildBillingToggle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => billingMode = 'monthly'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: billingMode == 'monthly'
                      ? kPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    'Monthly',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: billingMode == 'monthly'
                          ? Colors.white
                          : (isDark ? Colors.white70 : kTextDark),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => billingMode = 'yearly'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: billingMode == 'yearly'
                      ? kPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    'Yearly',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: billingMode == 'yearly'
                          ? Colors.white
                          : (isDark ? Colors.white70 : kTextDark),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseDisclosure(bool isDark) {
    final textColor = isDark ? Colors.white70 : kTextMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscriptions renew automatically unless canceled at least 24 hours before the current period ends. Payment is charged to your store account at confirmation. Manage or cancel in your Apple Account or Google Play subscription settings. 10-Year Access is a one-time purchase providing access for 10 years and does not renew.',
          style: TextStyle(color: textColor, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 0,
          children: [
            TextButton(
              onPressed: () =>
                  _openPolicy('https://truenikaah.com/terms-of-service/'),
              child: const Text('Terms of Use'),
            ),
            TextButton(
              onPressed: () =>
                  _openPolicy('https://truenikaah.com/privacy-policy/'),
              child: const Text('Privacy Policy'),
            ),
            TextButton(
              onPressed: () =>
                  _openPolicy('https://truenikaah.com/refund-policy/'),
              child: const Text('Refund Policy'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentPlanCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xffECFDF5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: Color(0xff047857),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current plan: $_currentPlanName',
                  style: TextStyle(
                    color: isDark ? Colors.white : kTextDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentPlanExpiry == null
                      ? 'Your current membership'
                      : 'Active until $_currentPlanExpiry',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : kTextMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final MembershipPlan plan;
  final bool isDark;
  final String billingMode;
  final bool isSelected;
  final String? storePrice;
  final bool isAvailable;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.isDark,
    required this.billingMode,
    required this.isSelected,
    required this.storePrice,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = storePrice ?? 'Unavailable';

    final subtitle = plan.id == 'free'
        ? 'No charge'
        : !isAvailable
        ? 'Not available in store'
        : plan.isOneTime
        ? 'One-time; 10 years'
        : billingMode == 'yearly'
        ? 'Per year'
        : 'Per month';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff111827) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? kPrimary
                : (isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder),
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: plan.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(plan.icon, color: plan.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : kTextDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plan.subtitle,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : kTextMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (plan.isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffFCE7F3),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Popular',
                      style: TextStyle(
                        color: Color(0xffBE185D),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    fontSize: isAvailable ? 24 : 16,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : kTextDark,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : kTextMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...plan.features
                .take(4)
                .map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 18,
                          color: Color(0xff10B981),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white70 : kTextDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (plan.features.length > 4)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '+${plan.features.length - 4} more features',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : kTextMuted,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final bool isDark;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.isDark,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = const [
      _BottomItem(icon: Icons.favorite_border, label: 'Matches'),
      _BottomItem(icon: Icons.search, label: 'Search'),
      _BottomItem(icon: Icons.home_rounded, label: 'Home'),
      _BottomItem(icon: Icons.chat_bubble_outline, label: 'Chat', badge: '0'),
      _BottomItem(icon: Icons.notifications_none, label: 'Activities'),
    ];

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = currentIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: selected ? 54 : 44,
                        height: selected ? 54 : 44,
                        decoration: BoxDecoration(
                          color: selected
                              ? kPrimary.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: selected
                              ? Border.all(
                                  color: kPrimary.withValues(alpha: 0.20),
                                )
                              : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: selected ? 27 : 24,
                          color: selected
                              ? kPrimary
                              : (isDark
                                    ? Colors.white60
                                    : const Color(0xff667085)),
                        ),
                      ),
                      if (item.badge != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xff065F46),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              item.badge!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? kPrimary
                          : (isDark ? Colors.white70 : const Color(0xff667085)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BottomItem {
  final IconData icon;
  final String label;
  final String? badge;
  const _BottomItem({required this.icon, required this.label, this.badge});
}

class MembershipPlan {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int? monthlyPrice;
  final int? yearlyPrice;
  final int? oneTimePrice;
  final List<String> features;
  final bool isPopular;
  final bool isOneTime;

  MembershipPlan({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.monthlyPrice,
    this.yearlyPrice,
    this.oneTimePrice,
    required this.features,
    this.isPopular = false,
    this.isOneTime = false,
  });
}
