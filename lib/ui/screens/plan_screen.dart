import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repository.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../common.dart';
import '../help.dart';

/// Allocation plan for the next payday. Never changes the running cycle.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  final _salary = TextEditingController();
  final _amounts = <int, TextEditingController>{};
  MasterData? _master;

  Repository get repo => ref.read(repositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final master = MasterData(
      groups: await repo.groups(),
      envelopes: await repo.envelopes(),
      destinations: await repo.destinations(),
    );
    _salary.text = number(await repo.baseSalary());
    _salary.addListener(() => setState(() {}));
    for (final e in master.activeEnvelopes) {
      _amounts[e.id] = amountController(e.planned)..addListener(() => setState(() {}));
    }
    setState(() => _master = master);
  }

  int get _total => _amounts.values.fold(0, (a, c) => a + (parseAmount(c.text) ?? 0));

  @override
  Widget build(BuildContext context) {
    final master = _master;
    if (master == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final salary = parseAmount(_salary.text) ?? 0;
    final left = salary - _total;
    final over = left < 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Rencana alokasi'), actions: const [HelpButton(Help.plan)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const Text(
            'Rencana ini tidak mengubah siklus yang sedang berjalan. '
            'Dipakai sebagai isian awal saat kamu menekan Gajian berikutnya.',
          ),
          const SizedBox(height: 16),
          AmountField(controller: _salary, label: 'Gaji pokok', validator: (_) => null),
          for (final (g, list) in master.envelopesByGroup()) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text(g.name, style: Theme.of(context).textTheme.titleSmall)),
                  Money(list.fold(0, (a, e) => a + (parseAmount(_amounts[e.id]!.text) ?? 0))),
                ],
              ),
            ),
            for (final e in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AmountField(controller: _amounts[e.id]!, label: e.name, validator: (_) => null),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total ${rupiah(_total)} dari ${rupiah(salary)}'),
                    Text(
                      over ? 'Kelebihan ${rupiah(-left)}' : 'Belum dialokasikan ${rupiah(left)}',
                      style: TextStyle(color: over ? deficitColor : null, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: over
                    ? null
                    : () async {
                        final ok = await attempt(context, () async {
                          await repo.setSetting(SettingKey.baseSalary, '$salary');
                          await repo.savePlan({
                            for (final e in _amounts.entries) e.key: parseAmount(e.value.text) ?? 0,
                          });
                        });
                        if (ok && context.mounted) {
                          showMessage(context, 'Rencana alokasi disimpan');
                          context.pop();
                        }
                      },
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
