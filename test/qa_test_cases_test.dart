import 'dart:async';

// 1 - USE THE FAKE CLOCK ALREADY INCLUDED WITH FLUTTER TEST.
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_circle/controllers/item_form_controller.dart';
import 'package:pantry_circle/controllers/kitchen_controller.dart';
import 'package:pantry_circle/controllers/session_controller.dart';
import 'package:pantry_circle/controllers/shopping_controller.dart';
import 'package:pantry_circle/models/app_user.dart';
import 'package:pantry_circle/models/category.dart';
import 'package:pantry_circle/models/household.dart';
import 'package:pantry_circle/models/member.dart';
import 'package:pantry_circle/models/pantry_database.dart';
import 'package:pantry_circle/models/pantry_item.dart';
import 'package:pantry_circle/models/storage_place.dart';
import 'package:pantry_circle/views/use_soon/use_soon_screen.dart';

class _Session extends Fake implements SessionController {
  _Session(String uid) : user = AppUser(uid: uid, name: uid, email: '');

  @override
  final AppUser user;

  @override
  final household = const Household(
    id: 'home',
    name: 'Home',
    inviteCode: 'ABC123',
    createdBy: 'a',
    memberIds: ['a', 'b'],
  );

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

// THE TWO PHONES LISTEN TO THE SAME IN-MEMORY CLOUD.
class _Cloud extends Fake implements PantryDatabase {
  final updates = StreamController<ItemsUpdate>.broadcast(sync: true);
  final _documents = <String, Map<String, dynamic>>{};
  int _nextId = 0;
  int saveCalls = 0;
  bool offline = false;

  void sync() {
    updates.add(
      ItemsUpdate(
        items: [
          for (final entry in _documents.entries)
            PantryItem.fromMap(entry.key, entry.value),
        ],
        waitingToSync: offline,
        fromPhoneOnly: offline,
      ),
    );
  }

  @override
  Stream<ItemsUpdate> watchItems(String householdId) => updates.stream;

  @override
  Future<List<Member>> loadMembers(String householdId) async => const [
    Member(uid: 'a', name: 'A', color: 'mint'),
    Member(uid: 'b', name: 'B', color: 'peach'),
  ];

  @override
  Future<void> addItem(String householdId, PantryItem item) async {
    final id = 'item-${++_nextId}';
    _documents[id] = item.toMap();
    sync();
  }

  @override
  Future<void> saveItem(
    String householdId,
    PantryItem item, {
    PantryItem? beforeSharingEdit,
  }) async {
    saveCalls++;
    _documents[item.id]!.addAll(
      item.toUpdateMap(beforeSharingEdit: beforeSharingEdit),
    );
    sync();
  }

  @override
  Future<void> deleteItem(String householdId, String itemId) async {
    _documents.remove(itemId);
    sync();
  }

  @override
  Future<void> restoreItem(String householdId, PantryItem item) async {
    _documents[item.id] = item.toMap();
    sync();
  }
}

class _Phones {
  _Phones() {
    a = KitchenController(cloud, sessionA);
    b = KitchenController(cloud, sessionB);
    form = ItemFormController(cloud, sessionA, a);
    cloud.sync();
  }

  final cloud = _Cloud();
  final sessionA = _Session('a');
  final sessionB = _Session('b');
  late final KitchenController a;
  late final KitchenController b;
  late final ItemFormController form;

  void add(
    String name, {
    required int quantity,
    required ItemCategory category,
    StoragePlace storage = StoragePlace.fridge,
    int restockAt = 0,
    DateTime? expiryDate,
  }) {
    form.startAdding();
    form.nameChanged(name);
    form.categoryChanged(category);
    form.storageChanged(storage);
    form.quantityChanged('$quantity');
    form.restockAtChanged('$restockAt');
    form.expiryChanged(expiryDate);
    expect(form.save(), name);
  }

  Future<void> dispose() async {
    form.dispose();
    b.dispose();
    a.dispose();
    await cloud.updates.close();
  }
}

void _expectOnlyItem(KitchenController kitchen, String name, int quantity) {
  expect(kitchen.items, hasLength(1));
  expect(kitchen.items.single.name, name);
  expect(kitchen.items.single.quantity, quantity);
}

void main() {
  group('TC-01 Join a household and sync both ways', () {
    test('both phones receive changes without duplicate items', () async {
      final phones = _Phones();
      addTearDown(phones.dispose);
      await Future<void>.value();

      // 1 - JOINING WITH THE INVITE CODE NEEDS GOOGLE SIGN-IN AND A REAL
      // SERVER, SO BOTH PHONES START IN THE SAME HOUSEHOLD.
      expect(phones.sessionA.household?.id, phones.sessionB.household?.id);
      expect(phones.a.items, isEmpty);
      expect(phones.b.items, isEmpty);

      // 2 - PHONE A ADDS MILK AND PHONE B RECEIVES ONE COPY.
      phones.add('Milk', quantity: 3, category: ItemCategory.dairy);
      _expectOnlyItem(phones.a, 'Milk', 3);
      _expectOnlyItem(phones.b, 'Milk', 3);
      expect(phones.a.items.single.id, phones.b.items.single.id);

      // 3 - PHONE B CHANGES THE COUNT AND PHONE A RECEIVES THE UPDATE.
      phones.b.changeQuantity(phones.b.items.single, 2);
      _expectOnlyItem(phones.a, 'Milk', 2);
      _expectOnlyItem(phones.b, 'Milk', 2);
      expect(phones.a.items.single.id, phones.b.items.single.id);
    });
  });

  group('TC-02 Find what to eat first', () {
    testWidgets('use soon lists the earliest expiry first', (tester) async {
      final phones = _Phones();
      addTearDown(phones.dispose);
      await tester.binding.setSurfaceSize(const Size(360, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // 1 - ADD THREE FOODS WITH DIFFERENT EXPIRY DATES.
      phones.add(
        'Rice',
        quantity: 1,
        category: ItemCategory.grains,
        expiryDate: today.add(const Duration(days: 30)),
      );
      phones.add(
        'Yogurt',
        quantity: 1,
        category: ItemCategory.dairy,
        expiryDate: today.add(const Duration(days: 1)),
      );
      phones.add(
        'Spinach',
        quantity: 1,
        category: ItemCategory.produce,
        expiryDate: today,
      );

      // 2 - CHECK THE CONTROLLER ORDER AND LEAVE RICE OUT.
      for (final kitchen in [phones.a, phones.b]) {
        expect(kitchen.items, hasLength(3));
        expect(kitchen.useSoonItems.map((item) => item.name), [
          'Spinach',
          'Yogurt',
        ]);
      }

      // 3 - CHECK THE SAME ORDER ON THE ACTUAL USE SOON SCREEN.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UseSoonScreen(kitchen: phones.a, onEditItem: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final spinach = find.text('Spinach');
      final yogurt = find.text('Yogurt');
      expect(spinach, findsOneWidget);
      expect(yogurt, findsOneWidget);
      expect(find.text('Rice'), findsNothing);
      expect(tester.getTopLeft(spinach).dy, lessThan(tester.getTopLeft(yogurt).dy));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('TC-03 Move used-up food to Shopping and restock it', () {
    test('both shopping lists follow the kitchen quantity', () async {
      final phones = _Phones();
      final shoppingA = ShoppingController(phones.a);
      final shoppingB = ShoppingController(phones.b);
      addTearDown(() async {
        shoppingB.dispose();
        shoppingA.dispose();
        await phones.dispose();
      });
      await Future<void>.value();

      // 1 - ADD ONE JUICE ABOVE ITS RESTOCK ALERT AND MARK IT OPENED.
      phones.add('Juice', quantity: 1, category: ItemCategory.drinks);
      expect(shoppingA.toBuy, isEmpty);
      expect(shoppingB.toBuy, isEmpty);
      phones.a.toggleOpened(phones.a.items.single);
      expect(phones.a.items.single.opened, isTrue);
      expect(phones.b.items.single.opened, isTrue);

      // 2 - USE UP THE JUICE ON PHONE A AND CHECK BOTH SHOPPING LISTS.
      expect(phones.a.changeQuantity(phones.a.items.single, 0), isTrue);
      for (final shopping in [shoppingA, shoppingB]) {
        expect(shopping.toBuy, hasLength(1));
        expect(shopping.toBuy.single.name, 'Juice');
        expect(shopping.toBuy.single.quantity, 0);
      }
      final juice = shoppingA.toBuy.single;
      expect(juice.opened, isTrue);
      final quantity = juice.restockAt + 3;

      // 3 - RESTOCK AND CHECK BOTH PHONES FOR THE NEW UNOPENED STOCK.
      shoppingA.restock(juice, quantity, null);
      expect(shoppingA.toBuy, isEmpty);
      expect(shoppingB.toBuy, isEmpty);
      for (final kitchen in [phones.a, phones.b]) {
        _expectOnlyItem(kitchen, 'Juice', quantity);
        expect(kitchen.items.single.id, juice.id);
        expect(kitchen.items.single.opened, isFalse);
      }
    });
  });

  group('TC-04 Keep an offline quantity change', () {
    test('the controller keeps the change and reconnects without resaving', () {
      fakeAsync((clock) {
        final phones = _Phones();
        try {
          clock.flushMicrotasks();

          // 1 - START WITH THREE BEANS ON BOTH PHONES.
          phones.add('Beans', quantity: 3, category: ItemCategory.cans);
          _expectOnlyItem(phones.a, 'Beans', 3);
          _expectOnlyItem(phones.b, 'Beans', 3);
          expect(phones.cloud.saveCalls, 0);

          // 2 - GO OFFLINE AND CHANGE THE COUNT ON PHONE A.
          phones.cloud.offline = true;
          phones.a.changeQuantity(phones.a.items.single, 2);
          _expectOnlyItem(phones.a, 'Beans', 2);
          expect(phones.a.waitingToSync, isTrue);
          expect(phones.a.isOffline, isFalse);
          clock.elapse(const Duration(seconds: 2));
          expect(phones.a.isOffline, isFalse);
          clock.elapse(const Duration(seconds: 1));
          expect(phones.a.isOffline, isTrue);

          // 3 - GO BACK ONLINE AND CHECK BOTH PHONES AND THE WRITE COUNT.
          phones.cloud.offline = false;
          phones.cloud.sync();
          clock.flushMicrotasks();
          _expectOnlyItem(phones.a, 'Beans', 2);
          _expectOnlyItem(phones.b, 'Beans', 2);
          expect(phones.a.isOffline, isFalse);
          expect(phones.b.isOffline, isFalse);
          expect(phones.a.waitingToSync, isFalse);
          expect(phones.cloud.saveCalls, 1);

          // 4 - REAL OFFLINE SAVING COMES FROM FIRESTORE ON THE DEVICE.
          // THIS CHECKS OUR CONTROLLERS; THE DEMO VIDEO SHOWS THE REAL THING.
        } finally {
          unawaited(phones.dispose());
          clock.flushMicrotasks();
        }
      });
    });
  });

  group('TC-05 Undo an accidental removal', () {
    test('undo restores the original item on both phones', () async {
      final phones = _Phones();
      addTearDown(phones.dispose);
      await Future<void>.value();
      final now = DateTime.now();
      final expiry = DateTime(now.year, now.month, now.day).add(
        const Duration(days: 5),
      );

      // 1 - ADD TWO APPLES IN THE FRIDGE WITH AN EXPIRY DATE.
      phones.add(
        'Apples',
        quantity: 2,
        category: ItemCategory.produce,
        storage: StoragePlace.fridge,
        expiryDate: expiry,
      );
      final apples = phones.a.items.single;
      _expectOnlyItem(phones.b, 'Apples', 2);

      // 2 - REMOVE THE APPLES AND CHECK THAT BOTH KITCHENS ARE EMPTY.
      phones.a.remove(apples);
      expect(phones.a.items, isEmpty);
      expect(phones.b.items, isEmpty);

      // 3 - UNDO THE REMOVAL AND CHECK THE ORIGINAL ID AND ITEM DETAILS.
      phones.a.undoRemove(apples);
      for (final kitchen in [phones.a, phones.b]) {
        _expectOnlyItem(kitchen, 'Apples', 2);
        final restored = kitchen.items.single;
        expect(restored.id, apples.id);
        expect(restored.storage, StoragePlace.fridge);
        expect(restored.expiryDate, expiry);
      }
    });
  });
}

