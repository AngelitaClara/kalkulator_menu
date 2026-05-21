import 'package:flutter/material.dart';

import '../models/menu_item.dart';

const List<MenuItem> cafeMenuItems = [
  MenuItem(id: 'espresso', name: 'Espresso', price: 18000, category: MenuCategory.kopi, iconData: Icons.coffee, imagePath: 'assets/images/menu/espresso.png'),
  MenuItem(id: 'latte', name: 'Cafe Latte', price: 25000, category: MenuCategory.kopi, iconData: Icons.local_cafe, imagePath: 'assets/images/menu/latte.png'),
  MenuItem(id: 'cappuccino', name: 'Cappuccino', price: 25000, category: MenuCategory.kopi, iconData: Icons.coffee_maker, imagePath: 'assets/images/menu/cappuccino.png'),
  MenuItem(id: 'americano', name: 'Americano', price: 20000, category: MenuCategory.kopi, iconData: Icons.coffee, imagePath: 'assets/images/menu/americano.png'),
  MenuItem(id: 'mocha', name: 'Mocha', price: 28000, category: MenuCategory.kopi, iconData: Icons.emoji_food_beverage, imagePath: 'assets/images/menu/mocha.png'),
  MenuItem(id: 'affogato', name: 'Affogato', price: 30000, category: MenuCategory.kopi, iconData: Icons.icecream, imagePath: 'assets/images/menu/Kopi/affogato.png'),
  MenuItem(id: 'matcha', name: 'Matcha Latte', price: 27000, category: MenuCategory.nonKopi, iconData: Icons.eco, imagePath: 'assets/images/menu/matcha.png'),
  MenuItem(id: 'hot-choco', name: 'Hot Chocolate', price: 25000, category: MenuCategory.nonKopi, iconData: Icons.coffee, imagePath: 'assets/images/menu/hot_chocolate.png'),
  MenuItem(id: 'thai-tea', name: 'Thai Tea', price: 22000, category: MenuCategory.nonKopi, iconData: Icons.local_drink, imagePath: 'assets/images/menu/thai_tea.png'),
  MenuItem(id: 'oreo-shake', name: 'Oreo Shake', price: 28000, category: MenuCategory.nonKopi, iconData: Icons.local_bar, imagePath: 'assets/images/menu/oreo_shake.png'),
  MenuItem(id: 'croissant', name: 'Croissant', price: 22000, category: MenuCategory.makanan, iconData: Icons.bakery_dining, imagePath: 'assets/images/menu/croissant.png'),
  MenuItem(id: 'pancake', name: 'Pancake', price: 28000, category: MenuCategory.makanan, iconData: Icons.breakfast_dining, imagePath: 'assets/images/menu/pancake.png'),
  MenuItem(id: 'sandwich', name: 'Sandwich', price: 30000, category: MenuCategory.makanan, iconData: Icons.lunch_dining, imagePath: 'assets/images/menu/sandwich.png'),
  MenuItem(id: 'waffle', name: 'Waffle', price: 26000, category: MenuCategory.makanan, iconData: Icons.bakery_dining, imagePath: 'assets/images/menu/waffle.png'),
  MenuItem(id: 'fries', name: 'French Fries', price: 20000, category: MenuCategory.snack, iconData: Icons.fastfood, imagePath: 'assets/images/menu/fries.png'),
  MenuItem(id: 'nuggets', name: 'Nuggets', price: 22000, category: MenuCategory.snack, iconData: Icons.restaurant, imagePath: 'assets/images/menu/nuggets.png'),
  MenuItem(id: 'brownies', name: 'Brownies', price: 18000, category: MenuCategory.snack, iconData: Icons.cake, imagePath: 'assets/images/menu/brownies.png'),
  MenuItem(id: 'cheesecake', name: 'Cheesecake', price: 32000, category: MenuCategory.snack, iconData: Icons.cake_outlined, imagePath: 'assets/images/menu/cheesecake.png'),
];

String categoryLabel(MenuCategory category) {
  switch (category) {
    case MenuCategory.semua:
      return 'Semua';
    case MenuCategory.kopi:
      return 'Kopi';
    case MenuCategory.nonKopi:
      return 'Non-Kopi';
    case MenuCategory.makanan:
      return 'Makanan';
    case MenuCategory.snack:
      return 'Snack';
  }
}
