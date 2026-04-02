import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/register_restaurante_screen.dart';
import '../../features/auth/presentation/screens/perfil_screen.dart';
import '../../features/auth/presentation/screens/direcciones_screen.dart';
import '../../features/restaurantes/presentation/screens/home_screen.dart';
import '../../features/restaurantes/presentation/screens/restaurante_screen.dart';
import '../../features/restaurantes/presentation/screens/producto_detalle_screen.dart';
import '../../features/carrito/presentation/screens/carrito_screen.dart';
import '../../features/carrito/presentation/screens/checkout_screen.dart';
import '../../features/pedidos/presentation/screens/seguimiento_screen.dart';
import '../../features/pedidos/presentation/screens/historial_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_pedido_screen.dart';
import '../../features/admin/presentation/screens/admin_menu_screen.dart';
import '../../features/admin/presentation/screens/admin_editar_restaurante_screen.dart';
import '../../features/admin/presentation/screens/admin_metrics_screen.dart';
import '../../features/admin/presentation/screens/admin_promotions_screen.dart';
import '../../features/admin/presentation/screens/pending_approval_screen.dart';
import '../../features/admin/presentation/screens/super_admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/super_admin_detalle_screen.dart';
import '../widgets/main_scaffold.dart';
import '../utils/auth_utils.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [

    // ── Sin autenticación ───────────────────────────
    GoRoute(
      path:    '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path:    '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path:    '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path:    '/register-restaurante',
      builder: (context, state) => const RegisterRestauranteScreen(),
    ),
    GoRoute(
      path:    '/pending',
      builder: (context, state) => const PendingApprovalScreen(),
    ),

    // ── Requiere login ──────────────────────────────
    GoRoute(
      path: '/checkout',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final cliente = await esCliente();
        if (!cliente) return '/admin'; // restaurante -> al admin
        return null;
      },
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/producto_detalle',
      builder: (context, state) {
        if (state.extra == null) return const HomeScreen();
        final extras = state.extra as Map<String, dynamic>;
        return ProductoDetalleScreen(
          producto: extras['producto'],
          restaurante: extras['restaurante'],
        );
      },
    ),
    GoRoute(
      path: '/pedido/:id',
      redirect: (context, state) {
        if (!estaLogueado) return '/login';
        return null;
      },
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return SeguimientoScreen(pedidoId: id);
      },
    ),

    // ── Rutas admin — requiere login + rol restaurante ──
    GoRoute(
      path: '/admin',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/pedido/:id',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AdminPedidoScreen(pedidoId: id);
      },
    ),
    GoRoute(
      path: '/admin/menu',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) => const AdminMenuScreen(),
    ),
    GoRoute(
      path: '/admin/editar-restaurante',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) => const AdminEditarRestauranteScreen(),
    ),
    GoRoute(
      path: '/admin/metricas',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) => const AdminMetricsScreen(),
    ),
    GoRoute(
      path: '/admin/promociones',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final esAdminActual = await esAdmin();
        if (!esAdminActual) return '/home';
        return null;
      },
      builder: (context, state) => const AdminPromotionsScreen(),
    ),

    // ── Rutas super admin ───────────────────────────
    GoRoute(
      path: '/super-admin',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final superAdmin = await esSuperAdmin();
        if (!superAdmin) return '/home';
        return null;
      },
      builder: (context, state) => const SuperAdminDashboardScreen(),
    ),
    GoRoute(
      path: '/super-admin/restaurante/:id',
      redirect: (context, state) async {
        if (!estaLogueado) return '/login';
        final superAdmin = await esSuperAdmin();
        if (!superAdmin) return '/home';
        return null;
      },
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return SuperAdminDetalleScreen(restauranteId: id);
      },
    ),

    // ── Con bottom nav ──────────────────────────────
    ShellRoute(
      builder: (context, state, child) => MainScaffold(child: child),
      routes: [
        GoRoute(
          path:    '/home',
          redirect: (context, state) async {
            if (!estaLogueado) return null; // libre sin login
            final cliente = await esCliente();
            if (!cliente) {
              final superAdmin = await esSuperAdmin();
              return superAdmin ? '/super-admin' : '/admin';
            }
            return null;
          },
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/restaurante/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return RestauranteScreen(restauranteId: id);
          },
        ),
        GoRoute(
          path:    '/carrito',
          redirect: (context, state) async {
            if (!estaLogueado) return null; // libre sin login
            final cliente = await esCliente();
            if (!cliente) return '/admin';
            return null;
          },
          builder: (context, state) => const CarritoScreen(),
        ),
        GoRoute(
          path: '/historial',
          redirect: (context, state) {
            if (!estaLogueado) return '/login';
            return null;
          },
          builder: (context, state) => const HistorialScreen(),
        ),
        GoRoute(
          path:    '/perfil',
          builder: (context, state) => const PerfilScreen(),
          routes: [
            GoRoute(
              path: 'direcciones',
              redirect: (context, state) {
                if (!estaLogueado) return '/login';
                return null;
              },
              builder: (context, state) => const DireccionesScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);