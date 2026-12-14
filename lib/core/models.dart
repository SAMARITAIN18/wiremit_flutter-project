class ActivityItem {
  final String id, name, description, date, status;
  final double amount;
  const ActivityItem(
      {required this.id,
      required this.name,
      required this.description,
      required this.date,
      required this.status,
      required this.amount});
  factory ActivityItem.fromJson(Map<String, dynamic> j) => ActivityItem(
      id: j['id'],
      name: j['name'],
      description: j['description'],
      date: j['date'],
      status: j['status'],
      amount: (j['amount'] as num).toDouble());
}

class DashboardData {
  final String name, initials, identityStatus, walletStatus, last4, expiry;
  final double balance;
  final List<ActivityItem> activity;
  const DashboardData(
      {required this.name,
      required this.initials,
      required this.balance,
      required this.identityStatus,
      required this.walletStatus,
      required this.last4,
      required this.expiry,
      required this.activity});
  factory DashboardData.fromJson(Map<String, dynamic> j) => DashboardData(
      name: j['customer']['name'],
      initials: j['customer']['initials'],
      balance: (j['balance'] as num).toDouble(),
      identityStatus: j['identityStatus'],
      walletStatus: j['card']['walletStatus'],
      last4: j['card']['last4'],
      expiry: j['card']['expiry'],
      activity: (j['activity'] as List)
          .map((e) => ActivityItem.fromJson(e))
          .toList());
  DashboardData copyWith({String? identityStatus, String? walletStatus}) =>
      DashboardData(
          name: name,
          initials: initials,
          balance: balance,
          identityStatus: identityStatus ?? this.identityStatus,
          walletStatus: walletStatus ?? this.walletStatus,
          last4: last4,
          expiry: expiry,
          activity: activity);
}
