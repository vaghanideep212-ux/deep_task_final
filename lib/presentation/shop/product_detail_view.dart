import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../model/product_model.dart';
import '../auth/widgets/primary_button.dart';
import 'bloc/shop_bloc.dart';
import 'bloc/shop_event.dart';
import 'bloc/shop_state.dart';

class ProductDetailView extends StatefulWidget {
  final ProductModel product;

  const ProductDetailView({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  final ValueNotifier<int> _selectedImageIndexNotifier = ValueNotifier<int>(0);

  @override
  void dispose() {
    _selectedImageIndexNotifier.dispose();
    super.dispose();
  }

  /// Cleans API image URLs that may contain junk characters
  String _cleanImageUrl(String url) {
    String cleaned = url.trim();
    if (cleaned.startsWith('[')) cleaned = cleaned.substring(1);
    if (cleaned.endsWith(']')) cleaned = cleaned.substring(0, cleaned.length - 1);
    cleaned = cleaned.replaceAll('"', '').replaceAll("'", '').trim();
    return cleaned;
  }

  List<String> get _validImages {
    final imgs = <String>[];
    for (final img in widget.product.images) {
      final cleaned = _cleanImageUrl(img);
      if (cleaned.startsWith('http')) {
        imgs.add(cleaned);
      }
    }
    return imgs;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final validImages = _validImages;
    final sizes = ["S", "M", "L", "XL", "2XL"];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Navigator.canPop(context)
                      ? GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Colors.black87, size: 22),
                          ),
                        )
                      : const SizedBox(width: 45, height: 45),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shopping_bag_outlined, color: Colors.black87, size: 22),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Large Image Area
                    ValueListenableBuilder<int>(
                      valueListenable: _selectedImageIndexNotifier,
                      builder: (context, selectedImageIndex, child) {
                        return Container(
                          height: 300,
                          decoration: BoxDecoration(
                            color: const Color(0xffF5F5F5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: validImages.isNotEmpty
                                ? Image.network(
                                    validImages[selectedImageIndex.clamp(0, validImages.length - 1)],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Icon(Icons.checkroom, size: 140, color: Colors.black12),
                                    ),
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.grey.shade300,
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded /
                                                  loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      );
                                    },
                                  )
                                : const Center(
                                    child: Icon(Icons.checkroom, size: 140, color: Colors.black12),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Brand & Title & Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.category.name,
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                product.title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("Price",
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                            const SizedBox(height: 6),
                            Text(
                              "\$${product.price}",
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Thumbnail image rows from API
                    if (validImages.isNotEmpty)
                      SizedBox(
                        height: 65,
                        child: ValueListenableBuilder<int>(
                          valueListenable: _selectedImageIndexNotifier,
                          builder: (context, selectedImageIndex, child) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: validImages.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final isSelected = selectedImageIndex == index;
                                return GestureDetector(
                                  onTap: () {
                                    _selectedImageIndexNotifier.value = index;
                                  },
                                  child: Container(
                                    width: 65,
                                    height: 65,
                                    decoration: BoxDecoration(
                                      border: isSelected
                                          ? Border.all(color: const Color(0xff8E67FF), width: 2)
                                          : null,
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        validImages[index],
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Center(
                                          child: Icon(Icons.checkroom, size: 24, color: Colors.black26),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 25),

                    // Size selection header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Size",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                        GestureDetector(
                          onTap: () {},
                          child: Text("Size Guide",
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Size cards
                    _SizeSelector(sizes: sizes),
                    const SizedBox(height: 25),

                    // Description
                    const Text("Description",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 8),
                    Text(
                      product.description.isNotEmpty
                          ? product.description
                          : "No description available for this product.",
                      style: const TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 30),

                    // Bottom Total Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Total Price",
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87)),
                            SizedBox(height: 4),
                            Text("with VAT,SD",
                                style: TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                        Text(
                          "\$${product.price}",
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Add to Cart Button
      bottomNavigationBar: SafeArea(
        top: false,
        child: BlocConsumer<ShopBloc, ShopState>(
          listener: (context, state) {
            if (state.isAddedToCart) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Added to cart!"),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: PrimaryButton(
                text: "Add to Cart",
                borderRadius: BorderRadius.zero, // Match flat footer style
                onPressed: () {
                  context.read<ShopBloc>().add(AddToCartEvent(product.id.toString()));
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Size Selector using ValueNotifier instead of setState
class _SizeSelector extends StatefulWidget {
  final List<String> sizes;
  const _SizeSelector({required this.sizes});

  @override
  State<_SizeSelector> createState() => _SizeSelectorState();
}

class _SizeSelectorState extends State<_SizeSelector> {
  final ValueNotifier<String?> _selectedSizeNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _selectedSizeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: _selectedSizeNotifier,
      builder: (context, selectedSize, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: widget.sizes.map((size) {
            final isSelected = selectedSize == size;
            return GestureDetector(
              onTap: () {
                _selectedSizeNotifier.value = size;
              },
              child: Container(
                width: 55,
                height: 50,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xff8E67FF) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
