import 'package:app/core/accounting/accounting_controller.dart';
import 'package:app/core/accounting/accounting_models.dart';
import 'package:app/core/accounting/accounting_repository.dart';
import 'package:app/core/api/secure_storage_provider.dart';
import 'package:app/core/workspace/workspace_controller.dart';
import 'package:app/core/workspace/workspace_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

class _Workspace extends WorkspaceController {
  @override
  WorkspaceState build() {
    const workspace = Workspace(id: 'w1', name: 'Farm A', slug: 'farm-a', myRole: 'OWNER');
    return WorkspaceSelected(workspace, [workspace]);
  }
}

/// Stand-in for the server's accounts: create and last-four edits change one list.
class _FakeAccounting extends Fake implements AccountingRepository {
  final accounts = <Account>[const Account(id: 'a1', code: '1010', name: 'Bank Account', type: 'ASSET', kind: 'BANK', isSystemAccount: true, isActive: true)];

  @override
  Future<List<Account>> listAccounts(String workspaceId) async => List.of(accounts);

  @override
  Future<String> getAccountBalance(String workspaceId, String accountId) async => accountId == 'a1' ? '1000.00' : '250.50';

  @override
  Future<Account> createAccount(String workspaceId, {required String code, required String name, required String type, String? kind, String? lastFour}) async {
    final account = Account(id: 'a${accounts.length + 1}', code: code, name: name, type: type, kind: kind ?? 'GENERAL', isSystemAccount: false, isActive: true, lastFour: lastFour);
    accounts.add(account);
    return account;
  }

  @override
  Future<Account> setAccountLastFour(String workspaceId, String accountId, String? lastFour) async {
    final index = accounts.indexWhere((a) => a.id == accountId);
    final old = accounts[index];
    accounts[index] = Account(id: old.id, code: old.code, name: old.name, type: old.type, kind: old.kind, isSystemAccount: old.isSystemAccount, isActive: true, lastFour: lastFour);
    return accounts[index];
  }
}

ProviderContainer _container(_FakeAccounting fake) {
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      workspaceControllerProvider.overrideWith(_Workspace.new),
      accountingRepositoryProvider.overrideWithValue(fake),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('creating a Bank account refreshes the Home bank summary with its real balance and last 4 digits (no circular invalidation)', () async {
    final container = _container(_FakeAccounting());
    // Keep the summary alive, as the Home card does.
    final subscription = container.listen(bankSummaryProvider, (_, _) {});
    addTearDown(subscription.close);

    var summary = await container.read(bankSummaryProvider.future);
    expect(summary.lines.map((l) => l.account.name), ['Bank Account']);
    expect(summary.total, '1000.0000');

    await container.read(accountsControllerProvider.future);
    await container.read(accountsControllerProvider.notifier).create(code: '1020', name: 'HBL Current', type: 'ASSET', kind: 'BANK', lastFour: '8976');

    summary = await container.read(bankSummaryProvider.future);
    expect(summary.lines.map((l) => l.account.name), ['Bank Account', 'HBL Current']);
    expect(summary.lines.last.account.lastFour, '8976');
    expect(summary.lines.last.balance, '250.50');
    expect(summary.total, '1250.5000');
  });

  test('editing the last 4 digits refreshes the summary, and clearing them removes the digits', () async {
    final container = _container(_FakeAccounting());
    final subscription = container.listen(bankSummaryProvider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(bankSummaryProvider.future);
    await container.read(accountsControllerProvider.future);

    await container.read(accountsControllerProvider.notifier).setLastFour('a1', '4321');
    var summary = await container.read(bankSummaryProvider.future);
    expect(summary.lines.single.account.lastFour, '4321');

    await container.read(accountsControllerProvider.notifier).setLastFour('a1', null);
    summary = await container.read(bankSummaryProvider.future);
    expect(summary.lines.single.account.lastFour, isNull);
  });
}
