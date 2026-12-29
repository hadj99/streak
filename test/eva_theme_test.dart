import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streak/app/theme/app_theme.dart';
import 'package:streak/app/theme/color_themes.dart';
import 'package:streak/app/theme/eva_theme.dart';
import 'package:streak/core/eva/eva_kit.dart';

void main() {
  group('Eva variants', () {
    test('all three variants are registered for the picker', () {
      for (final id in ['eva_nerv', 'eva_02', 'eva_magi']) {
        expect(ColorTheme.isEva(id), isTrue, reason: id);
        expect(ColorTheme.byId(id), isNotNull, reason: id);
      }
      expect(ColorTheme.isEva('catppuccin'), isFalse);
      expect(ColorTheme.isEva(null), isFalse);
      expect(ColorTheme.evaDefaultId, 'eva_nerv');
      // Eva cards lead the picker list.
      expect(ColorTheme.all.take(3).map((t) => t.id),
          containsAll(['eva_nerv', 'eva_02', 'eva_magi']));
    });

    test('the variants actually look different', () {
      final accents = {
        ColorTheme.evaNerv.dark.accent,
        ColorTheme.eva02.dark.accent,
        ColorTheme.evaMagi.dark.accent,
      };
      expect(accents, hasLength(3));
      expect(ColorTheme.evaNerv.dark.background,
          isNot(ColorTheme.evaMagi.dark.background));
    });

    test('MAGI carries the registry monitor palette verbatim', () {
      // eva-sync-styles tokens: --sy-bg #060405, --sy-frame #F08724,
      // --sy-ink #F4E8DC, --sy-mint #5EE39B, --sy-out #E31C18 family.
      final dark = ColorTheme.evaMagi.dark;
      expect(dark.background, const Color(0xFF060405));
      expect(dark.accent, const Color(0xFFF08724));
      expect(dark.text, const Color(0xFFF4E8DC));
      expect(dark.success, const Color(0xFF5EE39B));
      expect(dark.warning, const Color(0xFFF3D76A));
    });
  });

  group('EvaTokens', () {
    test('frame follows the variant and brightness', () {
      final nervDark =
          EvaTokens.forTheme(ColorTheme.evaNerv, Brightness.dark);
      expect(nervDark.isEva, isTrue);
      expect(nervDark.frame, const Color(0xFFF08724));

      final nervLight =
          EvaTokens.forTheme(ColorTheme.evaNerv, Brightness.light);
      expect(nervLight.frame, const Color(0xFFB85C0E));

      final combat =
          EvaTokens.forTheme(ColorTheme.eva02, Brightness.dark);
      expect(combat.frame, const Color(0xFFFF5A26));
    });

    test('non-Eva themes stay plain', () {
      expect(EvaTokens.forTheme(ColorTheme.catppuccin, Brightness.dark).isEva,
          isFalse);
      expect(EvaTokens.forTheme(null, Brightness.dark), EvaTokens.plain);
    });

    test('lerp keeps a defined frame colour', () {
      final a = EvaTokens.forTheme(ColorTheme.evaNerv, Brightness.dark);
      final b = EvaTokens.forTheme(ColorTheme.eva02, Brightness.dark);
      final mid = a.lerp(b, 0.5);
      expect(mid.frame, isNotNull);
      expect(mid.isEva, isTrue);
    });
  });

  group('AppTheme with an Eva variant', () {
    for (final style in [0, 1, 2]) {
      test('style $style gets square framed cards and EvaTokens', () {
        final theme =
            AppTheme.dark(null, style, ColorTheme.evaNerv);
        final eva = theme.extension<EvaTokens>()!;
        expect(eva.isEva, isTrue);

        final shape = theme.cardTheme.shape as RoundedRectangleBorder;
        final radius = (shape.borderRadius as BorderRadius).topLeft.x;
        expect(radius, lessThanOrEqualTo(EvaTokens.radius));
        expect(shape.side.width, 2);
        expect(shape.side.color, eva.frame);
      });
    }

    test('classic themes keep their rounded cards and plain tokens', () {
      final theme = AppTheme.dark(null, 0, ColorTheme.catppuccin);
      final eva = theme.extension<EvaTokens>()!;
      expect(eva.isEva, isFalse);
      final shape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect((shape.borderRadius as BorderRadius).topLeft.x, 24);
    });
  });

  group('Eva widgets', () {
    Widget host(Widget child, {ColorTheme? theme}) => MaterialApp(
          theme: AppTheme.dark(null, 0, theme ?? ColorTheme.evaMagi),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        );

    testWidgets('sync panel shows NOMINAL at full sync', (tester) async {
      await tester.pumpWidget(host(const EvaSyncPanel(
        dateLabel: 'Monday',
        statusText: 'All done',
        done: 3,
        total: 3,
        ratio: 1,
      )));
      expect(find.text('NOMINAL'), findsOneWidget);
      expect(find.text('SYNC RATE'), findsOneWidget);
      expect(find.textContaining('100'), findsWidgets);
      expect(find.byType(EvaMeter), findsOneWidget);
    });

    testWidgets('sync panel shows ALERT at zero progress, STANDBY empty',
        (tester) async {
      await tester.pumpWidget(host(const EvaSyncPanel(
        dateLabel: 'Monday',
        statusText: 'None done',
        done: 0,
        total: 3,
        ratio: 0,
      )));
      expect(find.text('ALERT'), findsOneWidget);

      await tester.pumpWidget(host(const EvaSyncPanel(
        dateLabel: 'Monday',
        statusText: 'No habits',
        done: 0,
        total: 0,
        ratio: 0,
      )));
      expect(find.text('STANDBY'), findsOneWidget);
    });

    testWidgets('status plate defaults and alert fill render', (tester) async {
      await tester.pumpWidget(host(const Column(children: [
        EvaStatusPlate(),
        EvaStatusPlate(tone: EvaTone.ok),
        EvaStatusPlate(tone: EvaTone.warn),
        EvaStatusPlate(tone: EvaTone.alert),
      ])));
      for (final label in ['STANDBY', 'NOMINAL', 'WARNING', 'ALERT']) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('eva widgets survive a non-Eva theme', (tester) async {
      await tester.pumpWidget(host(
        const EvaSyncPanel(
          dateLabel: 'Monday',
          statusText: 'Half',
          done: 1,
          total: 2,
          ratio: 0.5,
        ),
        theme: ColorTheme.catppuccin,
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('NOMINAL'), findsOneWidget);
    });
  });

  group('Eva fonts and shapes (full theme)', () {
    test('Eva text theme uses the bundled Eva faces with style fallback', () {
      final theme = AppTheme.dark(null, 0, ColorTheme.evaNerv);
      expect(theme.fontFamily, evaCondensedFamily);
      expect(theme.textTheme.bodyMedium?.fontFamily, evaCondensedFamily);
      expect(
        theme.textTheme.bodyMedium?.fontFamilyFallback,
        contains(AppTheme.classicFont),
      );
      expect(theme.textTheme.headlineLarge?.fontFamily, evaDisplayFamily);
      expect(theme.textTheme.titleLarge?.fontFamily, evaCondensedFamily);
      expect(theme.textTheme.labelLarge?.fontFamily, evaCondensedFamily);
    });

    test('classic themes keep their own font', () {
      final theme = AppTheme.dark(null, 0, ColorTheme.catppuccin);
      expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.classicFont);
    });

    test('Eva Material shapes are square with frame borders', () {
      final theme = AppTheme.dark(null, 0, ColorTheme.evaMagi);
      final frame =
          EvaTokens.forTheme(ColorTheme.evaMagi, Brightness.dark).frame;

      final chip = theme.chipTheme.shape as RoundedRectangleBorder;
      expect((chip.borderRadius as BorderRadius).topLeft.x, 2);
      expect(chip.side.color, frame);

      final fab =
          theme.floatingActionButtonTheme.shape as RoundedRectangleBorder;
      expect(fab.side.width, 2);

      final menuShape =
          theme.menuTheme.style?.shape?.resolve({}) as RoundedRectangleBorder?;
      expect(menuShape, isNotNull);
      expect((menuShape!.borderRadius as BorderRadius).topLeft.x, 2);

      final segmented =
          theme.segmentedButtonTheme.style?.shape?.resolve({});
      expect(segmented, isA<RoundedRectangleBorder>());

      final appBarShape = theme.appBarTheme.shape as Border?;
      expect(appBarShape?.bottom.color, frame);
      expect(appBarShape?.bottom.width, 2);
    });
  });
}
