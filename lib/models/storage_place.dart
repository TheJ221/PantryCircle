// WHERE AN ITEM IS KEPT
// EACH PLACE HAS A LABEL, A BIG PICTURE (PICKER) AND A SMALL ONE (ITEM ROWS)
enum StoragePlace {
  fridge(
    'Fridge',
    'assets/storage/fridge.svg',
    'assets/storage/fridge_small.svg',
  ),
  pantry(
    'Pantry',
    'assets/storage/pantry.svg',
    'assets/storage/pantry_small.svg',
  );

  const StoragePlace(this.label, this.picture, this.smallPicture);

  final String label;
  final String picture;
  final String smallPicture;

  // TURN THE TEXT SAVED IN FIRESTORE ("fridge") BACK INTO A PLACE
  static StoragePlace fromName(String name) {
    for (final place in StoragePlace.values) {
      if (place.name == name) {
        return place;
      }
    }
    return StoragePlace.fridge;
  }
}
