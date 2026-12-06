import 'package:flutter/material.dart';

import '../calculators/pnl_calculator.dart';
import '../models/trade.dart';
import '../screens/color_settings_page.dart';
import '../utils/number_formatter.dart';

/// Compact, reusable summary card for an individual trade.
class TradeCard extends StatelessWidget {
  const TradeCard({
    super.key,
    required this.trade,
    required this.livePrice,
    required this.onTap,
  });

  final Trade trade;
  final double livePrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLong = trade.tradeDirection == TradeDirection.long;
    final directionColor = isLong ? AppColors.long : AppColors.short;
    final effectivePrice = trade.tradeStatus == TradeStatus.open
        ? (livePrice > 0 ? livePrice : (trade.entryPrice ?? 0))
        : (trade.exitPrice ?? trade.entryPrice ?? 0);
    final pnl = trade.tradeStatus == TradeStatus.open
        ? PnlCalculator.netPnl(trade, effectivePrice)
        : (trade.finalPnl != 0
            ? trade.finalPnl
            : (effectivePrice > 0
                ? PnlCalculator.netPnl(trade, effectivePrice)
                : 0));
    final pnlColor = pnl > 0
        ? AppColors.profit
        : pnl < 0
            ? AppColors.loss
            : AppColors.neutral;

    Widget metric(String label, String value, {Color? color}) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
            const SizedBox(height: 3),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: color ?? AppColors.text)),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.cardBackground,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(trade.assetSymbol,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                            color: AppColors.text)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: directionColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(isLong ? 'LONG' : 'SHORT',
                        style: TextStyle(color: directionColor,
                            fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Text(trade.tradeStatus == TradeStatus.open ? 'باز' : 'بسته',
                      style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  metric('قیمت ورود', trade.entryPrice == null
                      ? '—' : formatNumber(trade.entryPrice!, decimals: 4)),
                  metric(trade.tradeStatus == TradeStatus.open ? 'قیمت فعلی' : 'قیمت خروج',
                      effectivePrice > 0 ? formatNumber(effectivePrice, decimals: 4) : '—'),
                  metric('اهرم', '${formatNumber(trade.leverageValue, decimals: 1)}x'),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text('سود و زیان',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                  ),
                  Text('${pnl >= 0 ? '+' : ''}${formatNumber(pnl, decimals: 2, trimTrailingZeros: false)} USD',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,
                          color: pnlColor)),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right, color: AppColors.secondaryText, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
