import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/menu_item.dart';

class SupabaseMenuService {
  late SupabaseClient _supabaseClient;

  SupabaseMenuService() {
    _supabaseClient = Supabase.instance.client;
  }

  // Get all menu items for a user
  Future<List<MenuItem>> getAllMenuItems({String? userId}) async {
    try {
      List<dynamic> response;

      if (userId != null && userId.isNotEmpty) {
        response = await _supabaseClient
            .from('menu_items')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
      } else {
        response = await _supabaseClient
            .from('menu_items')
            .select()
            .isFilter('user_id', null)
            .order('created_at', ascending: false);
      }

      return response
          .map((item) => MenuItem.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting menu items for userId=$userId: $e');
      return [];
    }
  }

  // Get menu item by ID
  Future<MenuItem?> getMenuItemById(String id) async {
    try {
      final response = await _supabaseClient
          .from('menu_items')
          .select()
          .eq('id', id)
          .single();

      return MenuItem.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  // Insert menu item
  Future<bool> insertMenu(MenuItem item) async {
    try {
      print('Inserting menu item: ${item.id}, userId: ${item.userId}');
      await _supabaseClient.from('menu_items').insert({
        'id': item.id,
        'user_id': item.userId,
        'name': item.name,
        'price': item.price,
        'category': item.category,
        'image_path': item.imagePath,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      print('Menu item inserted successfully: ${item.id}');
      return true;
    } catch (e) {
      print('Error inserting menu item ${item.id}: $e');
      return false;
    }
  }

  // Update menu item
  Future<bool> updateMenu(MenuItem item) async {
    try {
      await _supabaseClient
          .from('menu_items')
          .update({
            'name': item.name,
            'price': item.price,
            'category': item.category,
            'image_path': item.imagePath,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', item.id);
      return true;
    } catch (e) {
      print('Error updating menu item: $e');
      return false;
    }
  }

  // Delete menu item
  Future<bool> deleteMenu(String id) async {
    try {
      await _supabaseClient.from('menu_items').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error deleting menu item: $e');
      return false;
    }
  }

  // Get menu count for user
  Future<int> getMenuCount({String? userId}) async {
    try {
      late List<dynamic> response;

      if (userId != null) {
        response = await _supabaseClient
            .from('menu_items')
            .select('id')
            .eq('user_id', userId);
      } else {
        response = await _supabaseClient
            .from('menu_items')
            .select('id')
            .isFilter('user_id', null);
      }

      return response.length;
    } catch (e) {
      return 0;
    }
  }

  // Get categories for a user
  Future<List<String>> getAllCategories({String? userId}) async {
    if (userId == null || userId.isEmpty) {
      return [];
    }
    try {
      final response = await _supabaseClient
          .from('categories')
          .select()
          .eq('user_id', userId)
          .order('name', ascending: true);

      return (response as List<dynamic>)
          .map((item) => item['name'] as String)
          .toList();
    } catch (e) {
      print('Error getting categories for userId=$userId: $e');
      return [];
    }
  }

  // Insert category for a user
  Future<bool> insertCategory(String name, {String? userId}) async {
    if (userId == null || userId.isEmpty) {
      return false;
    }
    try {
      await _supabaseClient.from('categories').insert({
        'user_id': userId,
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error inserting category for userId=$userId: $e');
      return false;
    }
  }

  // Update category and rename matching menu items
  Future<bool> updateCategory(
    String oldName,
    String newName, {
    String? userId,
  }) async {
    if (userId == null || userId.isEmpty) {
      return false;
    }
    try {
      await _supabaseClient
          .from('categories')
          .update({
            'name': newName,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('name', oldName);

      await _supabaseClient
          .from('menu_items')
          .update({
            'category': newName,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('category', oldName);

      return true;
    } catch (e) {
      print(
        'Error updating category from "$oldName" to "$newName" for userId=$userId: $e',
      );
      return false;
    }
  }

  // Delete category and reassign related menu items to a fallback category
  Future<bool> deleteCategory(String name, {String? userId}) async {
    if (userId == null || userId.isEmpty) {
      return false;
    }
    try {
      await _supabaseClient
          .from('menu_items')
          .update({
            'category': 'Lainnya',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('category', name);

      await _supabaseClient
          .from('categories')
          .delete()
          .eq('user_id', userId)
          .eq('name', name);

      return true;
    } catch (e) {
      print('Error deleting category "$name" for userId=$userId: $e');
      return false;
    }
  }
}
