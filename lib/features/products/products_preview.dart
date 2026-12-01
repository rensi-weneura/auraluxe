import 'package:material_ui/material_ui.dart';

import 'products_screen.dart';

void main() {
  runApp(const ProductsPreviewApp());
}

/// Standalone preview app for [ProductsScreen].
class ProductsPreviewApp extends StatelessWidget {
  const ProductsPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products Preview',
      theme: ThemeData.light(),
      home: const ProductsScreen(),
    );
  }
}
