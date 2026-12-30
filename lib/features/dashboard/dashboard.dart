import '../../core/http/api_models.dart';

enum LeadStage {
  fresh('NEW', 'Yeni'),
  contacted('CONTACTED', 'İletişim kuruldu'),
  qualified('QUALIFIED', 'Nitelikli'),
  proposal('PROPOSAL', 'Teklif'),
  won('WON', 'Kazanıldı'),
  lost('LOST', 'Kaybedildi');

  const LeadStage(this.code, this.label);
  final String code, label;
}

enum Resource {
  users('Kullanıcılar'),
  customers('Müşteriler'),
  leads('Satış fırsatları'),
  teams('Ekipler');

  const Resource(this.label);
  final String label;
}

class Dashboard {
  Dashboard._(
    this.customers,
    this.activeUsers,
    this.teams,
    this.leadsByStatus,
    this.quota,
  );
  final int customers, activeUsers, teams;
  final Map<LeadStage, int> leadsByStatus;
  final Map<Resource, Quota> quota;

  int get totalLeads =>
      leadsByStatus.values.fold(0, (sum, count) => sum + count);
  bool get emptyCrm => customers == 0 && totalLeads == 0;

  factory Dashboard.fromJson(Object? data) {
    final json = requiredValue<JsonObject>(data);
    final stages = requiredValue<JsonObject>(json['leadsByStatus']);
    final limits = requiredValue<JsonObject>(json['quota']);
    int count(Object? raw) {
      final value = requiredValue<int>(raw);
      if (value < 0) throw const FormatException();
      return value;
    }

    final quotas = <Resource, Quota>{};
    for (final resource in Resource.values) {
      final limit = Quota.fromJson(
        requiredValue<JsonObject>(limits[resource.name]),
      );
      if (limit.used < 0 || limit.max < 0) throw const FormatException();
      quotas[resource] = limit;
    }
    return Dashboard._(
      count(json['customers']),
      count(json['activeUsers']),
      count(json['teams']),
      Map.unmodifiable({
        for (final stage in LeadStage.values) stage: count(stages[stage.code]),
      }),
      Map.unmodifiable(quotas),
    );
  }

  JsonObject toJson() => {
    'customers': customers,
    'activeUsers': activeUsers,
    'teams': teams,
    'leadsByStatus': {
      for (final entry in leadsByStatus.entries) entry.key.code: entry.value,
    },
    'quota': {
      for (final entry in quota.entries)
        entry.key.name: {'used': entry.value.used, 'max': entry.value.max},
    },
  };
}
