import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParityFixture {
  const ParityFixture({
    required this.logicalDate,
    required this.selectedPetId,
    required this.selectedPetName,
  });

  final DateTime logicalDate;
  final String selectedPetId;
  final String selectedPetName;

  static final foundation = ParityFixture(
    logicalDate: DateTime(2026, 6, 20),
    selectedPetId: 'momo',
    selectedPetName: '小鸡毛',
  );
}

final parityFixtureProvider = Provider<ParityFixture?>((ref) => null);

DateTime appLogicalNow(Ref ref) {
  return ref.watch(parityFixtureProvider)?.logicalDate ?? DateTime.now();
}

DateTime readAppLogicalNow(Ref ref) {
  return ref.read(parityFixtureProvider)?.logicalDate ?? DateTime.now();
}
