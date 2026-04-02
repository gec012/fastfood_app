import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../pedidos/presentation/providers/pedidos_provider.dart';
import '../../domain/entities/carrito_item.dart';
import '../../domain/usecases/procesar_checkout_usecase.dart';

/// Estado del carrito — lista de items y total.
class CarritoState {
  final List<CarritoItem> items;
  final double costoEnvio;

  CarritoState({
    this.items = const [],
    this.costoEnvio = 0,
  });

  /// Suma de los productos sin envío
  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  /// Total a pagar (productos + envío)
  double get total => subtotal + costoEnvio;

  /// Cantidad total de productos
  int get cantidadTotal => items.fold(0, (sum, item) => sum + item.cantidad);

  /// Copia del estado con cambios
  CarritoState copyWith({
    List<CarritoItem>? items,
    double? costoEnvio,
  }) {
    return CarritoState(
      items: items ?? this.items,
      costoEnvio: costoEnvio ?? this.costoEnvio,
    );
  }
}

/// UseCase Provider
final procesarCheckoutUseCaseProvider = Provider((ref) {
  return ProcesarCheckoutUseCase(
    pedidoRepository: ref.watch(pedidoRepositoryProvider),
    direccionRepository: ref.watch(direccionRepositoryProvider),
  );
});

/// Notifier — maneja la lógica del carrito
class CarritoNotifier extends StateNotifier<CarritoState> {
  CarritoNotifier() : super(CarritoState());

  /// Agregar un producto al carrito.
  /// Si ya existe, suma la cantidad.
  /// Regla de negocio: no se puede mezclar productos de distintos restaurantes.
  void agregar(CarritoItem nuevoItem) {
    final items = [...state.items];

    // Si hay items de otro restaurante, limpiamos el carrito
    if (items.isNotEmpty &&
        items.first.restauranteId != nuevoItem.restauranteId) {
      state = CarritoState(
        items: [nuevoItem],
        costoEnvio: nuevoItem.costoEnvio,
      );
      return;
    }

    // Si el producto ya está, sumamos cantidad
    final index = items.indexWhere((i) => i.productoId == nuevoItem.productoId);
    if (index >= 0) {
      items[index].cantidad++;
    } else {
      items.add(nuevoItem);
    }

    state = state.copyWith(
      items: items,
      costoEnvio: nuevoItem.costoEnvio,
    );
  }

  /// Quitar una unidad de un producto
  void quitar(String productoId) {
    final items = [...state.items];
    final index = items.indexWhere((i) => i.productoId == productoId);

    if (index >= 0) {
      if (items[index].cantidad > 1) {
        items[index].cantidad--;
      } else {
        items.removeAt(index);
      }
    }

    state = state.copyWith(items: items);
  }

  /// Eliminar un producto completamente
  void eliminar(String productoId) {
    state = state.copyWith(
      items: state.items.where((i) => i.productoId != productoId).toList(),
    );
  }

  /// Vaciar el carrito
  void vaciar() {
    state = CarritoState();
  }
}

/// El provider global del carrito — accesible desde cualquier pantalla
final carritoProvider = StateNotifierProvider<CarritoNotifier, CarritoState>(
  (ref) => CarritoNotifier(),
);
