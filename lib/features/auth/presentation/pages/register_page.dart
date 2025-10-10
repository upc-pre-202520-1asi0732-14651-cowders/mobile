import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/auth_event.dart';
import '../blocs/auth_state.dart';
import 'login_page.dart';
import '../../../app/presentation/pages/main_view.dart';

  class RegisterPage extends StatefulWidget {
    const RegisterPage({super.key});

    @override
    State<RegisterPage> createState() => _RegisterPageState();
  }

  class _RegisterPageState extends State<RegisterPage> with TickerProviderStateMixin {
    bool _isVisible = false;
    final TextEditingController _nameController = TextEditingController();
    final TextEditingController _emailController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();
  bool _agreeToSaaS = false;

    late AnimationController _slideController;
    late AnimationController _fadeController;
    late Animation<Offset> _slideAnimation;
    late Animation<double> _fadeAnimation;

    @override
    void initState() {
      super.initState();
      
      _slideController = AnimationController(
        duration: const Duration(milliseconds: 800),
        vsync: this,
      );
      
      _fadeController = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );

      _slideAnimation = Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOutCubic,
      ));

      _fadeAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOut,
      ));

      // Start animations with safety check
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fadeController.forward();
          _slideController.forward();
        }
      });
    }

    @override
    void dispose() {
      _slideController.dispose();
      _fadeController.dispose();
      _nameController.dispose();
      _emailController.dispose();
      _passwordController.dispose();
      super.dispose();
    }

    bool _isValidEmail(String email) {
      return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    }

    String? _validateForm() {
      if (_nameController.text.trim().isEmpty) {
        return 'El nombre de usuario es obligatorio';
      }
      if (_nameController.text.trim().length < 3) {
        return 'El nombre de usuario debe tener al menos 3 caracteres';
      }
      if (_emailController.text.trim().isEmpty) {
        return 'El email es obligatorio';
      }
      if (!_isValidEmail(_emailController.text.trim())) {
        return 'Error de email: Por favor ingresa un email válido';
      }
      if (_passwordController.text.trim().isEmpty) {
        return 'La contraseña es obligatoria';
      }
      if (_passwordController.text.trim().length < 6) {
        return 'La contraseña debe tener al menos 6 caracteres';
      }
     if (!_agreeToSaaS) {
       return 'Debes aceptar el Acuerdo de Servicio para continuar';
     }
      return null;
    }

    String _getErrorMessage(String serverError) {
      // Convertir errores del servidor a mensajes amigables
      final errorLower = serverError.toLowerCase();
      
      if (errorLower.contains('email') && errorLower.contains('invalid')) {
        return 'Error de email: Por favor ingresa un email válido';
      } else if (errorLower.contains('email') && errorLower.contains('already')) {
        return 'Este email ya está registrado. Intenta con otro email.';
      } else if (errorLower.contains('username') && errorLower.contains('already')) {
        return 'Este nombre de usuario ya existe. Intenta con otro.';
      } else if (errorLower.contains('password') && errorLower.contains('weak')) {
        return 'La contraseña es muy débil. Debe tener al menos 8 caracteres.';
      } else if (errorLower.contains('required')) {
        return 'Todos los campos son obligatorios.';
      } else if (errorLower.contains('network') || errorLower.contains('connection')) {
        return 'Error de conexión. Verifica tu internet e intenta nuevamente.';
      } else {
        return 'Ha ocurrido un error inesperado. Intenta nuevamente.';
      }
    }

    void _showErrorDialog(String message) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.white,
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    Colors.red.shade50.withOpacity(0.3),
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ícono animado
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.red.shade400,
                          Colors.red.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.shade200,
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Título
                  const Text(
                    '¡Ups! Algo salió mal',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // Mensaje de error
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.shade200,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Botón de acción
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Entendido',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    void _showSaaSAgreementDialog() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.white,
            elevation: 8,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    Colors.blue.shade50.withOpacity(0.3),
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF00695C),
                              Color(0xFF004D40),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Acuerdo de Servicio',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              'Moobile S.A.C.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Agreement content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          '''El presente Acuerdo de Servicio ("Acuerdo") se celebra entre Moobile S.A.C., en adelante "Moobile", proveedor de la plataforma digital y titular de todos los derechos asociados, y el Usuario, entendido como toda persona natural o jurídica que acceda o utilice los servicios ofrecidos por Moobile, ya sea en calidad de productor ganadero independiente o empresa ganadera.

  Este documento define los derechos, obligaciones y restricciones aplicables a todos los usuarios, y se integra públicamente como parte de los Términos y Condiciones del sitio web, en cumplimiento de los principios de transparencia, accesibilidad y normativas legales vigentes.

  La aceptación de este Acuerdo se realiza mediante el uso o registro en la plataforma Moobile, ya sea a través de la aplicación móvil o el sitio web oficial.

  1. Aceptación del Acuerdo

  El Usuario declara haber leído, comprendido y aceptado todos los términos del presente Acuerdo. El uso continuado del Servicio implicará la aceptación plena y voluntaria de estas condiciones.

  2. Definiciones

  A efectos del presente documento, se entiende por:

  Plataforma: El sistema digital desarrollado y administrado por Moobile que permite gestionar información veterinaria, historial de animales, citas, tratamientos, reportes y otros servicios relacionados.

  Usuario: Persona natural o jurídica que accede a los servicios SaaS de Moobile.

  Cuenta: Perfil personal o empresarial creado por el Usuario para acceder a la Plataforma.

  Datos del Usuario: Toda información ingresada o generada por el Usuario dentro de la Plataforma, incluyendo datos de identificación, registros de animales y transacciones.

  Servicio: El acceso en línea a las funcionalidades de Moobile, bajo modalidad de Software como Servicio.

  3. Objeto del Acuerdo

  El presente Acuerdo tiene por objeto establecer los términos y condiciones bajo los cuales Moobile otorga al Usuario una licencia limitada, no exclusiva, intransferible y revocable para utilizar la Plataforma, conforme a los fines previstos y de acuerdo con las disposiciones aquí establecidas.

  4. Acceso y Uso del Servicio

  4.1. El Usuario podrá acceder al Servicio mediante la creación de una cuenta personal o corporativa.
  4.2. El Usuario se compromete a proporcionar información veraz, completa y actualizada.
  4.3. El acceso al Servicio podrá estar sujeto a planes gratuitos o de suscripción según las condiciones comerciales vigentes.
  4.4. El Usuario no podrá:
  • Copiar, modificar o distribuir el software sin autorización.
  • Utilizar la Plataforma con fines ilícitos, fraudulentos o contrarios a la moral y buenas costumbres.
  • Intentar descompilar o realizar ingeniería inversa sobre el software.

  5. Propiedad Intelectual

  Todos los derechos de propiedad intelectual sobre la Plataforma, su código fuente, diseño, logotipos, marcas, bases de datos y documentación son propiedad exclusiva de Moobile S.A.C.. El Usuario no adquiere derecho alguno sobre dichos elementos, salvo el uso limitado otorgado por este Acuerdo.

  6. Confidencialidad y Protección de Datos

  6.1. Moobile garantiza que los Datos del Usuario serán tratados con estricta confidencialidad y conforme a la Ley N.º 29733 – Ley de Protección de Datos Personales del Perú, su Reglamento y normas complementarias.
  6.2. Los datos ingresados por el Usuario se emplearán únicamente para el funcionamiento del Servicio, la mejora de la experiencia de uso y el cumplimiento de obligaciones legales.
  6.3. Moobile podrá anonimizar o agregar datos con fines estadísticos o de mejora del sistema, sin comprometer información personal identificable.

  7. Exclusión de Intermediación Financiera

  Moobile no gestiona ni intermedia pagos entre los Usuarios ni entre terceros. Cualquier transacción económica que pudiera derivarse del uso de la Plataforma es responsabilidad exclusiva de las partes involucradas. Moobile no asume obligación alguna respecto a la recepción, administración o transferencia de fondos, ni garantiza la validez o cumplimiento de acuerdos financieros entre Usuarios o con proveedores externos.

  8. Disponibilidad y Mantenimiento del Servicio

  8.1. Moobile se compromete a mantener una disponibilidad mínima del 99% mensual del Servicio, salvo interrupciones planificadas por mantenimiento o causas de fuerza mayor.
  8.2. Los mantenimientos programados serán comunicados con antelación razonable.
  8.3. Moobile podrá actualizar la Plataforma para incorporar mejoras de seguridad, rendimiento o nuevas funcionalidades, sin necesidad de notificación previa.

  9. Duración y Terminación

  9.1. El presente Acuerdo entrará en vigor desde la aceptación por parte del Usuario y se mantendrá vigente mientras éste utilice la Plataforma.
  9.2. Cualquiera de las partes podrá dar por terminado el Acuerdo en cualquier momento, notificando por los canales establecidos.
  9.3. Moobile podrá suspender o cancelar el acceso del Usuario en caso de incumplimiento de las condiciones aquí descritas.

  10. Limitación de Responsabilidad

  Moobile no será responsable por:
  • Daños indirectos, pérdida de datos o lucro cesante derivados del uso o imposibilidad de uso del Servicio.
  • Fallos ocasionados por la red de internet, proveedores externos o configuraciones del dispositivo del Usuario.
  • Contenidos o acciones realizados por terceros dentro de la Plataforma.

  11. Modificaciones al Acuerdo

  Moobile se reserva el derecho de modificar, actualizar o complementar los términos del presente Acuerdo en cualquier momento. Las modificaciones serán publicadas en la Plataforma o notificadas al Usuario por medios electrónicos. El uso continuado del Servicio después de la publicación de los cambios constituirá la aceptación plena de las nuevas condiciones. En caso de no estar de acuerdo con las modificaciones, el Usuario podrá cancelar su cuenta y dejar de utilizar el Servicio sin penalización alguna.

  12. Ley Aplicable y Jurisdicción

  El presente Acuerdo se rige por las leyes de la República del Perú. Cualquier controversia derivada del mismo será resuelta ante los tribunales competentes de Lima, Perú.''',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Cerrar',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            setState(() {
                              _agreeToSaaS = true;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00695C),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Aceptar',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    void _showSuccessDialog() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.white,
            elevation: 8,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    Colors.green.shade50.withOpacity(0.3),
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ícono animado
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.green.shade400,
                          Colors.green.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade200,
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Título
                  const Text(
                    '¡Registro Exitoso!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // Mensaje de éxito
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.green.shade200,
                        width: 1,
                      ),
                    ),
                     child: Text(
                       'Tu cuenta ha sido creada correctamente. ¡Bienvenido a Moobile!',
                       style: TextStyle(
                         fontSize: 16,
                         height: 1.5,
                         color: Colors.green.shade800,
                         fontWeight: FontWeight.w500,
                       ),
                       textAlign: TextAlign.center,
                     ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Botón de acción
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                       onPressed: () {
                         Navigator.of(context).pop(); // Cerrar dialog
                         Navigator.pushAndRemoveUntil(
                           context,
                           MaterialPageRoute(builder: (_) => const MainView()),
                           (route) => false, // Remover todas las rutas anteriores
                         );
                       },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                       child: const Text(
                         'Continuar',
                         style: TextStyle(
                           fontWeight: FontWeight.w600,
                           fontSize: 16,
                         ),
                       ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Color(0xFF00695C),
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            // Imagen superior - con animación de fade
            SafeArea(
              bottom: false,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Hero(
                      tag: 'register_image',
                      child: Image.asset(
                        'assets/images/register.png',
                        height: 140, // Más pequeño para dar espacio
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Contenedor inferior - expandido con scroll interno
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: BlocConsumer<AuthBloc, AuthState>(
                          listener: (context, state) {
                            if (state is SuccessRegisterState) {
                              _showSuccessDialog();
                            }
                            if (state is FailureState) {
                              final friendlyMessage = _getErrorMessage(state.errorMessage);
                              _showErrorDialog(friendlyMessage);
                            }
                          },
                          builder: (context, state) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Crear tu Cuenta",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00695C),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Crea tu cuenta para comenzar tu viaje",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 30),

                                _customInput(
                                  controller: _nameController,
                                  hint: "Nombre de usuario",
                                  icon: Icons.person_outline,
                                ),
                                const SizedBox(height: 20),

                                _customInput(
                                  controller: _emailController,
                                  hint: "Email",
                                  icon: Icons.email_outlined,
                                ),
                                const SizedBox(height: 20),

                                _customInput(
                                  controller: _passwordController,
                                  hint: "Contraseña",
                                  icon: Icons.lock_outline,
                                  obscure: !_isVisible,
                                  suffix: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _isVisible = !_isVisible;
                                      });
                                    },
                                    icon: Icon(
                                      _isVisible ? Icons.visibility : Icons.visibility_off,
                                      color: Color(0xFF00695C),
                                    ),
                                  ),
                                ),
                                 const SizedBox(height: 20),

                                 // SaaS Agreement checkbox
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: _agreeToSaaS,
                                      activeColor: Color(0xFF00695C),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          _agreeToSaaS = value ?? false;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: RichText(
                                          text: TextSpan(
                                            text: 'Acepto el ',
                                            style: TextStyle(color: Colors.grey, fontSize: 14),
                                            children: [
                                              WidgetSpan(
                                                child: GestureDetector(
                                                  onTap: () => _showSaaSAgreementDialog(),
                                                  child: Text(
                                                    'Acuerdo de Servicio SaaS',
                                                    style: TextStyle(
                                                      color: Color(0xFF00695C),
                                                      fontWeight: FontWeight.bold,
                                                      decoration: TextDecoration.underline,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              TextSpan(text: ' de Moobile'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 30),

                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                     style: ElevatedButton.styleFrom(
                                       backgroundColor: _agreeToSaaS
                                           ? Color(0xFF00695C)
                                           : Colors.grey.shade300,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                     onPressed: (state is LoadingAuthState || !_agreeToSaaS)
                                         ? null
                                        : () {
                                            final validationError = _validateForm();
                                            if (validationError != null) {
                                              _showErrorDialog(validationError);
                                              return;
                                            }

                                            BlocProvider.of<AuthBloc>(context).add(
                                              SignUpEvent(
                                                username: _nameController.text.trim(),
                                                password: _passwordController.text.trim(),
                                                email: _emailController.text.trim(),
                                              ),
                                            );
                                          },
                                    child: state is LoadingAuthState
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : Text(
                                            "Crear Cuenta",
                                             style: TextStyle(
                                               color: _agreeToSaaS
                                                   ? Colors.white
                                                   : Colors.grey.shade600,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 30),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "¿Ya tienes una cuenta? ",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (_) => const LoginPage()),
                                        );
                                      },
                                      child: const Text(
                                        "Iniciar Sesión",
                                        style: TextStyle(
                                          color: Color(0xFF00695C),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // Padding bottom para SafeArea
                                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget _customInput({
      required TextEditingController controller,
      String? hint,
      required IconData icon,
      bool obscure = false,
      Widget? suffix,
    }) {
      return TextField(
        controller: controller,
        obscureText: obscure,
        cursorColor: Color(0xFF00695C),
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Color(0xFF00695C)),
          suffixIcon: suffix,
          hintText: hint,
          hintStyle: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 15,
            color: Colors.grey.shade500,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00695C)),
          ),
        ),
      );
    }
  }
