import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/product.dart';

class ProductService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String table = 'products';

  Future<List<Product>> getProducts({String? search}) async {
    final query = _client.from(table).select('*').order('created_at', ascending: false);
    if (search != null && search.trim().isNotEmpty) {
      final data = await _client.from(table).select('*').ilike('title', '%$search%').order('created_at', ascending: false);
      return (data as List).map((e) => Product.fromMap(e as Map<String, dynamic>)).toList();
    }
    final data = await query;
    return (data as List).map((e) => Product.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Product> insertProduct(String title, double price, String imageUrl) async {
    final map = Product(
      id: '',
      title: title,
      price: price,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    ).toInsertMap();
    final res = await _client.from(table).insert(map).select().single();
    return Product.fromMap(res as Map<String, dynamic>);
  }

  Future<Product> updateProduct(String id, String title, double price, String imageUrl) async {
    final res = await _client.from(table).update({
      'title': title,
      'price': price,
      'image_url': imageUrl,
    }).eq('id', id).select().single();
    return Product.fromMap(res as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String id) async {
    await _client.from(table).delete().eq('id', id);
  }

  Future<String> uploadImage(XFile file) async {
    final String filename = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    final String path = 'uploads/$filename';
    final bytes = await file.readAsBytes();
    await _client.storage.from(SupabaseConfig.bucket).uploadBinary(path, bytes);
    final String publicUrl = _client.storage.from(SupabaseConfig.bucket).getPublicUrl(path);
    return publicUrl;
  }
}
