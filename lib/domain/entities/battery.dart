/// Battery identity and its assignment-specific main flag, independent of how
/// it is encoded for persistence.
class Battery {
  final String id;
  final bool isMain;
  const Battery({required this.id, this.isMain = false});

  @override
  bool operator ==(Object other) =>
      other is Battery && other.id == id && other.isMain == isMain;

  @override
  int get hashCode => Object.hash(id, isMain);
}
