import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yt_playlist_downloader/application/drafts_controller.dart';
import 'package:yt_playlist_downloader/ui/foundation_app.dart';
import 'package:yt_playlist_downloader/ui/processing_screen.dart';
import 'package:yt_playlist_downloader/ui/theme.dart';

import 'review_widget_test.dart' show ReviewWidgetPort;
import 'test_support.dart';

const previews = bool.fromEnvironment('INTERFACE_PREVIEWS');
const boundaryKey = Key('interface-preview');

Future<void> capture(WidgetTester tester, String name) async {
  if (!previews) return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final image = await boundary.toImage();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final folder = Directory('build/interface-previews')
        ..createSync(recursive: true);
      await File('${folder.path}/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  setUpAll(() async {
    if (!previews) return;
    final sdk = Platform.environment['FLUTTER_ROOT'];
    for (final font in [
      ('Roboto', 'Roboto-Regular.ttf'),
      ('MaterialIcons', 'MaterialIcons-Regular.otf'),
    ]) {
      final loader = FontLoader(font.$1)
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File('$sdk/bin/cache/artifacts/material_fonts/${font.$2}')
                  .readAsBytes(),
            ),
          ),
        );
      await loader.load();
    }
  });

  for (final width in [320.0, 390.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'import and saved draft remain reachable at $width and ${scale}x text',
        (tester) async {
          final f = (await tester.runAsync(Fixture.open))!;
          final job = (await tester.runAsync(f.draft))!;
          final drafts = DraftsController(
            jobs: f.jobs,
            workspace: f.workspace,
            vault: MemoryVault(),
          );
          await tester.runAsync(drafts.load);
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final semantics = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: appTheme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                    disableAnimations: true,
                  ),
                  child: RepaintBoundary(key: boundaryKey, child: child!),
                ),
                home: DraftsScreen(
                  controller: drafts,
                  recoveredAttempts: 0,
                  media: ReviewWidgetPort(f),
                ),
              ),
            );
            await tester.pumpAndSettle();
            await capture(tester, 'import-${width.toInt()}-${scale.toInt()}x');
            final save = find.byKey(const Key('save-draft'));
            await tester.scrollUntilVisible(
              save,
              180,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.ensureVisible(save);
            await tester.pumpAndSettle();
            expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
            final open = find.byKey(Key('open-job-${job.id}'));
            await tester.scrollUntilVisible(
              open,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.ensureVisible(open);
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            expect(tester.widget<OutlinedButton>(open).onPressed, isNotNull);
            expect(find.byKey(Key('draft-added-${job.id}')), findsOneWidget);
            expect(tester.takeException(), isNull);
          } finally {
            semantics.dispose();
            await tester.pumpWidget(const SizedBox.shrink());
            drafts.dispose();
            await tester.runAsync(f.close);
          }
        },
      );
    }
  }

  if (previews) {
    testWidgets('render actual native review at phone and desktop widths', (
      tester,
    ) async {
      final f = (await tester.runAsync(Fixture.open))!;
      final job = (await tester.runAsync(f.draft))!;
      await tester.runAsync(() async {
        await f.ready(await f.track(job));
        await f.review(job);
      });
      final drafts = DraftsController(
        jobs: f.jobs,
        workspace: f.workspace,
        vault: MemoryVault(),
      );
      await tester.runAsync(drafts.load);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: FoundationApp(controller: drafts, media: ReviewWidgetPort(f)),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.byKey(Key('open-job-${job.id}'));
      await tester.scrollUntilVisible(
        open,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      for (var attempt = 0; attempt < 250; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
        if (find.byType(ProcessingScreen).evaluate().isNotEmpty &&
            tester
                    .widget<ProcessingScreen>(find.byType(ProcessingScreen))
                    .controller
                    .job !=
                null) {
          break;
        }
      }
      expect(
        tester
            .widget<ProcessingScreen>(find.byType(ProcessingScreen))
            .controller
            .job,
        isNotNull,
      );
      await tester.pumpAndSettle();
      for (final width in [1440.0, 390.0]) {
        tester.view.physicalSize = Size(width, 1000);
        await tester.pumpAndSettle();
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        await tester.pumpAndSettle();
        await capture(tester, 'review-${width.toInt()}');
        final edit = find.byKey(const Key('review-edit-1'));
        await tester.scrollUntilVisible(
          edit,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(edit);
        await tester.pumpAndSettle();
        await capture(tester, 'tracks-${width.toInt()}');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      drafts.dispose();
      await tester.runAsync(f.close);
    });
  }
}
