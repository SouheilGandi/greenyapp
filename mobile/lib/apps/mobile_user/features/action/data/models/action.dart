class ActionItem {
  final String name;
  final bool state; // true == on
  const ActionItem({required this.name, required this.state});

  factory ActionItem.fromJson(Map<String, dynamic> j) =>
      ActionItem(name: j['name'] as String, state: j['state'] == 'on');

  Map<String, dynamic> toJson() => {
    'name': name,
    'state': state ? 'on' : 'off',
  };
}
