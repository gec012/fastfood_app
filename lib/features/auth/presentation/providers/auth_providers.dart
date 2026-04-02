import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../restaurantes/presentation/providers/restaurante_provider.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/register_restaurante_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../data/repositories/direccion_repository_impl.dart';
import '../../domain/repositories/direccion_repository.dart';

// Proveedor del Repositorio (Implementación)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(supabaseProvider));
});

final direccionRepositoryProvider = Provider<DireccionRepository>((ref) {
  return DireccionRepositoryImpl(ref.watch(supabaseProvider));
});

// Proveedores de UseCases
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final registerRestauranteUseCaseProvider = Provider<RegisterRestauranteUseCase>((ref) {
  return RegisterRestauranteUseCase(
    authRepository: ref.watch(authRepositoryProvider),
    restauranteRepository: ref.watch(restauranteRepositoryProvider),
  );
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

// Proveedor del estado de autenticación (stream)
final authStateProvider = StreamProvider((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

// Proveedor del usuario actual (Future)
final currentUserProvider = FutureProvider((ref) {
  return ref.watch(getCurrentUserUseCaseProvider).call();
});
