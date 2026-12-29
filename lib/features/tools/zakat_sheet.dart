import 'package:flutter/material.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';

class ZakatSheet extends StatefulWidget {
  const ZakatSheet({super.key});

  @override
  State<ZakatSheet> createState() => _ZakatSheetState();
}

class _ZakatSheetState extends State<ZakatSheet> {
  final _cashCtrl = TextEditingController();
  final _goldCtrl = TextEditingController();
  final _investCtrl = TextEditingController();
  final _debtCtrl = TextEditingController();
  double _netWealth = 0;
  double _zakatDue = 0;

  @override
  void dispose() {
    _cashCtrl.dispose();
    _goldCtrl.dispose();
    _investCtrl.dispose();
    _debtCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final cash = double.tryParse(_cashCtrl.text.trim()) ?? 0;
    final gold = double.tryParse(_goldCtrl.text.trim()) ?? 0;
    final invest = double.tryParse(_investCtrl.text.trim()) ?? 0;
    final debt = double.tryParse(_debtCtrl.text.trim()) ?? 0;
    final net = (cash + gold + invest - debt).clamp(0.0, double.infinity);
    setState(() {
      _netWealth = net;
      _zakatDue = net * 0.025;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(
          color: Color(0xF0171C24),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x44FFFFFF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Zakat Calculator (2.5%)',
                style: NoorTheme.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              _numField(_cashCtrl, 'Cash & Bank Balance'),
              _numField(_goldCtrl, 'Gold & Silver Value'),
              _numField(_investCtrl, 'Investments & Savings'),
              _numField(_debtCtrl, 'Immediate Debts / Liabilities'),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: NoorColors.mint,
                  foregroundColor: NoorColors.mintDarkText,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _calculate,
                child: const Text('Calculate Zakat'),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: NoorColors.glassFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: NoorColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Zakatable Wealth: ${_netWealth.toStringAsFixed(0)}',
                      style: NoorTheme.outfit(color: NoorColors.creamMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Zakat Due (2.5%): ${_zakatDue.toStringAsFixed(2)}',
                      style: NoorTheme.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: NoorColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numField(TextEditingController ctrl, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0x14FFFFFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
