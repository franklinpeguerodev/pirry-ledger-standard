import '../../../providers.dart';

import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';

import '../data/debts_repository.dart';
import '../debt_providers.dart';
import '../../../shared/widgets/standard_brand.dart';

class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key});
  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  late Future<List<DebtSummary>> _debts = _load();
  bool _settled = false;
  Future<List<DebtSummary>> _load() => ref.read(debtsRepositoryProvider).list();
  Future<void> _refresh() async {
    final request = _load();
    setState(() {
      _debts = request;
    });
    try {
      await request;
    } catch (_) {
      /* El FutureBuilder presenta el error. */
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(invoiceHistoryRevisionProvider, (_, _) => _refresh());
    return Scaffold(
      appBar: AppBar(
        title: const StandardBrand(),
        actions: const [ProfileAction()],
      ),
      body: RefreshableContent(
        onRefresh: _refresh,
        child: Column(
          children: [
            const ListTile(title: Text('Deudas de mi sucursal')),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Pendientes')),
                  ButtonSegment(value: true, label: Text('Saldadas')),
                ],
                selected: {_settled},
                onSelectionChanged: (value) =>
                    setState(() => _settled = value.single),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<DebtSummary>>(
                future: _debts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return Center(
                      child: Text(
                        error is ApiException ? error.message : 'No se pudieron cargar las deudas. Desliza hacia abajo para consultar de nuevo.',
                      ),
                    );
                  }
                  final debts = snapshot.data!
                      .where((debt) => debt.isSettled == _settled)
                      .toList();
                  if (debts.isEmpty) {
                    return const Center(
                      child: Text('Sin deudas en esta lista.'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: debts.length,
                    itemBuilder: (context, index) {
                      final debt = debts[index];
                      return Card(
                        child: ListTile(
                          title: Text(debt.debtorName),
                          subtitle: Text(
                            '${debt.statusLabel}\nSaldo RD\$ ${debt.outstandingAmount.toStringAsFixed(2)}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await context.push('/debts/${debt.invoiceId}');
                            if (mounted) _refresh();
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
