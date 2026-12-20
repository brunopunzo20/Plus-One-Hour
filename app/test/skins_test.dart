import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/clock/clock_skins.dart';
import 'package:plus_one_hour/settings/skin_store.dart';
import 'package:plus_one_hour/settings/skins_screen.dart';
import 'package:plus_one_hour/ui/skin_scope.dart';

import 'support/memory_storage.dart';

void main() {
  test('lo stile predefinito è il notturno', () async {
    final store = SkinStore(MemorySkinStorage());
    await store.load();
    expect(store.skin, ClockSkin.night);
  });

  test('lo stile scelto viene salvato e ricaricato', () async {
    final storage = MemorySkinStorage();
    final store = SkinStore(storage);
    await store.select(ClockSkin.neon);
    expect(storage.saved, ClockSkin.neon);

    final reloaded = SkinStore(storage);
    await reloaded.load();
    expect(reloaded.skin, ClockSkin.neon);
  });

  test('next scorre tutti gli stili e torna al primo', () async {
    final store = SkinStore(MemorySkinStorage());
    final seen = <ClockSkin>[];
    for (var i = 0; i < ClockSkin.values.length; i++) {
      seen.add(store.skin);
      await store.next();
    }
    expect(seen, ClockSkin.values);
    expect(store.skin, ClockSkin.night);
  });

  test('ogni stile ha un\'etichetta in italiano', () {
    expect(ClockSkin.values.map((s) => s.label).toSet().length, ClockSkin.values.length);
  });

  testWidgets('la schermata stili seleziona lo stile toccato', (tester) async {
    final store = SkinStore(MemorySkinStorage());
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => SkinScope(
          skin: store.skin,
          child: MaterialApp(home: SkinsScreen(store: store)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('skin-paper')));
    await tester.pump();
    expect(store.skin, ClockSkin.paper);
  });
}
