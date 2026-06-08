import 'package:equatable/equatable.dart';

abstract class ShopEvent extends Equatable {
  const ShopEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategories extends ShopEvent {
  const LoadCategories();
}

class LoadProducts extends ShopEvent {
  const LoadProducts();
}

class SelectCategory extends ShopEvent {
  final int? categoryId;
  const SelectCategory(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class ToggleFavoriteEvent extends ShopEvent {
  final String productId;
  const ToggleFavoriteEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class AddToCartEvent extends ShopEvent {
  final String productId;
  const AddToCartEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class SearchProducts extends ShopEvent {
  final String query;
  const SearchProducts(this.query);

  @override
  List<Object?> get props => [query];
}
