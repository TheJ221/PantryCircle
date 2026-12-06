// THE 8 CATEGORIES ON THE ADD ITEM GRID, IN FIGMA ORDER
// EACH ONE HAS A LABEL AND A PICTURE
enum ItemCategory {
  dairy('Dairy', 'assets/categories/dairy.svg'),
  produce('Fruit & veg', 'assets/categories/produce.svg'),
  meat('Meat & fish', 'assets/categories/meat.svg'),
  grains('Grains', 'assets/categories/grains.svg'),
  cans('Cans & jars', 'assets/categories/cans.svg'),
  drinks('Drinks', 'assets/categories/drinks.svg'),
  snacks('Snacks', 'assets/categories/snacks.svg'),
  other('Other', 'assets/categories/other.svg');

  const ItemCategory(this.label, this.picture);

  final String label;
  final String picture;

  // TURN THE TEXT SAVED IN FIRESTORE ("dairy") BACK INTO A CATEGORY
  static ItemCategory fromName(String name) {
    for (final category in ItemCategory.values) {
      if (category.name == name) {
        return category;
      }
    }
    return ItemCategory.other;
  }
}
