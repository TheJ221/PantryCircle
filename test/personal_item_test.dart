import 'dart:async';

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
import 'package:pantry_circle/views/add_item/item_form_screen.dart';
import 'package:pantry_circle/views/kitchen/item_sheet.dart';
import 'package:pantry_circle/views/kitchen/kitchen_screen.dart';
import 'package:pantry_circle/views/shopping/shopping_screen.dart';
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
    createdBy: 'carlo',
    memberIds: ['bea', 'carlo'],
  );

  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

// Deliver snapshots separately from writes so one member can edit stale data.
class _Database extends Fake implements PantryDatabase {
  final updates = StreamController<ItemsUpdate>.broadcast(sync: true);
  final document = <String, dynamic>{
    'name': 'Yogurt',
    'category': 'dairy',
    'quantity': 2,
    'restockAt': 1,
    'addedBy': 'carlo',
  };
  PantryItem get item => PantryItem.fromMap('yogurt', document);

  void sync() => updates.add(
    ItemsUpdate(items: [item], waitingToSync: false, fromPhoneOnly: false),
  );

  @override
  Stream<ItemsUpdate> watchItems(String householdId) => updates.stream;

  @override
  Future<List<Member>> loadMembers(String householdId) async => const [
    Member(uid: 'bea', name: 'Bea', color: 'mint'),
    Member(uid: 'carlo', name: 'Carlo', color: 'peach'),
  ];

  @override
  Future<void> addItem(String householdId, PantryItem item) async {
    document
      ..clear()
      ..addAll(item.toMap());
  }

  @override
  Future<void> saveItem(
    String householdId,
    PantryItem item, {
    PantryItem? beforeSharingEdit,
  }) async {
    document.addAll(item.toUpdateMap(beforeSharingEdit: beforeSharingEdit));
  }

  @override
  Future<void> deleteItem(String householdId, String itemId) async {
    document.clear();
  }

  @override
  Future<void> restoreItem(String householdId, PantryItem item) =>
      addItem(householdId, item);
}

void main() {
  test(
    'an older edit, restock and Undo preserve another member’s tag',
    () async {
      final database = _Database();
      final bea = _Session('bea');
      final carlo = _Session('carlo');
      final beaKitchen = KitchenController(database, bea);
      final carloKitchen = KitchenController(database, carlo);
      final beaForm = ItemFormController(database, bea, beaKitchen);
      final carloForm = ItemFormController(database, carlo, carloKitchen);
      final shopping = ShoppingController(carloKitchen);
      addTearDown(() async {
        shopping.dispose();
        carloForm.dispose();
        beaForm.dispose();
        carloKitchen.dispose();
        beaKitchen.dispose();
        await database.updates.close();
      });
      await Future<void>.value(); // Allow both kitchens to load member names.
      database.sync();

      final shared = database.item;
      expect(shared.personalOwnerUid, isNull); // A pre-existing document.
      carloForm.startEditing(shared);
      carloForm.quantityChanged('1');
      beaForm.startEditing(shared);
      carloKitchen.changeQuantity(shared, 4);
      beaForm.justMineChanged(true);
      expect(beaForm.save(), 'Yogurt');
      expect(database.item.personalOwnerUid, 'bea');
      expect(database.item.addedBy, 'carlo');
      expect(database.item.quantity, 4);
      expect(database.item.updatedBy, 'carlo');

      // Carlo saves before his copy has received Bea's tag.
      expect(carloForm.save(), 'Yogurt');
      expect(database.item.personalOwnerUid, 'bea');
      database.sync();
      expect(beaForm.sharingLabel, 'Just mine');
      expect(carloForm.sharingLabel, 'For Bea only');
      expect(carloForm.canChangeSharing, isFalse);
      carloForm.justMineChanged(false);
      expect(carloForm.isPersonal, isTrue);
      expect(shopping.toBuy.single.personalOwnerUid, 'bea');

      final beforeRestock = shopping.restock(shared, 5, null);
      expect(database.item.personalOwnerUid, 'bea');
      shopping.undoRestock(beforeRestock);
      expect(database.item.personalOwnerUid, 'bea');
      carloKitchen.changeQuantity(shared, 0);
      expect(database.item.personalOwnerUid, 'bea');
      final beforeRemoval = database.item;
      carloKitchen.remove(beforeRemoval);
      carloKitchen.undoRemove(beforeRemoval);
      expect(database.item.personalOwnerUid, 'bea');

      beaForm.startEditing(database.item);
      beaForm.justMineChanged(false);
      beaForm.nameChanged('Greek yogurt');
      carloKitchen.changeQuantity(database.item, 3);
      beaForm.save();
      database.sync();
      expect(database.item.personalOwnerUid, isNull);
      expect(database.item.name, 'Greek yogurt');
      expect(database.item.quantity, 3);
      expect(database.item.updatedBy, 'bea');
      expect(carloForm.canChangeSharing, isTrue);
      expect(carloForm.isPersonal, isFalse);

      beaForm.startAdding();
      beaForm.nameChanged('Milk');
      beaForm.categoryChanged(ItemCategory.dairy);
      beaForm.justMineChanged(true);
      expect(beaForm.save(), 'Milk');
      expect(database.item.personalOwnerUid, 'bea');
      beaForm.startAdding();
      expect(beaForm.isPersonal, isFalse);
    },
  );

  testWidgets('the sharing switch follows the live owner in an open form', (
    tester,
  ) async {
    final database = _Database();
    final carlo = _Session('carlo');
    final kitchen = KitchenController(database, carlo);
    final form = ItemFormController(database, carlo, kitchen);
    addTearDown(() async {
      form.dispose();
      kitchen.dispose();
      await database.updates.close();
    });
    form.startEditing(database.item);
    await tester.pumpWidget(MaterialApp(home: ItemFormScreen(form: form)));
    final toggle = find.byType(SwitchListTile);
    await tester.scrollUntilVisible(
      toggle,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pump();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    database.document['personalOwnerUid'] = 'bea';
    database.sync();
    await tester.pump();
    expect(find.text('For Bea only'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNull);

    database.document['personalOwnerUid'] = null;
    database.sync();
    await tester.pump();
    expect(find.text('Just mine'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNotNull);
  });

  testWidgets('a low personal item is labelled across the shared kitchen', (
    tester,
  ) async {
    final database = _Database();
    final carlo = _Session('carlo');
    final kitchen = KitchenController(database, carlo);
    final shopping = ShoppingController(kitchen);
    addTearDown(() async {
      shopping.dispose();
      kitchen.dispose();
      await database.updates.close();
    });
    final low = database.item.copyWith(quantity: 1, expiryDate: DateTime.now());
    database.document.addAll({...low.toMap(), 'personalOwnerUid': 'bea'});
    database.sync();
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final screens = [
      KitchenScreen(
        session: carlo,
        kitchen: kitchen,
        onAddItem: () {},
        onEditItem: (_) {},
        onOpenUseSoon: () {},
        onOpenShopping: () {},
        onOpenHousehold: () {},
        header: const SizedBox.shrink(),
      ),
      UseSoonScreen(kitchen: kitchen, onEditItem: (_) {}),
      ShoppingScreen(
        shopping: shopping,
        onBackToKitchen: () {},
        header: const SizedBox.shrink(),
      ),
      ItemSheet(kitchen: kitchen, itemId: low.id, onEdit: (_) {}),
    ];
    for (final screen in screens) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
      await tester.pumpAndSettle();
      expect(
        find.text('For Bea only'),
        findsOneWidget,
        reason: '${screen.runtimeType}',
      );
      if (screen is! ItemSheet) {
        expect(find.text('LOW'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
