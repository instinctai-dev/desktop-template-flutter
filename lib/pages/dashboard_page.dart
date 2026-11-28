import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../db.dart';
import '../l10n.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<Stats>(
      future: AppDb.instance.stats(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final st = snap.data!;
        Widget card(IconData i, String label, String value, Color color) => Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: color.withValues(alpha: .15), child: Icon(i, color: color)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(label, style: Theme.of(context).textTheme.bodySmall),
                        Text(value, style: Theme.of(context).textTheme.headlineSmall),
                      ]),
                    ),
                  ]),
                ),
              ),
            );
        final maxY = st.perMonth.map((e) => e.value).fold<int>(1, (a, b) => b > a ? b : a) + 1;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('dashboard'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Row(children: [
              card(Icons.people, s.t('totalCustomers'), '${st.total}', cs.primary),
              card(Icons.check_circle, s.t('activeCustomers'), '${st.active}', Colors.green),
              card(Icons.fiber_new, s.t('newThisMonth'), '${st.newThisMonth}', Colors.orange),
              card(Icons.account_balance_wallet, s.t('totalBalance'), st.balance.toStringAsFixed(0), Colors.teal),
            ]),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.t('chartTitle'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: BarChart(BarChartData(
                          maxY: maxY.toDouble(),
                          gridData: const FlGridData(drawVerticalLine: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(),
                            rightTitles: const AxisTitles(),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) => Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(st.perMonth[v.toInt()].key.substring(2), style: const TextStyle(fontSize: 11)),
                                ),
                              ),
                            ),
                          ),
                          barGroups: [
                            for (var i = 0; i < st.perMonth.length; i++)
                              BarChartGroupData(x: i, barRods: [
                                BarChartRodData(toY: st.perMonth[i].value.toDouble(), color: cs.primary, width: 28, borderRadius: BorderRadius.circular(4)),
                              ]),
                          ],
                        )),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}
