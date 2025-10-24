




import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Category {
  final String categoryId;
  final String name;
  final int icon;
  final int color;

   Category ({
   required this.categoryId,
   required this.name,
   required this.icon,
   required this.color,
});

factory Category.fromMap(Map<String, dynamic> map) {
  return Category(
    categoryId: map['categoryId'], 
    name: map['name'], 
    icon: map['icon'], 
    color: map['color']
    );
}

Map<String, dynamic> toMap() {
  return {
    'categoryId' : categoryId,
    'name': name,
    'icon': icon,
    'color': color,
  };
}

static final empty = Category(
  categoryId: '', 
  name: '', 
  icon: Icons.category.codePoint, 
  color: 0
  );

// 1.  constant map: codePoint → material icon
static const _materialIconMap = <int, IconData>{
  0xe06c: Icons.category,          // default icon
  0xe0d0: Icons.shopping_cart,     // example: shopping
  0xe56c: Icons.fastfood,          // example: food
  0xe531: Icons.directions_car,    // example: transport
  // add any other codePoints you store in Firestore
};

// 2.  safe getter
IconData getIconData() {
  return _materialIconMap[icon] ?? Icons.category;   // always constant
}
// CategoryEntities toEntiti() {
//   return CategoryEntities(
//     categoryId: categoryId, 
//     name: name, 
//     icon: icon, 
//     color: color
//     );
// }

// static Category fromEntity(CategoryEntities entity) {
//   return Category(
//     categoryId: entity.categoryId, 
//     name: entity.name, 
//     icon: entity.icon, 
//     color: entity.color
//   );
// }
}