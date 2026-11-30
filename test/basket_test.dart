import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinemadatabase.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/cart_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final Movie testMovie = Movie(
  name: 'Test Movie',
  imagepath: 'assets/images/test.jpg',
  description: 'A film used in tests.',
  location: 'Screen 1',
  time: '7:30pm',
  price: 10.0,
  id: 'test-movie',
  quantity: '0',
  capacity: 100,
  agerating: 'PG',
);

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

  testWidgets('BasketScreen shows the empty message when there are no items', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('No bookings yet'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('BasketScreen displays a saved booking', (
    WidgetTester tester,
  ) async {
    const Booking booking = Booking(
      bookingNumber: 1042,
      summary: '2 x Spirited Away',
      total: 15.0,
      date: '30/11/2026 19:00',
    );
    await CinemaDatabase.instance.insertOrder(booking);

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Booking #1042'), findsOneWidget);
    expect(find.text('2 x Spirited Away'), findsOneWidget);
    expect(find.text('£15.00'), findsOneWidget);
  });

  testWidgets('BasketScreen shows the items, totals and checkout button', (
    WidgetTester tester,
  ) async {
    CartRepository.instance.addItem(CartItem(movie: testMovie, quantity: 2));

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

    expect(find.text('Your basket'), findsOneWidget);
    expect(find.text('2 x Test Movie'), findsOneWidget);
    expect(find.text('£20.00'), findsWidgets);
    expect(find.text('Items subtotal'), findsOneWidget);
    expect(find.text('Total to pay'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('Tapping the delete icon removes the item', (
    WidgetTester tester,
  ) async {
    CartRepository.instance.addItem(CartItem(movie: testMovie, quantity: 2));

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(CartRepository.instance.getItems(), isEmpty);
  });

  testWidgets('Checkout saves a booking before clearing the basket', (
    WidgetTester tester,
  ) async {
    CartRepository.instance.addItem(CartItem(movie: testMovie, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Booking #1001 confirmed'), findsOneWidget);
    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(CartRepository.instance.getItems(), isEmpty);
    final List<Booking> bookings = await CinemaDatabase.instance.getAllOrders();
    expect(bookings, hasLength(1));
    expect(bookings.single.bookingNumber, 1001);
    expect(bookings.single.summary, '1 x Test Movie');
    expect(bookings.single.total, 10.0);
  });

  testWidgets('Failed checkout keeps the basket items', (
    WidgetTester tester,
  ) async {
    await testDatabase.execute(
      "CREATE TRIGGER reject_booking BEFORE INSERT ON orders "
      "BEGIN SELECT RAISE(ABORT, 'simulated insert failure'); END",
    );
    CartRepository.instance.addItem(CartItem(movie: testMovie, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not save booking:'), findsOneWidget);
    expect(find.text('1 x Test Movie'), findsOneWidget);
    expect(CartRepository.instance.getItems(), hasLength(1));
    expect(await CinemaDatabase.instance.getAllOrders(), isEmpty);
  });

  testWidgets('Mobile Add to order adds tickets to the basket', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: MovieListing(cinema: testMovie)));

    final Finder addButton = find.widgetWithText(
      ElevatedButton,
      'Add to order',
    );
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pump();

    expect(CartRepository.instance.getItems(), hasLength(1));
    expect(CartRepository.instance.getItems().single.quantity, 1);
    expect(find.text('1 tickets were added to order'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
    expect(find.text('1 x Test Movie'), findsOneWidget);
  });
}
