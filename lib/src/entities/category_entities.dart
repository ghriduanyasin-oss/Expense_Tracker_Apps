



class CategoryEntities {
  final String categoryId;
  final String name;
  final int icon;
  final int color;

  CategoryEntities ({
   required this.categoryId,
   required this.name,
   required this.icon,
   required this.color,
});

Map<String, Object?> toDocument() {
  return {
    'categoryId': categoryId, 
    'name': name, 
    'icon': icon,
    'color': color
  };
}

static CategoryEntities fromDocument(Map<String, dynamic> doc) {
  return CategoryEntities(
    categoryId: doc['categoryId'], 
    name: doc['name'], 
    icon: doc['icon'], 
    color: doc['color']
    );
}

}