import 'package:flutter/material.dart';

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
      name: 'Till Nikah Plan',
      subtitle: 'Best value',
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
        'Access until marriage',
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
                  _buildDiscountBanner(isDark),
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
                  ...plans.map((plan) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _PlanCard(
                          plan: plan,
                          isDark: isDark,
                          billingMode: billingMode,
                          isSelected: selectedPlanId == plan.id,
                          onTap: () {
                            setState(() => selectedPlanId = plan.id);
                            _openRazorpayMock(context, plan);
                          },
                        ),
                      )),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomNavBar(
                isDark: isDark,
                currentIndex: selectedBottomIndex,
                onTap: (index) {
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
              color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
            ),
          ),
          child: Icon(
            Icons.receipt_long_outlined,
            color: isDark ? Colors.white : kTextDark,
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
                  color: billingMode == 'monthly' ? kPrimary : Colors.transparent,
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
                  color: billingMode == 'yearly' ? kPrimary : Colors.transparent,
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
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xffECFDF5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Save 20%',
              style: TextStyle(
                color: Color(0xff047857),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountBanner(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffE91E63), Color(0xffF43F7E)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.local_offer_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Limited time offer',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Auto discounts will be applied at checkout.',
                  style: TextStyle(
                    color: Colors.white70,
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
            child: const Icon(Icons.verified_user_outlined, color: Color(0xff047857)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current plan: Free Membership',
                  style: TextStyle(
                    color: isDark ? Colors.white : kTextDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Upgrade anytime to unlock premium features',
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

  void _openRazorpayMock(BuildContext context, MembershipPlan plan) {
    final price = _getPlanPrice(plan);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.42,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Razorpay Checkout',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This is the placeholder payment flow. Later you can connect the backend order/subscription here.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  _paymentRow('Plan', plan.name),
                  _paymentRow('Billing', billingMode == 'monthly' ? 'Monthly' : 'Yearly'),
                  _paymentRow('Amount', '₹${_format(price)}'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xffFDF2F8),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xffF9A8D4)),
                    ),
                    child: const Text(
                      'Tap continue to simulate Razorpay start. Replace this with real Razorpay order creation later.',
                      style: TextStyle(
                        color: Color(0xff9D174D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Starting Razorpay for ${plan.name}...')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Proceed to Payment',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _paymentRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  int _getPlanPrice(MembershipPlan plan) {
    if (plan.isOneTime) return plan.oneTimePrice ?? 0;
    if (billingMode == 'yearly') return plan.yearlyPrice ?? 0;
    return plan.monthlyPrice ?? 0;
  }

  String _format(int value) => value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _PlanCard extends StatelessWidget {
  final MembershipPlan plan;
  final bool isDark;
  final String billingMode;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.isDark,
    required this.billingMode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = plan.isOneTime
        ? (plan.oneTimePrice ?? 0)
        : billingMode == 'yearly'
            ? (plan.yearlyPrice ?? 0)
            : (plan.monthlyPrice ?? 0);

    final subtitle = plan.isOneTime
        ? 'One-time'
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                  price == 0 ? 'Free' : '₹${_format(price)}',
                  style: TextStyle(
                    fontSize: 28,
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
            ...plan.features.take(4).map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: Color(0xff10B981)),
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

  String _format(int value) => value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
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
                          color: selected ? kPrimary.withValues(alpha: 0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: selected ? Border.all(color: kPrimary.withValues(alpha: 0.20)) : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: selected ? 27 : 24,
                          color: selected
                              ? kPrimary
                              : (isDark ? Colors.white60 : const Color(0xff667085)),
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