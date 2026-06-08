import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../model/product_model.dart';
import '../auth/bloc/auth_bloc.dart';
import '../auth/bloc/auth_event.dart';
import '../auth/welcome_view.dart';
import '../auth/widgets/primary_button.dart';
import 'bloc/shop_bloc.dart';
import 'bloc/shop_event.dart';
import 'bloc/shop_state.dart';
import 'product_detail_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ValueNotifier<int> _activeNavIndexNotifier = ValueNotifier<int>(0);
  final TextEditingController _searchController = TextEditingController();

  final List<Color> _cardColors = const [
    Color(0xffE6F4EA),
    Color(0xffFEF3EC),
    Color(0xffFEF9E7),
    Color(0xffEBF5FB),
    Color(0xffF5EEF8),
    Color(0xffFDEDEC),
    Color(0xffE8F8F5),
    Color(0xffEAECEE),
  ];

  @override
  void initState() {
    super.initState();
    context.read<ShopBloc>().add(const LoadCategories());
    context.read<ShopBloc>().add(const LoadProducts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _activeNavIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  GestureDetector(
                    onTap: () {
                      context.read<AuthBloc>().add(const LogoutRequested());
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WelcomeView(),
                          settings: const RouteSettings(name: 'WelcomeView'),
                        ),
                        (route) => false,
                      );
                    },
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.logout, color: Colors.black87, size: 22),
                    ),
                  ),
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

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hello section
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Welcome to Laza.",
                            style: TextStyle(fontSize: 15, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    // Search & Voice Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  context.read<ShopBloc>().add(SearchProducts(value));
                                },
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                  suffixIcon: BlocBuilder<ShopBloc, ShopState>(
                                    buildWhen: (prev, curr) =>
                                        prev.searchQuery != curr.searchQuery,
                                    builder: (context, state) {
                                      if (state.searchQuery.isNotEmpty) {
                                        return IconButton(
                                          icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                                          onPressed: () {
                                            _searchController.clear();
                                            context.read<ShopBloc>().add(const SearchProducts(''));
                                          },
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                  hintText: "Search...",
                                  hintStyle: const TextStyle(color: Colors.grey),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xff8E67FF),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(Icons.mic, color: Colors.white, size: 22),
                          ),
                        ],
                      ),
                    ),

                    // Choose Brand Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Choose Brand",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              "View All",
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Categories Horizontal List (from API)
                    BlocBuilder<ShopBloc, ShopState>(
                      buildWhen: (prev, curr) =>
                          prev.categories != curr.categories ||
                          prev.selectedCategoryId != curr.selectedCategoryId ||
                          prev.isCategoriesLoading != curr.isCategoriesLoading,
                      builder: (context, state) {
                        if (state.isCategoriesLoading && state.categories.isEmpty) {
                          return const SizedBox(
                            height: 50,
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xff8E67FF),
                                ),
                              ),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 20.0),
                            itemCount: state.categories.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                final isSelected = state.selectedCategoryId == null;
                                return GestureDetector(
                                  onTap: () {
                                    context.read<ShopBloc>().add(const SelectCategory(null));
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 12.0),
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xff8E67FF)
                                          : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.apps, size: 16,
                                            color: isSelected ? Colors.white : Colors.black87),
                                        const SizedBox(width: 8),
                                        Text("All",
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : Colors.black87,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            )),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final category = state.categories[index - 1];
                              final isSelected = state.selectedCategoryId == category.id;
                              return GestureDetector(
                                onTap: () {
                                  context.read<ShopBloc>().add(SelectCategory(category.id));
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12.0),
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xff8E67FF)
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(_getCategoryIcon(category.name),
                                          size: 16,
                                          color: isSelected ? Colors.white : Colors.black87),
                                      const SizedBox(width: 8),
                                      Text(category.name,
                                          style: TextStyle(
                                            color: isSelected ? Colors.white : Colors.black87,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          )),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    // Product Title Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "New Arrival",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              "View All",
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Product Grid (from API)
                    BlocBuilder<ShopBloc, ShopState>(
                      buildWhen: (prev, curr) =>
                          prev.products != curr.products ||
                          prev.isLoading != curr.isLoading ||
                          prev.favoriteProductIds != curr.favoriteProductIds ||
                          prev.errorMessage != curr.errorMessage ||
                          prev.searchQuery != curr.searchQuery,
                      builder: (context, state) {
                        if (state.isLoading && state.products.isEmpty) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xff8E67FF),
                              ),
                            ),
                          );
                        }

                        if (state.errorMessage != null && state.products.isEmpty) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.error_outline, size: 40, color: Colors.grey),
                                  const SizedBox(height: 8),
                                  Text("Could not load products",
                                      style: TextStyle(color: Colors.grey.shade600)),
                                  const SizedBox(height: 8),
                                  PrimaryButton(
                                    text: "Retry",
                                    width: 120.0,
                                    height: 40.0,
                                    borderRadius: BorderRadius.circular(10.0),
                                    onPressed: () {
                                      context.read<ShopBloc>().add(const LoadProducts());
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        if (state.products.isEmpty) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    state.searchQuery.isNotEmpty
                                        ? Icons.search_off
                                        : Icons.inventory_2_outlined,
                                    size: 40,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    state.searchQuery.isNotEmpty
                                        ? 'No results for "${state.searchQuery}"'
                                        : "No products found",
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                          ),
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            final productIdStr = product.id.toString();
                            final isFav = state.favoriteProductIds.contains(productIdStr);
                            final cardColor = _cardColors[index % _cardColors.length];

                            return _buildProductCard(
                              context,
                              product: product,
                              isFav: isFav,
                              cardColor: cardColor,
                              productIdStr: productIdStr,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 50),
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade100,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: _activeNavIndexNotifier,
          builder: (context, activeNavIndex, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, "Home", activeNavIndex),
                _buildNavItem(1, Icons.favorite_border, Icons.favorite, "Favorites", activeNavIndex),
                _buildNavItem(2, Icons.shopping_bag_outlined, Icons.shopping_bag, "Cart", activeNavIndex),
                _buildNavItem(
                    3, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, "Wallet", activeNavIndex),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Cleans API image URLs that may contain junk characters
  String _cleanImageUrl(String url) {
    // Remove surrounding quotes/brackets that the API sometimes returns
    String cleaned = url.trim();
    if (cleaned.startsWith('[')) cleaned = cleaned.substring(1);
    if (cleaned.endsWith(']')) cleaned = cleaned.substring(0, cleaned.length - 1);
    cleaned = cleaned.replaceAll('"', '').replaceAll("'", '').trim();
    return cleaned;
  }

  Widget _buildProductCard(
    BuildContext context, {
    required ProductModel product,
    required bool isFav,
    required Color cardColor,
    required String productIdStr,
  }) {
    // Get the first valid image URL
    String? imageUrl;
    for (final img in product.images) {
      final cleaned = _cleanImageUrl(img);
      if (cleaned.startsWith('http')) {
        imageUrl = cleaned;
        break;
      }
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailView(product: product),
            settings: const RouteSettings(name: 'ProductDetailView'),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Picture Area
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  width: double.infinity,
                  height: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.checkroom, size: 60, color: Colors.black26),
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
                            child: Icon(Icons.checkroom, size: 60, color: Colors.black26),
                          ),
                  ),
                ),
                // Heart Icon
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      context.read<ShopBloc>().add(ToggleFavoriteEvent(productIdStr));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white70,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.black54,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            "\$${product.price}",
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('cloth') || name.contains('fashion')) return Icons.checkroom;
    if (name.contains('electron')) return Icons.devices;
    if (name.contains('furniture')) return Icons.chair;
    if (name.contains('shoe') || name.contains('footwear')) return Icons.ice_skating;
    if (name.contains('sport')) return Icons.sports_basketball;
    if (name.contains('book')) return Icons.book;
    if (name.contains('toy')) return Icons.toys;
    if (name.contains('food') || name.contains('grocer')) return Icons.restaurant;
    return Icons.category;
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData solidIcon, String label, int activeNavIndex) {
    final isSelected = activeNavIndex == index;
    return GestureDetector(
      onTap: () {
        _activeNavIndexNotifier.value = index;
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? solidIcon : outlineIcon,
            color: isSelected ? const Color(0xff8E67FF) : Colors.grey,
            size: 24,
          ),
          if (isSelected) ...[
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Color(0xff8E67FF),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
