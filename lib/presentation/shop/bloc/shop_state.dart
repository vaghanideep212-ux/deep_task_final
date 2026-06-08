import 'package:equatable/equatable.dart';
import '../../../model/category_model.dart';
import '../../../model/product_model.dart';

class ShopState extends Equatable {
  final List<CategoryModel> categories;
  final List<ProductModel> allProducts;
  final List<ProductModel> products;
  final int? selectedCategoryId;
  final Set<String> favoriteProductIds;
  final bool isAddedToCart;
  final bool isLoading;
  final bool isCategoriesLoading;
  final String? errorMessage;
  final String searchQuery;

  const ShopState({
    required this.categories,
    required this.allProducts,
    required this.products,
    this.selectedCategoryId,
    required this.favoriteProductIds,
    required this.isAddedToCart,
    this.isLoading = false,
    this.isCategoriesLoading = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  factory ShopState.initial() {
    return const ShopState(
      categories: [],
      allProducts: [],
      products: [],
      selectedCategoryId: null,
      favoriteProductIds: {},
      isAddedToCart: false,
    );
  }

  ShopState copyWith({
    List<CategoryModel>? categories,
    List<ProductModel>? allProducts,
    List<ProductModel>? products,
    int? selectedCategoryId,
    bool clearSelectedCategory = false,
    Set<String>? favoriteProductIds,
    bool? isAddedToCart,
    bool? isLoading,
    bool? isCategoriesLoading,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
  }) {
    return ShopState(
      categories: categories ?? this.categories,
      allProducts: allProducts ?? this.allProducts,
      products: products ?? this.products,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      isAddedToCart: isAddedToCart ?? this.isAddedToCart,
      isLoading: isLoading ?? this.isLoading,
      isCategoriesLoading: isCategoriesLoading ?? this.isCategoriesLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        categories,
        allProducts,
        products,
        selectedCategoryId,
        favoriteProductIds,
        isAddedToCart,
        isLoading,
        isCategoriesLoading,
        errorMessage,
        searchQuery,
      ];
}
