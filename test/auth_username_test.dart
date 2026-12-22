import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/domain/repositories/session_repository.dart';
import 'package:ebike_customer/domain/usecases/auth_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

class _CredentialRepository implements AuthRepository {
  final Map<(String, String), String> users;
  final List<(String, String)> calls = [];
  _CredentialRepository(this.users);
  @override
  Future<String?> login(String username, String password) async {
    calls.add((username, password));
    return users[(username, password)];
  }
}

class _Session implements SessionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'uppercase login uses lowercase username and original password',
    () async {
      final repository = _CredentialRepository({
        ('alice_123', 'AbC'): 'modern',
      });
      final auth = AuthUseCases(repository, _Session());
      expect(await auth.login('ALICE_123', 'AbC'), 'modern');
      expect(repository.calls, [('alice_123', 'AbC')]);
    },
  );
  test('legacy exact mixed-case username with spaces and punctuation remains valid', () async {
    final repository = _CredentialRepository({
      ('Old User-9', 'Secret'): 'legacy',
    });
    final auth = AuthUseCases(repository, _Session());
    expect(await auth.login('Old User-9', 'Secret'), 'legacy');
    expect(repository.calls, [
      ('old user-9', 'Secret'),
      ('Old User-9', 'Secret'),
    ]);
    repository.calls.clear();
    expect(await auth.login('Old User-9', 'wrong'), isNull);
    expect(repository.calls, [
      ('old user-9', 'wrong'),
      ('Old User-9', 'wrong'),
    ]);
  });
  test(
    'lowercase legacy username is not restricted by new-client validation',
    () async {
      final repository = _CredentialRepository({('old user+7', 'p'): 'legacy'});
      final auth = AuthUseCases(repository, _Session());
      expect(await auth.login('OLD USER+7', 'p'), 'legacy');
      expect(repository.calls, [('old user+7', 'p')]);
      repository.calls.clear();
      expect(await auth.login('old user+7', 'wrong'), isNull);
      expect(repository.calls, [('old user+7', 'wrong')]);
    },
  );
}
