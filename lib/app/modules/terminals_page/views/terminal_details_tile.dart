import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TerminalDetailsTile extends StatelessWidget {
  const TerminalDetailsTile({
    super.key,
    required this.terminal,
    required this.onTap,
    this.merchantNames = const [],
    this.onAssignMerchant,
  });

  final EftposTerminal terminal;
  final VoidCallback? onTap;
  final List<String> merchantNames;
  final VoidCallback? onAssignMerchant;

  @override
  Widget build(BuildContext context) {
    final lastSeen = terminal.lastSeen;
    final isOnline =
        lastSeen != null && DateTime.now().difference(lastSeen).inMinutes < 30;
    final lastSeenText = lastSeen == null
        ? 'Never'
        : DateFormat('HH:mm dd/MM/yyyy').format(lastSeen);

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: onTap,
        title: Text(
          '${terminal.deviceName ?? 'Unknown Device'} (${terminal.id ?? 'Unknown ID'})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isOnline ? 'Online' : 'Offline',
              style: TextStyle(
                color: isOnline ? Colors.green.shade700 : Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text('Last seen: $lastSeenText'),
                Text('Link version: ${terminal.hbVersion ?? 'Unknown'}'),
                Text('Payment app: ${terminal.paymentAPP ?? 'Unknown'}'),
                Text('Activated: ${_yesNo(terminal.activate)}'),
                Text('T&C: ${_yesNo(terminal.tnc)}'),
                Text('IP: ${terminal.ip ?? 'Unknown'}'),
              ],
            ),
            if (merchantNames.isNotEmpty)
              Text(
                'Merchants: ${merchantNames.join(', ')}',
                style: TextStyle(color: Colors.blue.shade700),
              ),
            if (onAssignMerchant != null)
              TextButton.icon(
                onPressed: onAssignMerchant,
                icon: const Icon(Icons.manage_accounts),
                label: const Text('Assign Merchant'),
              ),
          ],
        ),
        trailing: onTap == null
            ? null
            : const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  String _yesNo(bool? value) =>
      value == null ? 'Unknown' : (value ? 'Yes' : 'No');
}
