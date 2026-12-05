import 'package:material_ui/material_ui.dart';

/// Rounded search input for filtering products by name or barcode.
class ProductSearchBar extends StatelessWidget {
  const ProductSearchBar({
    super.key,
    required this.onChanged,
    this.controller,
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFEA),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6E1D9)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF202B36),
        ),
        decoration: const InputDecoration(
          hintText: 'Search by name or barcode',
          hintStyle: TextStyle(
            fontSize: 14,
            color: Color(0xFF8A969E),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Color(0xFF66737D),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      ),
    );
  }
}
