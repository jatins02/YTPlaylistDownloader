import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yt_playlist_downloader/application/drafts_controller.dart';
import 'package:yt_playlist_downloader/data/enrichment_repository.dart';
import 'package:yt_playlist_downloader/domain/credential.dart';
import 'package:yt_playlist_downloader/domain/enrichment.dart';
import 'package:yt_playlist_downloader/domain/failure.dart';
import 'package:yt_playlist_downloader/domain/models.dart';
import 'package:yt_playlist_downloader/domain/playlist_url.dart';
import 'package:yt_playlist_downloader/platform/media_port.dart';
import 'package:yt_playlist_downloader/ui/foundation_app.dart';
import 'package:yt_playlist_downloader/ui/processing_screen.dart';
import 'package:yt_playlist_downloader/ui/theme.dart';

import 'test_support.dart';

Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (done()) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('The naming setup action did not finish.');
}

void main() {
  late Fixture f;
  late SetupVault vault;
  late SetupNamingPort media;
  late DraftsController drafts;
  bool closed = false;
  setUp(() async {
    closed = false;
    f = await Fixture.open();
    vault = SetupVault();
    media = SetupNamingPort(f, vault);
    drafts = DraftsController(
      jobs: f.jobs,
      workspace: f.workspace,
      vault: vault,
    );
  });
  tearDown(() async {
    if (!closed) {
      drafts.dispose();
      await TestWidgetsFlutterBinding.ensureInitialized().runAsync(f.close);
    }
  });
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      // Let an in-flight polling read finish before closing the SQLite fixture.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      drafts.dispose();
      await f.close();
    });
    closed = true;
  }

  Future<TrackRecord> prepared() async {
    final job = await f.draft();
    var track = await f.ready(
      await f.jobs.addSourceTrack(
        jobId: job.id,
        position: 1,
        videoId: 'abcdefghijk',
        sourceTitle: 'Original source title',
        metadata: SongMetadata(
          title: 'Original source title',
          artists: [],
          needsReview: true,
        ),
      ),
    );
    await f.review(job);
    await f.jobs.editMetadata(
      trackId: track.id,
      revision: track.revision,
      candidate: SongMetadata(
        title: 'My edited title',
        artists: [],
        needsReview: true,
      ),
      fields: {MetadataField.title},
    );
    track = await f.jobs.getTrack(track.id);
    await media.enrich(job.id);
    await drafts.load();
    return track;
  }

  Future<void> home(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: DraftsScreen(
          controller: drafts,
          recoveredAttempts: 0,
          media: media,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String jobId) async {
    final button = find.byKey(Key('open-job-$jobId'));
    await tester.scrollUntilVisible(
      button,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await waitFor(
      tester,
      () => find.byKey(const Key('naming-status')).evaluate().isNotEmpty,
    );
  }

  testWidgets(
    'saving a key retries an existing playlist exactly once and retains human naming',
    (tester) async {
      final track = (await tester.runAsync(prepared))!;
      final audioBefore = await tester.runAsync(
        () => f.db.query(
          'assets',
          columns: ['id'],
          where: 'track_id=?',
          whereArgs: [track.id],
        ),
      );
      await home(tester);
      await open(tester, track.jobId);
      final state = tester
          .widget<ProcessingScreen>(find.byType(ProcessingScreen))
          .controller;
      final repair = find.byKey(const Key('fix-naming-key'));
      await tester.scrollUntilVisible(
        repair,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(repair);
      await tester.pumpAndSettle();
      await tester.tap(repair);
      await tester.pumpAndSettle();
      expect(find.text('Save key and retry naming'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('groq-key-input')),
        'gsk_fictionaltestkeyabcdefghijklmnop',
      );
      vault.failSave = true;
      await tester.tap(find.text('Save key and retry naming'));
      await tester.pumpAndSettle();
      expect(media.calls, 1);
      expect(find.text('Synthetic keyring unavailable.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      vault.failSave = false;
      await tester.tap(find.text('Save key and retry naming'));
      await waitFor(tester, () => media.calls == 2 && !state.commanding);
      expect(await tester.runAsync(vault.hasGroqKey), isTrue);
      expect(find.byType(AlertDialog), findsNothing);
      expect(state.enrichment[track.id]!.naming, NamingState.complete);
      expect(state.tracks.single.metadata.title, 'My edited title');
      expect(state.tracks.single.metadata.artists, ['Mira Vale']);
      expect(state.failure, isNull);
      expect(
        await tester.runAsync(
          () => f.db.query(
            'assets',
            columns: ['id'],
            where: 'track_id=?',
            whereArgs: [track.id],
          ),
        ),
        audioBefore,
      );
      expect(tester.takeException(), isNull);
      await finish(tester);
    },
  );

  for (final save in [false, true]) {
    testWidgets(
      'AI suggestion stays explicit through ${save ? 'Save' : 'Cancel'}',
      (tester) async {
        final track = (await tester.runAsync(prepared))!;
        await tester.runAsync(() async {
          await vault.saveGroqKey(
            ApiKey.parse('gsk_fictionaltestkeyabcdefghijklmnop'),
          );
          await media.enrich(track.jobId);
        });
        await home(tester);
        await open(tester, track.jobId);
        final name = find.byKey(Key('metadata-name-${track.id}'));
        await tester.scrollUntilVisible(
          name,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester.widget<SelectableText>(name).data,
          contains('My edited title'),
        );
        expect(find.byKey(const Key('original-source-1')), findsOneWidget);
        final edit = find.byKey(const Key('review-edit-1'));
        await tester.scrollUntilVisible(
          edit,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(edit);
        await tester.pumpAndSettle();
        await tester.tap(edit);
        await waitFor(
          tester,
          () =>
              find.byKey(const Key('use-ai-suggestion')).evaluate().isNotEmpty,
        );
        final use = find.byKey(const Key('use-ai-suggestion'));
        await tester.ensureVisible(use);
        await tester.pumpAndSettle();
        await tester.tap(use);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('review-title')))
              .controller!
              .text,
          'Formatted AI title',
        );
        expect(
          (await tester.runAsync(() => f.jobs.getTrack(track.id)))!
              .metadata
              .title,
          'My edited title',
        );
        final action = save
            ? find.byKey(const Key('save-review-edit'))
            : find.text('Cancel');
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await waitFor(
          tester,
          () => find.byType(AlertDialog).evaluate().isEmpty,
        );
        final after = (await tester.runAsync(() => f.jobs.getTrack(track.id)))!;
        expect(
          after.metadata.title,
          save ? 'Formatted AI title' : 'My edited title',
        );
        if (save) {
          expect(after.metadata.artists, ['Mira Vale']);
          expect(after.metadata.featuredArtists, ['Jun Park']);
          expect(after.metadata.version, 'Live');
          expect(after.metadata.album, 'Night Lines');
        }
        expect(after.sourceTitle, track.sourceTitle);
        expect(after.id, track.id);
        await finish(tester);
      },
    );
  }

  testWidgets('closing key entry makes no request and does not save the key', (
    tester,
  ) async {
    final track = (await tester.runAsync(prepared))!;
    await home(tester);
    await open(tester, track.jobId);
    await tester.tap(find.byTooltip('AI key settings'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('groq-key-input')),
      'gsk_fictionaltestkeyabcdefghijklmnop',
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(media.calls, 1);
    expect(await tester.runAsync(vault.hasGroqKey), isFalse);
    await finish(tester);
  });
  testWidgets('saving a key on home stores it without requesting naming', (
    tester,
  ) async {
    await tester.runAsync(prepared);
    await home(tester);
    await tester.tap(find.byTooltip('AI key settings'));
    await tester.pumpAndSettle();
    expect(find.text('Save key'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('groq-key-input')),
      'gsk_fictionaltestkeyabcdefghijklmnop',
    );
    await tester.tap(find.text('Save key'));
    await waitFor(tester, () => find.byType(AlertDialog).evaluate().isEmpty);
    expect(await tester.runAsync(vault.hasGroqKey), isTrue);
    expect(media.calls, 1);
    await finish(tester);
  });
}

final class SetupVault implements CredentialVault {
  ApiKey? key;
  bool failSave = false;
  @override
  Future<bool> hasGroqKey() async => key != null;
  @override
  Future<ApiKey?> readGroqKey() async => key;
  @override
  Future<void> saveGroqKey(ApiKey value) async {
    if (failSave) {
      throw const AppFailure(
        FailureCode.storageUnavailable,
        'Synthetic keyring unavailable.',
      );
    }
    key = value;
  }

  @override
  Future<void> removeGroqKey() async {
    key = null;
  }
}

/// UI-only provider boundary; real HTTP/schema and worker tests are separate.
final class SetupNamingPort implements EnrichingMediaPort {
  SetupNamingPort(this.f, this.vault);
  final Fixture f;
  final SetupVault vault;
  int calls = 0;
  @override
  Future<MediaCapabilities> capabilities() async => const MediaCapabilities(
    platform: DevicePlatform.linux,
    canAcquire: true,
    canEnrich: true,
    canTag: true,
  );
  @override
  Future<void> enrich(String jobId, {bool retry = true}) async {
    calls++;
    final repo = EnrichmentRepository(f.jobs);
    for (final track in await f.jobs.listTracks(jobId)) {
      final ticket = await repo.begin(track.id);
      if (!await vault.hasGroqKey()) {
        await repo.naming(
          ticket,
          EnrichmentOptions(),
          failure: FailureCode.aiCredentialMissing,
        );
      } else {
        await repo.naming(
          ticket,
          EnrichmentOptions(),
          result: NamingResult(
            SongMetadata(
              title: 'Formatted AI title',
              artists: ['Mira Vale'],
              featuredArtists: ['Jun Park'],
              version: 'Live',
              album: 'Night Lines',
            ),
            null,
          ),
        );
      }
      await repo.finish(ticket);
    }
  }

  @override
  Future<Uint8List?> coverBytes(String jobId, String assetId) async => null;
  @override
  Future<EnrichmentOptions> metadataOptions() async => EnrichmentOptions();
  @override
  Future<void> saveMetadataOptions(EnrichmentOptions options) async {}
  @override
  Future<void> acquire({
    required PlaylistUrl playlist,
    required String jobId,
  }) async {}
  @override
  Future<void> cancel(String jobId) async {}
  @override
  Future<void> export(ExportSnapshot snapshot) async {}
}
