import 'package:material_ui/material_ui.dart';

import '../../dashboard/widgets/glass_card.dart';

/// Rounded search input for filtering products by name or barcode.
class ProductSearchBar extends StatelessWidget {
  const ProductSearchBar({
    super.key,
    required this.onChanged,
    this.controller,
    this.isFilterActive = false,
    this.onFilterTap,
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final bool isFilterActive;
  final VoidCallback? onFilterTap;

  static const Color _accentColor = Color(0xFFC68A48);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      showShadow: false,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: Color(0xFF202B36)),
              decoration: const InputDecoration(
                hintText: 'Search by name or barcode',
                hintStyle: TextStyle(fontSize: 14, color: Color(0xFF8A969E)),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Color(0xFF66737D),
                  size: 20,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            Container(width: 1, height: 22, color: const Color(0xFFDCD6CC)),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onFilterTap,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Icon(
                    isFilterActive
                        ? Icons.filter_alt_rounded
                        : Icons.filter_alt_outlined,
                    color: isFilterActive
                        ? _accentColor
                        : const Color(0xFF66737D),
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
