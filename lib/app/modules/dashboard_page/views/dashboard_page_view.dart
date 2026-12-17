import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/dashboard_page_controller.dart';

class DashboardPageView extends GetView<DashboardPageController> {
  final ServerController serverController = Get.find<ServerController>();

  DashboardPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Obx(() {
        final terminals = serverController.terminals.toList();
        final now = DateTime.now();
        final onlineCount = terminals.where((terminal) {
          final lastSeen = terminal.lastSeen;
          if (terminal.deleted == true || lastSeen == null) return false;
          final age = now.difference(lastSeen);
          return !age.isNegative && age.inMinutes < 30;
        }).length;
        final offlineCount = terminals.where((terminal) {
          final lastSeen = terminal.lastSeen;
          return terminal.deleted != true &&
              lastSeen != null &&
              now.difference(lastSeen).inMinutes >= 30;
        }).length;
        final compact =
            constraints.maxWidth < 760 || constraints.maxHeight < 520;

        return Padding(
          padding: EdgeInsets.all(compact ? 8 : 14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _metricTile(
                      'Online now',
                      onlineCount,
                      Icons.wifi,
                      Colors.green.shade700,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _metricTile(
                      'Offline',
                      offlineCount,
                      Icons.wifi_off,
                      Colors.blueGrey.shade700,
                    ),
                  ),
                  if (!compact) ...[
                    SizedBox(width: 8),
                    Expanded(
                      child: _metricTile(
                        'Fleet size',
                        terminals
                            .where((terminal) => terminal.deleted != true)
                            .length,
                        Icons.devices,
                        Colors.indigo.shade700,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _summaryPanel(
                        'Cloudlink versions',
                        _versionCounts(terminals),
                        Icons.system_update_alt,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _summaryPanel(
                        'Devices',
                        _brandCounts(terminals),
                        Icons.devices_other,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              _chargingScope(terminals, now, compact),
            ],
          ),
        );
      }),
    );
  }

  Widget _metricTile(String label, int count, IconData icon, Color color) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            Icon(icon, color: color, size: 19),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
            SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryPanel(String title, Map<String, int> counts, IconData icon) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final rows = entries.take(5).toList();
    final otherCount = entries
        .skip(5)
        .fold<int>(0, (total, entry) => total + entry.value);
    if (otherCount > 0) rows.add(MapEntry('Other', otherCount));
    final maximum = rows.fold<int>(
      0,
      (value, entry) => entry.value > value ? entry.value : value,
    );

    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: Colors.teal.shade700),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            Divider(height: 16),
            if (rows.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No data available',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
              )
            else
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: rows.map((entry) {
                    return Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            entry.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        SizedBox(width: 7),
                        Expanded(
                          flex: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: maximum == 0 ? 0 : entry.value / maximum,
                              color: Colors.teal.shade500,
                              backgroundColor: Colors.teal.shade50,
                            ),
                          ),
                        ),
                        SizedBox(width: 7),
                        SizedBox(
                          width: 22,
                          child: Text(
                            '${entry.value}',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chargingScope(
    Iterable<EftposTerminal> terminals,
    DateTime now,
    bool compact,
  ) {
    final monthStart = DateTime(now.year, now.month);
    final chargeableCount = terminals.where((terminal) {
      final lastSeen = terminal.lastSeen;
      // final paymentApp = terminal.paymentAPP;
      // final isQa =
      //     terminal.key == 'e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90' ||
      //     (paymentApp?.toUpperCase().contains('QA') ?? false);
      return terminal.deleted != true &&
          // !isQa &&
          lastSeen != null &&
          !lastSeen.isBefore(monthStart);
    }).length;

    const ratePerTerminal = 3.50;
    final estimatedCharge = chargeableCount * ratePerTerminal;

    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: compact ? 9 : 11,
        ),
        child: Row(
          children: [
            Icon(Icons.bolt, color: Colors.amber.shade800, size: 20),
            SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Active-terminal estimate · ${DateFormat('MMMM').format(now)} to date',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 3),
                  Text(
                    '$chargeableCount active × NZ\$${ratePerTerminal.toStringAsFixed(2)} monthly rate · latest heartbeat this month · excludes QA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Text(
              'NZ\$${estimatedCharge.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: compact ? 17 : 20,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _versionCounts(Iterable<EftposTerminal> terminals) {
    final counts = <String, int>{};
    for (final terminal in terminals) {
      var version = terminal.hbVersion ?? 'Unknown';
      if (version.toLowerCase().startsWith('v')) {
        version = version.substring(1);
      }
      counts[version] = (counts[version] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> _brandCounts(Iterable<EftposTerminal> terminals) {
    final counts = <String, int>{};
    for (final terminal in terminals) {
      final deviceInfo = terminal.deviceInfo;
      var brand = deviceInfo?['brand']?.toString();
      if (brand == null || brand.isEmpty) {
        brand = terminal.paymentAPP?.isNotEmpty == true ? 'PAX' : 'Unknown';
      }
      counts[brand] = (counts[brand] ?? 0) + 1;
    }
    return counts;
  }
}
