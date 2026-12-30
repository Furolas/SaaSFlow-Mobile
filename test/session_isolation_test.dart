import 'package:flutter_test/flutter_test.dart';
import 'package:saasflow_mobile/core/http/api_models.dart';
import 'package:saasflow_mobile/features/customers/providers.dart';
import 'package:saasflow_mobile/features/leads/providers.dart';

import 'customers_test.dart' as customers;
import 'leads_test.dart' as leads;

void main() {
  test('Açık müşteri ve fırsat dinleyicileri izin veya şirket değişince önceki veriyi sunmaz', () async {
    final c = customers.Fixture();
    final l = leads.Fixture();
    final customer = customerProvider(customers.key);
    final lead = leadProvider(leads.key);
    final cs = c.container.listen(customer, (_, _) {});
    addTearDown(cs.close);
    final ls = l.container.listen(lead, (_, _) {});
    addTearDown(ls.close);
    await c.container.read(customer.future);
    await l.container.read(lead.future);
    c.session.updateProfile({'permissions': <String>[]});
    l.session.updateProfile({'companyId': 'another'});
    final denied = throwsA(
      isA<ApiError>().having((e) => e.kind, 'kind', ApiFailure.forbidden),
    );
    await expectLater(c.container.read(customer.future), denied);
    await expectLater(l.container.read(lead.future), denied);
    expect(c.adapter.calls.length, 1);
    expect(l.adapter.calls.length, 1);
  });
}
