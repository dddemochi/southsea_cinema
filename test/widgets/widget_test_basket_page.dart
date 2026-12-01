import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinemadatabase.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/cart_repository.dart';
import 'package:southsea_cinema/repositories/southseacinema_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database testDatabase;

  setUp(() async {
    sqfliteFfiInit();
    testDatabase = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(testDatabase);
    CartRepository.instance.clear();
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets('deleting the middle film leaves the first and last films', (
    WidgetTester tester,
  ) async {
    final List<Movie> movies =
        await SouthseaCinemaRepository().loadMoviesFromAsset();
    final Movie firstFilm = movies.singleWhere(
      (Movie movie) => movie.name == 'Spirited Away',
    );
    final Movie middleFilm = movies.singleWhere(
      (Movie movie) => movie.name == 'Kaleidoscope (Hyaku iro Megane)',
    );
    final Movie lastFilm = movies.singleWhere(
      (Movie movie) => movie.name == 'Sakuran',
    );

    CartRepository.instance
      ..addItem(CartItem(movie: firstFilm))
      ..addItem(CartItem(movie: middleFilm))
      ..addItem(CartItem(movie: lastFilm));

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.pumpAndSettle();

    final Finder middleFilmDeleteButton = find.byKey(
      ValueKey<String>('delete-${middleFilm.id}-1'),
    );
    expect(middleFilmDeleteButton, findsOneWidget);

    await tester.ensureVisible(middleFilmDeleteButton);
    await tester.tap(middleFilmDeleteButton);
    await tester.pumpAndSettle();

    expect(find.text('1 x ${firstFilm.name}'), findsOneWidget);
    expect(find.text('1 x ${middleFilm.name}'), findsNothing);
    expect(find.text('1 x ${lastFilm.name}'), findsOneWidget);
    expect(
      CartRepository.instance
          .getItems()
          .map((CartItem item) => item.movie.name),
      <String>[firstFilm.name, lastFilm.name],
    );
  });
}
