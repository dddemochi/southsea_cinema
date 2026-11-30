import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinemadatabase.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
    setUp(() async {
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

    Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }
    test('insertOrder stores an order and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertOrder(
      buildBooking(1001, '2 x Sakuran', 13.00),
    );
    expect(id, greaterThan(0));

    final List<Booking> orders =
        await CinemaDatabase.instance.getAllOrders();
    expect(orders.length, 1);
    expect(orders[0].id, id);
    expect(orders[0].summary, '2 x Sakuran');
    expect(orders[0].total, 13.00);
  });
    test('getNextOrderNumber increments the current maximum', () async {
    expect(await CinemaDatabase.instance.getNextOrderNumber(), 1001);

    await CinemaDatabase.instance.insertOrder(
      buildBooking(1005, '1 x Spirited Away', 5.00),
    );
    expect(await CinemaDatabase.instance.getNextOrderNumber(), 1006);
  });
    test('getAllOrders returns newest order number first', () async {
    await CinemaDatabase.instance.insertOrder(
      buildBooking(1001, '1 x Spirited Away', 5.00),
    );
    await CinemaDatabase.instance.insertOrder(
      buildBooking(1003, '2 x Sakuran', 13.00),
    );
    await CinemaDatabase.instance.insertOrder(
      buildBooking(1002, '1 x Princess mononoke', 6.50),
    );

    final List<Booking> orders =
        await CinemaDatabase.instance.getAllOrders();
    expect(orders[0].bookingNumber, 1003);
    expect(orders[1].bookingNumber, 1002);
    expect(orders[2].bookingNumber, 1001);
  });


}