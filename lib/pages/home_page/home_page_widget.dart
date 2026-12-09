import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/custom_code/widgets/inter_phone_sip.dart';
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';

export 'home_page_model.dart';

class HomePageWidget extends StatelessWidget {
  const HomePageWidget({super.key});

  static const routeName = 'HomePage';
  static const routePath = '/homePage';

  Future<void> _cerrarSesion(BuildContext context) async {
    final router = GoRouter.of(context);
    router.prepareAuthEvent();
    await authManager.signOut();
    router.clearRedirectLocation();
    if (context.mounted) context.goNamedAuth(LoginWidget.routeName, true);
  }

  Widget _acceso(
      BuildContext context, IconData icono, String titulo, String ruta) {
    return ListTile(
      leading: Icon(icono),
      title: Text(titulo),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.pushNamed(ruta),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Scaffold(
      backgroundColor: tema.primaryBackground,
      appBar: AppBar(
        backgroundColor: tema.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('InterPhone'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => _cerrarSesion(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AuthUserStreamWidget(
              builder: (context) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: tema.secondaryBackground,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              etiquetaExtension(currentUserDocument?.extension),
                              style: tema.titleLarge),
                          const SizedBox(height: 8),
                          ValueListenableBuilder<bool>(
                            valueListenable: InterPhoneSip.ready,
                            builder: (context, conectado, child) => Row(
                              children: [
                                Icon(
                                  conectado
                                      ? Icons.check_circle
                                      : Icons.link_off,
                                  color: conectado
                                      ? tema.success
                                      : tema.secondaryText,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                    conectado
                                        ? 'SIP registrado'
                                        : 'Sin conexión SIP',
                                    style: tema.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _acceso(context, Icons.dialpad, 'Marcador',
                      MarcadorWidget.routeName),
                  _acceso(context, Icons.contacts_outlined, 'Contactos',
                      ContactosWidget.routeName),
                  _acceso(context, Icons.history, 'Historial de llamadas',
                      LlamadasWidget.routeName),
                  _acceso(context, Icons.person_outline, 'Mi perfil',
                      PerfilWidget.routeName),
                  if (currentUserDocument?.role == 'administrador')
                    _acceso(context, Icons.admin_panel_settings_outlined,
                        'Administración', AdministracionWidget.routeName),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
