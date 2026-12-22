import 'package:flutter_test/flutter_test.dart';
import 'package:overwatch_tracker/api/generated/api_models.dart';

void main() {
  test('game mode queues use the generated string-enum contract', () {
    final mode = GameModeDto(
      id: 1,
      slug: 'role-queue',
      name: '5v5 Role Queue',
      teamSize: 5,
      rankSystem: RankSystem.standard,
      allowedQueues: [QueueType.tank, QueueType.open],
      displayOrder: 1,
      isActive: true,
    );

    expect(mode.toJson()['allowedQueues'], ['Tank', 'Open']);
    expect(
      GameModeDto.fromJson(mode.toJson()).allowedQueues,
      [QueueType.tank, QueueType.open],
    );
  });

  test('game request serializes queue, rank and timestamp from generated types', () {
    final request = SaveGameRequest(
      seasonId: 12,
      queue: QueueType.damage,
      mapId: 4,
      heroIds: [7, 9],
      squadMembers: ['Player'],
      allyScore: 3,
      enemyScore: 1,
      isPlacement: false,
      playedAt: DateTime.utc(2026, 12, 22, 14, 30),
      rank: RankInput(tier: 2, division: 4, progress: 68),
    );

    final json = request.toJson();
    expect(json['queue'], 'Damage');
    expect(json['rank'], {'tier': 2, 'division': 4, 'progress': 68});
    expect(json['playedAt'], '2026-12-22T14:30:00.000Z');
  });

  test('generated decimal response models preserve nulls and numeric values', () {
    final progress = AverageProgressDto.fromJson({
      'averageWin': null,
      'averageLoss': 3,
    });

    expect(progress.averageWin, isNull);
    expect(progress.averageLoss, 3.0);
    expect(progress.toJson()['averageWin'], isNull);
  });
}