import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/carrito_provider.dart';
import '../../../auth/presentation/providers/perfil_provider.dart';
// import '../../../auth/domain/entities/direccion.dart';

/// ─────────────────────────────────────────────────────────────────
/// CheckoutScreen — Diseño premium con stepper visual, glassmorphism
/// y micro-animaciones. Mantiene toda la lógica de negocio original.
/// ─────────────────────────────────────────────────────────────────
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  final _formKey    = GlobalKey<FormState>();
  final _calleCtrl  = TextEditingController();
  final _numeroCtrl = TextEditingController();
  final _ciudadCtrl = TextEditingController();

  String _metodoPago = 'mercadopago';
  bool   _cargando   = false;
  int    _pasoActual = 0; // 0 = dirección, 1 = pago, 2 = tu pedido

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;

  // Constantes de diseño
  static const _naranja       = Color(0xFFFF6933);
  static const _naranjaOscuro = Color(0xFFE85520);
  static const _fondo         = Color(0xFFF5F3F0);
  static const _textoOscuro   = Color(0xFF1E293B);
  static const _textoGris     = Color(0xFF94A3B8);
  static const _cardBg        = Colors.white;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _calleCtrl.dispose();
    _numeroCtrl.dispose();
    _ciudadCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _irAPaso(int paso) {
    // Validar formulario antes de avanzar desde paso 0
    if (_pasoActual == 0 && paso > 0) {
      if (!_formKey.currentState!.validate()) return;
    }
    _animCtrl.reset();
    setState(() => _pasoActual = paso);
    _animCtrl.forward();
  }

  // ── LÓGICA DE NEGOCIO (Refactorizada a UseCase) ─────────────────────────
  Future<void> _confirmar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      final carrito = ref.read(carritoProvider);

      final pedidoId = await ref.read(procesarCheckoutUseCaseProvider).call(
            userId: userId,
            calle: _calleCtrl.text.trim(),
            numero: _numeroCtrl.text.trim(),
            ciudad: _ciudadCtrl.text.trim(),
            metodoPago: _metodoPago,
            total: carrito.total,
            items: carrito.items,
          );

      ref.read(carritoProvider.notifier).vaciar();
      if (mounted) context.go('/pedido/$pedidoId');
    } catch (e) {
      if (mounted) {
        setState(() => _cargando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }


  // ── BUILD ───────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final carrito = ref.watch(carritoProvider);

    // Escuchar direcciones para auto-completar con la principal si los campos están vacíos
    ref.listen(direccionesProvider, (previous, next) {
      if (next.hasValue && _pasoActual == 0) {
        final principal = next.value!.where((d) => d.esPrincipal).firstOrNull;
        if (principal != null && _calleCtrl.text.isEmpty) {
          _calleCtrl.text  = principal.calle;
          _numeroCtrl.text = principal.numero ?? '';
          _ciudadCtrl.text = principal.ciudad;
        }
      }
    });

    if (carrito.items.isEmpty && !_cargando) {
      return _buildEstadoVacio();
    }

    return Scaffold(
      backgroundColor: _fondo,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildStepper(),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildContenidoPaso(carrito),
                    ),
                  ),
                  const SizedBox(height: 100), // espacio para el bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(carrito),
    );
  }

  // ── ESTADO VACÍO ──────────────────────────────────────────────
  Widget _buildEstadoVacio() {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        title: const Text('Confirmar pedido'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: _naranja.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_bag_outlined,
                  size: 64, color: _naranja.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 24),
            const Text('Tu carrito está vacío',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textoOscuro)),
            const SizedBox(height: 8),
            const Text('Agregá productos para hacer tu pedido',
                style: TextStyle(color: _textoGris)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.restaurant_menu, size: 18),
              label: const Text('Explorar restaurantes'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── APP BAR CON GRADIENTE ──────────────────────────────────────
  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Checkout',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_naranja, _naranjaOscuro, Color(0xFFD14A18)],
            ),
          ),
          child: Stack(
            children: [
              // Patrón decorativo
              Positioned(
                right: -30,
                top: -20,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                left: -50,
                bottom: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── STEPPER VISUAL ─────────────────────────────────────────────
  Widget _buildStepper() {
    final pasos = [
      _PasoInfo(Icons.location_on_outlined, 'Dirección'),
      _PasoInfo(Icons.payment_outlined, 'Pago'),
      _PasoInfo(Icons.receipt_long_outlined, 'Tu Pedido'),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: List.generate(pasos.length * 2 - 1, (index) {
          if (index.isOdd) {
            // Línea conectora
            final pasoAnterior = index ~/ 2;
            return Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: pasoAnterior < _pasoActual
                      ? _naranja
                      : const Color(0xFFE2E8F0),
                ),
              ),
            );
          }

          final pasoIndex = index ~/ 2;
          final paso = pasos[pasoIndex];
          final esActivo    = pasoIndex == _pasoActual;
          final esCompletado = pasoIndex < _pasoActual;

          return GestureDetector(
            onTap: pasoIndex <= _pasoActual ? () => _irAPaso(pasoIndex) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: esActivo
                    ? _naranja.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: esCompletado
                          ? _naranja
                          : esActivo
                              ? _naranja
                              : const Color(0xFFE2E8F0),
                      boxShadow: esActivo
                          ? [
                              BoxShadow(
                                color: _naranja.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Icon(
                      esCompletado ? Icons.check_rounded : paso.icon,
                      size: 18,
                      color: (esActivo || esCompletado)
                          ? Colors.white
                          : _textoGris,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    paso.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          esActivo ? FontWeight.w700 : FontWeight.w500,
                      color: esActivo ? _naranja : _textoGris,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── CONTENIDO POR PASO ─────────────────────────────────────────
  Widget _buildContenidoPaso(CarritoState carrito) {
    switch (_pasoActual) {
      case 0:
        return _buildPasoDireccion();
      case 1:
        return _buildPasoPago();
      case 2:
        return _buildPasoResumen(carrito);
      default:
        return const SizedBox();
    }
  }

  // ── PASO 1: DIRECCIÓN ──────────────────────────────────────────
  Widget _buildPasoDireccion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSeccionTitulo(
          icono: Icons.location_on_rounded,
          titulo: '¿Dónde te lo enviamos?',
          subtitulo: 'Ingresá tu dirección de entrega',
        ),
        const SizedBox(height: 16),
        _buildSelectorDirecciones(),
        const SizedBox(height: 16),
        _GlassCard(
          child: Column(
            children: [
              _buildCampoTexto(
                controller: _calleCtrl,
                label: 'Calle',
                hint: 'Ej: Av. Corrientes',
                icon: Icons.signpost_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Ingresá la calle' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _numeroCtrl,
                      label: 'Número',
                      hint: '1234',
                      icon: Icons.pin_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Obligatorio'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _ciudadCtrl,
                      label: 'Ciudad',
                      hint: 'Buenos Aires',
                      icon: Icons.location_city_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Obligatorio'
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Tip informativo
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: Color(0xFF3B82F6)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Verificá que la dirección sea correcta para evitar demoras.',
                  style: TextStyle(
                      fontSize: 12.5, color: Color(0xFF3B82F6), height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── SELECTOR DE DIRECCIONES GUARDADAS ──────────────────────────
  Widget _buildSelectorDirecciones() {
    final asyncDirecciones = ref.watch(direccionesProvider);

    return asyncDirecciones.when(
      data: (direcciones) {
        if (direcciones.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Tus direcciones guardadas',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _textoOscuro,
                ),
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: direcciones.length,
                separatorBuilder: (_, unused) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final dir = direcciones[index];
                  final esSeleccionada = _calleCtrl.text == dir.calle &&
                                       _numeroCtrl.text == dir.numero &&
                                       _ciudadCtrl.text == dir.ciudad;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _calleCtrl.text  = dir.calle;
                        _numeroCtrl.text = dir.numero ?? '';
                        _ciudadCtrl.text = dir.ciudad;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: esSeleccionada ? _naranja.withValues(alpha: 0.05) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: esSeleccionada ? _naranja : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Icon(
                                dir.esPrincipal ? Icons.home_rounded : Icons.location_on_outlined,
                                size: 16,
                                color: esSeleccionada ? _naranja : _textoGris,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  dir.esPrincipal ? 'Principal' : 'Guardada',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: esSeleccionada ? _naranja : _textoGris,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dir.direccionCompleta,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: esSeleccionada ? _naranja : _textoOscuro,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const SizedBox(),
    );
  }

  // ── PASO 2: MÉTODO DE PAGO ─────────────────────────────────────
  Widget _buildPasoPago() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSeccionTitulo(
          icono: Icons.payment_rounded,
          titulo: '¿Cómo querés pagar?',
          subtitulo: 'Elegí tu método de pago preferido',
        ),
        const SizedBox(height: 16),
        _buildMetodoPagoOpcion(
          icono: Icons.account_balance_wallet_rounded,
          titulo: 'MercadoPago',
          subtitulo: 'Pagá con tu cuenta o tarjeta',
          valor: 'mercadopago',
          color: const Color(0xFF009EE3),
        ),
        const SizedBox(height: 12),
        _buildMetodoPagoOpcion(
          icono: Icons.account_balance_rounded,
          titulo: 'Transferencia bancaria',
          subtitulo: 'CBU / Alias directo',
          valor: 'transferencia',
          color: const Color(0xFF10B981),
        ),
        const SizedBox(height: 12),
        _buildMetodoPagoOpcion(
          icono: Icons.attach_money_rounded,
          titulo: 'Efectivo',
          subtitulo: 'Pagás al recibir tu pedido',
          valor: 'efectivo',
          color: const Color(0xFFF59E0B),
        ),

        if (_metodoPago == 'efectivo') ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Color(0xFFD97706)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Prepararemos tu pedido de inmediato. El pago se realiza directamente al repartidor.',
                    style: TextStyle(color: Color(0xFFD97706), fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Info transferencia
        if (_metodoPago == 'transferencia') ...[
          const SizedBox(height: 16),
          _GlassCard(
            accentColor: const Color(0xFF10B981),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.receipt_long_rounded,
                          size: 18, color: Color(0xFF10B981)),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Datos para transferir',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDatoTransferencia('CBU', '0000000000000000000000'),
                const SizedBox(height: 8),
                _buildDatoTransferencia('Alias', 'FASTFOOD.APP'),
                const SizedBox(height: 8),
                _buildDatoTransferencia('Titular', 'FastFood S.A.'),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ── PASO 3: RESUMEN ────────────────────────────────────────────
  Widget _buildPasoResumen(CarritoState carrito) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSeccionTitulo(
          icono: Icons.fact_check_rounded,
          titulo: 'Revisá tu pedido',
          subtitulo: 'Verificá que todo esté correcto',
        ),
        const SizedBox(height: 16),

        // Resumen de dirección
        _GlassCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _naranja.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: _naranja, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Envío a',
                        style: TextStyle(
                            fontSize: 12, color: _textoGris)),
                    const SizedBox(height: 2),
                    Text(
                      '${_calleCtrl.text} ${_numeroCtrl.text}, ${_ciudadCtrl.text}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: _textoOscuro),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _irAPaso(0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _naranja.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Editar',
                      style: TextStyle(
                          color: _naranja,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Resumen de pago
        _GlassCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.payment_rounded,
                    color: Color(0xFF3B82F6), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Método de pago',
                        style:
                            TextStyle(fontSize: 12, color: _textoGris)),
                    const SizedBox(height: 2),
                    Text(
                      _nombreMetodoPago(),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: _textoOscuro),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _irAPaso(1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _naranja.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Editar',
                      style: TextStyle(
                          color: _naranja,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Items del pedido
        const Text('Detalle del pedido',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: _textoOscuro)),
        const SizedBox(height: 12),
        _GlassCard(
          child: Column(
            children: [
              ...carrito.items.asMap().entries.map((entry) {
                final item = entry.value;
                final esUltimo = entry.key == carrito.items.length - 1;
                return Column(
                  children: [
                    Row(
                      children: [
                        // Badge de cantidad
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: _naranja.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${item.cantidad}x',
                              style: const TextStyle(
                                color: _naranja,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(item.nombre,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: _textoOscuro)),
                        ),
                        Text(
                          '\$${item.subtotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _textoOscuro),
                        ),
                      ],
                    ),
                    if (!esUltimo)
                      Divider(
                          color: Colors.grey.withValues(alpha: 0.1), height: 24),
                  ],
                );
              }),
              const SizedBox(height: 12),
              // Desglose
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   const Text('Productos', style: TextStyle(color: _textoGris, fontSize: 13)),
                   Text('\$${carrito.subtotal.toStringAsFixed(0)}', style: const TextStyle(color: _textoGris, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   const Text('Costo de envío', style: TextStyle(color: _textoGris, fontSize: 13)),
                   Text('\$${carrito.costoEnvio.toStringAsFixed(0)}', style: const TextStyle(color: _textoGris, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),

              Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _naranja.withValues(alpha: 0.3),
                      _naranja.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total a pagar',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: _textoOscuro)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_naranja, _naranjaOscuro],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '\$${carrito.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── BOTTOM BAR ─────────────────────────────────────────────────
  Widget _buildBottomBar(CarritoState carrito) {
    final esUltimoPaso = _pasoActual == 2;

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Info del total
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total',
                    style: TextStyle(color: _textoGris, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  '\$${carrito.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: _textoOscuro,
                  ),
                ),
              ],
            ),
          ),
          // Botones de navegación
          if (_pasoActual > 0)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: () => _irAPaso(_pasoActual - 1),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _naranja, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: const Text('Atrás',
                      style: TextStyle(
                          color: _naranja, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _cargando
                  ? null
                  : esUltimoPaso
                      ? _confirmar
                      : () => _irAPaso(_pasoActual + 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: _naranja,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: _cargando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          esUltimoPaso ? 'Confirmar pedido' : 'Siguiente',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        if (!esUltimoPaso) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HELPERS DE UI ──────────────────────────────────────────────

  Widget _buildSeccionTitulo({
    required IconData icono,
    required String titulo,
    required String subtitulo,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _naranja.withValues(alpha: 0.15),
                _naranja.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icono, color: _naranja, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _textoOscuro)),
              const SizedBox(height: 2),
              Text(subtitulo,
                  style:
                      const TextStyle(fontSize: 13, color: _textoGris)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCampoTexto({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: const TextStyle(
          fontWeight: FontWeight.w500, color: _textoOscuro),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: _textoGris),
        floatingLabelStyle:
            const TextStyle(color: _naranja, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildMetodoPagoOpcion({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required String valor,
    required Color color,
  }) {
    final seleccionado = _metodoPago == valor;

    return GestureDetector(
      onTap: () => setState(() => _metodoPago = valor),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.04)
              : _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: seleccionado ? color : const Color(0xFFE2E8F0),
            width: seleccionado ? 2 : 1,
          ),
          boxShadow: seleccionado
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: seleccionado
                    ? color.withValues(alpha: 0.12)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono,
                  color: seleccionado ? color : _textoGris, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: seleccionado ? color : _textoOscuro,
                      )),
                  const SizedBox(height: 2),
                  Text(subtitulo,
                      style: const TextStyle(
                          fontSize: 12, color: _textoGris)),
                ],
              ),
            ),
            // Radio visual
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: seleccionado ? color : const Color(0xFFCBD5E1),
                  width: seleccionado ? 7 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatoTransferencia(String label, String valor) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textoGris)),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(valor,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _textoOscuro,
                    fontSize: 13)),
          ),
        ),
      ],
    );
  }

  String _nombreMetodoPago() {
    switch (_metodoPago) {
      case 'mercadopago':
        return 'MercadoPago';
      case 'transferencia':
        return 'Transferencia bancaria';
      case 'efectivo':
        return 'Efectivo';
      default:
        return _metodoPago;
    }
  }
}

// ── COMPONENTES AUXILIARES ────────────────────────────────────────

class _PasoInfo {
  final IconData icon;
  final String   label;
  const _PasoInfo(this.icon, this.label);
}

/// Card con efecto glassmorphism sutil
class _GlassCard extends StatelessWidget {
  final Widget child;
  final Color? accentColor;

  const _GlassCard({required this.child, this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: accentColor != null
            ? Border.all(color: accentColor!.withValues(alpha: 0.2))
            : Border.all(color: Colors.white.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
