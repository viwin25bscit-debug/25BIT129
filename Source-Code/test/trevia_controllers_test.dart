import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trevia/models/app_settings.dart';
import 'package:trevia/models/community_models.dart';
import 'package:trevia/models/feed_post.dart';
import 'package:trevia/models/plantation_record.dart';
import 'package:trevia/services/export_backup_service.dart';
import 'package:trevia/services/storage_service.dart';
import 'package:trevia/state/community_feed_controller.dart';
import 'package:trevia/state/events_controller.dart';
import 'package:trevia/state/favourites_controller.dart';
import 'package:trevia/state/plantation_records_controller.dart';
import 'package:trevia/state/planting_list_controller.dart';

void main() {
  test('FavouritesController toggles and persists IDs', () async {
    final storage = InMemoryStorageService();
    final controller = FavouritesController(storage);
    await controller.load();

    expect(controller.count, 0);
    await controller.toggleFavourite('tree-neem');
    expect(controller.isFavourite('tree-neem'), isTrue);
    expect(controller.count, 1);

    final reloaded = FavouritesController(storage);
    await reloaded.load();
    expect(reloaded.isFavourite('tree-neem'), isTrue);

    await reloaded.toggleFavourite('tree-neem');
    expect(reloaded.count, 0);
  });

  test('PlantingListController manages quantities and totals', () async {
    final storage = InMemoryStorageService();
    final controller = PlantingListController(storage);
    await controller.load();

    await controller.addOrIncrement('tree-neem', by: 2);
    await controller.addOrIncrement('tree-peepal');
    expect(controller.quantityFor('tree-neem'), 2);
    expect(controller.totalSaplings, 3);

    await controller.decrement('tree-neem');
    expect(controller.quantityFor('tree-neem'), 1);

    await controller.remove('tree-peepal');
    expect(controller.contains('tree-peepal'), isFalse);
    expect(controller.totalSaplings, 1);
  });

  test('PlantationRecordsController supports CRUD and 5 growth statuses',
      () async {
    final storage = InMemoryStorageService();
    final controller = PlantationRecordsController(storage);
    await controller.load();

    final initialCount = controller.recordCount;
    final rec = PlantationRecord(
      id: 'test-rec',
      speciesName: 'Mango',
      quantity: 5,
      plantedDate: DateTime(2026, 12, 1),
      location: 'Test Park',
      growthStage: GrowthStage.planned,
      heightCm: 20,
    );

    await controller.addRecord(rec);
    expect(controller.recordCount, initialCount + 1);
    expect(controller.treesByStage(GrowthStage.planned), 5);

    await controller.updateGrowthStage('test-rec', GrowthStage.healthy);
    expect(controller.treesByStage(GrowthStage.planned), 0);
    expect(
      controller.records.firstWhere((r) => r.id == 'test-rec').growthStage,
      GrowthStage.healthy,
    );

    await controller.deleteRecord('test-rec');
    expect(controller.recordCount, initialCount);
  });

  test('EventsController prevents duplicate registration and supports withdraw',
      () async {
    final storage = InMemoryStorageService();
    final controller = EventsController(storage);
    await controller.load();

    final event = const PlantingEvent(
      id: 'ev-test',
      title: 'Test Drive',
      location: 'Park B',
      dateLabel: 'Jan 20 • 8:00 AM',
      volunteersCount: 5,
      targetSaplings: 25,
      status: EventStatus.upcoming,
    );

    await controller.addEvent(event);
    expect(await controller.registerForEvent('ev-test'), isTrue);
    // Duplicate registration must be prevented
    expect(await controller.registerForEvent('ev-test'), isFalse);
    expect(
      controller.events.firstWhere((e) => e.id == 'ev-test').volunteersCount,
      6,
    );

    expect(await controller.withdrawFromEvent('ev-test'), isTrue);
    expect(controller.isRegistered('ev-test'), isFalse);
    expect(
      controller.events.firstWhere((e) => e.id == 'ev-test').volunteersCount,
      5,
    );
  });

  test('CommunityFeedController publishes posts and toggles likes', () async {
    final storage = InMemoryStorageService();
    final controller = CommunityFeedController(storage);
    await controller.load();

    final post = FeedPost(
      id: 'post-test',
      authorName: 'Tester',
      authorInitials: 'TT',
      authorRole: 'Volunteer',
      type: FeedPostType.planting,
      title: 'Planted 10 saplings',
      body: 'Great morning drive.',
      createdAt: DateTime.now(),
    );

    await controller.addPost(post);
    expect(controller.posts.any((p) => p.id == 'post-test'), isTrue);

    await controller.toggleLike('post-test');
    final liked = controller.posts.firstWhere((p) => p.id == 'post-test');
    expect(liked.isLiked, isTrue);
    expect(liked.likesCount, 1);
  });

  test('ExportBackupService generates valid CSV, PDF, and validated JSON', () {
    final records = [
      PlantationRecord(
        id: 'r1',
        speciesName: 'Neem',
        quantity: 10,
        plantedDate: DateTime(2026, 12, 10),
        location: 'Park, Zone A',
        growthStage: GrowthStage.healthy,
        heightCm: 80,
        notes: 'Healthy "strong" growth',
      ),
    ];

    final csv = ExportBackupService.buildPlantationRecordsCsv(records);
    expect(csv, contains('ID,Species,Quantity,Planted Date'));
    expect(csv, contains('"Park, Zone A"'));
    expect(csv, contains('"Healthy ""strong"" growth"'));

    final pdf = ExportBackupService.buildPlantationReportPdf(
      profileName: 'TREVIA Planter',
      records: records,
      eventsJoined: 2,
      plannedSaplings: 8,
    );
    expect(ascii.decode(pdf.sublist(0, 8)), '%PDF-1.4');

    final backup = ExportBackupService.createBackupJson(
      settings: const AppSettings(profileName: 'Aarav'),
      favouriteTreeIds: {'tree-neem'},
      plantingList: {'tree-neem': 3},
      records: records,
      events: const [],
      registeredEventIds: const {},
      posts: const [],
    );
    final parsed = ExportBackupService.validateAndParseBackupJson(backup);
    expect(parsed.settings.profileName, 'Aarav');
    expect(parsed.records.length, 1);

    expect(
      () => ExportBackupService.validateAndParseBackupJson('{"app":"OTHER"}'),
      throwsFormatException,
    );
  });
}
