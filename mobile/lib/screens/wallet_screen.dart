import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/pach_header.dart';
import 'transactions_screen.dart';
import 'voucher_sheet.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final data = app.wallet;
    final numFmt = NumberFormat('#,##0');

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: () => app.fetchWallet(),
            child: data == null
                ? ListView(
                    children: const [
                      SizedBox(height: 80),
                      Center(child: CircularProgressIndicator(color: PachColors.primary)),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      Text(
                        s.rewardWallet,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Green gradient wallet balance card with subtle leaf watermark
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF28823A), Color(0xFF145322)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: PachColors.primary.withValues(alpha: 0.18),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -14,
                              bottom: -20,
                              child: Icon(
                                Icons.eco_rounded,
                                size: 116,
                                color: Colors.white.withValues(alpha: 0.09),
                              ),
                            ),
                            Positioned(
                              right: 52,
                              top: -12,
                              child: Transform.rotate(
                                angle: -0.6,
                                child: Icon(
                                  Icons.eco_rounded,
                                  size: 62,
                                  color: Colors.white.withValues(alpha: 0.06),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.account_balance_wallet_outlined,
                                        color: Colors.white70, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      s.availableBalance,
                                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${numFmt.format(data.tokenBalance)} ${s.tokens}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '= ₹${data.rupeeValue.toStringAsFixed(2)}  •  ${data.tokensPerRupee} tokens = ₹1',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    data.redeemUnlocked
                                        ? s.minUnlocked(
                                            data.minRedeemTokens,
                                            data.minRedeemTokens ~/ data.tokensPerRupee,
                                          )
                                        : s.minLocked(
                                            data.minRedeemTokens,
                                            data.minRedeemTokens ~/ data.tokensPerRupee,
                                          ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        s.redeemDiscounts,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (data.partners.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(
                              s.noPartnersYet,
                              style: const TextStyle(color: PachColors.textSecondary),
                            ),
                          ),
                        )
                      else
                        ...data.partners.map((partner) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PartnerCard(
                                partner: partner,
                                walletBalance: data.tokenBalance,
                                tokensPerRupee: data.tokensPerRupee,
                                redeemUnlocked: data.redeemUnlocked,
                              ),
                            )),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            s.recentCredit,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PachColors.textSecondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                              );
                            },
                            child: Text(
                              s.seeAll,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: PachColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (data.recentTransactions.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              s.noTransactionsYet,
                              style: const TextStyle(color: PachColors.textSecondary),
                            ),
                          ),
                        )
                      else
                        ...data.recentTransactions.map((tx) {
                          final isCredit = tx.type == 'CREDIT' || tx.type == 'REFUND';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      isCredit ? Icons.toll_rounded : Icons.confirmation_number_outlined,
                                      color: isCredit ? PachColors.primary : PachColors.textSecondary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '${DateFormat('MMM d').format(tx.createdAt)} • ${tx.localizedDesc(app.lang)}',
                                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    Text(
                                      '${isCredit ? '+' : '-'}${numFmt.format(tx.amountTokens)} ${s.tokens}',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: isCredit ? PachColors.primary : PachColors.alertText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _PartnerCard extends StatelessWidget {
  final RewardPartner partner;
  final int walletBalance;
  final int tokensPerRupee;
  final bool redeemUnlocked;

  const _PartnerCard({
    required this.partner,
    required this.walletBalance,
    required this.tokensPerRupee,
    required this.redeemUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final (bg, fg, icon) = switch (partner.iconKey) {
      'bolt' => (PachColors.ksebBg, PachColors.ksebIcon, Icons.bolt_rounded),
      'basket' => (PachColors.supplycoBg, PachColors.supplycoIcon, Icons.shopping_basket_outlined),
      _ => (PachColors.rationBg, PachColors.rationIcon, Icons.storefront_outlined),
    };

    final canRedeem = redeemUnlocked && walletBalance >= partner.minTokens;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: fg, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    partner.localizedName(app.lang),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    partner.localizedSubtitle(app.lang),
                    style: const TextStyle(fontSize: 12.5, color: PachColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: canRedeem
                  ? () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => RedeemVoucherSheet(
                          partner: partner,
                          walletBalance: walletBalance,
                          tokensPerRupee: tokensPerRupee,
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              child: Text(app.s.redeemBtn),
            ),
          ],
        ),
      ),
    );
  }
}
