import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../respository/api_service.dart';
import '../../../model/product_model.dart';
import 'shop_event.dart';
import 'shop_state.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  final ApiService _apiService = ApiService();

  ShopBloc() : super(ShopState.initial()) {
    on<LoadCategories>(_onLoadCategories);
    on<LoadProducts>(_onLoadProducts);
    on<SelectCategory>(_onSelectCategory);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<AddToCartEvent>(_onAddToCart);
    on<SearchProducts>(_onSearchProducts);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<ShopState> emit,
  ) async {
    emit(state.copyWith(isCategoriesLoading: true, clearError: true));
    try {
      final categories = await _apiService.getCategories();
      emit(state.copyWith(
        categories: categories,
        isCategoriesLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isCategoriesLoading: false,
        errorMessage: 'Failed to load categories: $e',
      ));
    }
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ShopState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final products = await _apiService.getProducts(limit: 20);
      emit(state.copyWith(
        allProducts: products,
        products: _applySearch(products, state.searchQuery),
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load products: $e',
      ));
    }
  }

  Future<void> _onSelectCategory(
    SelectCategory event,
    Emitter<ShopState> emit,
  ) async {
    if (event.categoryId == null) {
      emit(state.copyWith(
        clearSelectedCategory: true,
        isLoading: true,
        clearError: true,
        searchQuery: '',
      ));
      try {
        final products = await _apiService.getProducts(limit: 20);
        emit(state.copyWith(
          allProducts: products,
          products: products,
          isLoading: false,
        ));
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load products: $e',
        ));
      }
    } else {
      emit(state.copyWith(
        selectedCategoryId: event.categoryId,
        isLoading: true,
        clearError: true,
        searchQuery: '',
      ));
      try {
        final products =
            await _apiService.getProductsByCategory(event.categoryId!);
        emit(state.copyWith(
          allProducts: products,
          products: products,
          isLoading: false,
        ));
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load products: $e',
        ));
      }
    }
  }

  void _onSearchProducts(
    SearchProducts event,
    Emitter<ShopState> emit,
  ) {
    final query = event.query;
    final filtered = _applySearch(state.allProducts, query);
    emit(state.copyWith(
      searchQuery: query,
      products: filtered,
    ));
  }

  List<ProductModel> _applySearch(List<ProductModel> products, String query) {
    if (query.isEmpty) return products;
    final lowerQuery = query.toLowerCase();
    return products.where((p) {
      return p.title.toLowerCase().contains(lowerQuery) ||
          p.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  void _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<ShopState> emit,
  ) {
    final updatedFavorites = Set<String>.from(state.favoriteProductIds);
    if (updatedFavorites.contains(event.productId)) {
      updatedFavorites.remove(event.productId);
    } else {
      updatedFavorites.add(event.productId);
    }
    emit(state.copyWith(favoriteProductIds: updatedFavorites));
  }

  void _onAddToCart(
    AddToCartEvent event,
    Emitter<ShopState> emit,
  ) {
    emit(state.copyWith(isAddedToCart: true));
  }
}
