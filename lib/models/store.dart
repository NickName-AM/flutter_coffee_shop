class Store {
  final String id;
  final String name;
  final double distanceMiles;
  final int readyMinutes;
  final bool isOpen;

  const Store({
    required this.id,
    required this.name,
    required this.distanceMiles,
    required this.readyMinutes,
    this.isOpen = true,
  });

  @override
  bool operator ==(Object other) => other is Store && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
