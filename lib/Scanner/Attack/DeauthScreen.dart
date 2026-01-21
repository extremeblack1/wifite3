import 'dart:async';

import 'package:wifite/Scanner/wifi%20service.dart';
import 'package:wifite/Setting/paletas.dart';
import 'package:flutter/material.dart';

class DeauthScreen extends StatefulWidget {
  final Map<String, String> target;
  final String password;
  const DeauthScreen({super.key, required this.target, required this.password});
  @override
  State<DeauthScreen> createState() => _DeauthScreenState();
}

class _DeauthScreenState extends State<DeauthScreen> {
  final WifiScannerServices _backend = WifiScannerServices();
  List<int> signalHistory = [];

  @override
  void initState() {
    super.initState();

    // ✅ CORREGIR FORMATO DEL BSSID ANTES DE USARLO
    widget.target['bssid'] = _formatearBSSID(widget.target['bssid']!);
    _backend.bssidObjetivo = widget.target['bssid'];

    // ✅ AUTOINICIAR EL ATAQUE AL ENTRAR (como antes)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _backend.lanzarDeauth(widget.target['bssid']!, widget.password);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.backgroundTop, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header estático - NO usa StreamBuilder
              _buildHeader(),

              // Metrics con Throttle
              _buildMetrics(),

              // Timer display
              _buildTimerDisplay(),

              // Estado del ataque CON THROTTLE
              _buildEstadoAtaque(),

              // Progreso del ataque CON THROTTLE
              _buildProgresoAtaque(),

              // Handshake status CON THROTTLE
              _buildHandshakeStatus(),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  "LOG DE CONSOLA",
                  style: TextStyle(color: Colors.white24, fontSize: 10),
                ),
              ),

              // Terminal CON LIMITE DE LÍNEAS
              Expanded(child: _buildTerminal()),

              // Botones estáticos
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // Indicador de estado del ataque
  Widget _buildEstadoAtaque() {
    return StreamBuilder<String>(
      stream: _backend.estadoAtaqueStream,
      initialData: "INACTIVO",
      builder: (context, snapshot) {
        String estado = snapshot.data ?? "INACTIVO";

        // Definir colores según estado
        Color colorFondo;
        Color colorLED;
        IconData icono;
        String texto;

        switch (estado) {
          case "INICIANDO":
            colorFondo = Colors.orange.withOpacity(0.1);
            colorLED = Colors.orange;
            icono = Icons.pending;
            texto = "INICIANDO ATAQUE...";
            break;
          case "CAPTURANDO":
            colorFondo = Colors.blue.withOpacity(0.1);
            colorLED = Colors.blue;
            icono = Icons.wifi_find;
            texto = "CAPTURANDO TRÁFICO...";
            break;
          case "ATAQUE_ACTIVO":
            colorFondo = Colors.red.withOpacity(0.1);
            colorLED = Colors.red;
            icono = Icons.flash_on;
            texto = "ATAQUE ACTIVO";
            break;
          case "HANDSHAKE_OK":
            colorFondo = Colors.green.withOpacity(0.1);
            colorLED = Colors.green;
            icono = Icons.check_circle;
            texto = "HANDSHAKE CAPTURADO";
            break;
          case "COMPLETADO":
            colorFondo = Colors.purple.withOpacity(0.1);
            colorLED = Colors.purple;
            icono = Icons.done_all;
            texto = "ATAQUE COMPLETADO";
            break;
          case "DETENIDO":
            colorFondo = Colors.grey.withOpacity(0.1);
            colorLED = Colors.grey;
            icono = Icons.stop;
            texto = "ATAQUE DETENIDO";
            break;
          case "ERROR":
            colorFondo = Colors.red.withOpacity(0.1);
            colorLED = Colors.red;
            icono = Icons.error;
            texto = "ERROR EN ATAQUE";
            break;
          default:
            colorFondo = Colors.black.withOpacity(0.1);
            colorLED = Colors.grey;
            icono = Icons.power_settings_new;
            texto = "INACTIVO";
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: colorLED, width: 2),
            boxShadow: [
              BoxShadow(
                color: colorLED.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              // LED INDICADOR
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colorLED,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colorLED.withOpacity(0.8),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Icon(icono, color: Colors.white, size: 16),
              ),

              const SizedBox(width: 15),

              // TEXTO DE ESTADO
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ESTADO DEL ATAQUE",
                      style: TextStyle(
                        color: colorLED,
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      texto,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // PROGRESO EN TIEMPO REAL
              StreamBuilder<String>(
                stream: _backend.progresoStream,
                builder: (context, snapshot) {
                  String progreso = snapshot.data ?? "Esperando inicio...";
                  return Tooltip(
                    message: progreso,
                    child: Icon(
                      Icons.info_outline,
                      color: Colors.white24,
                      size: 20,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Barra de progreso del ataque
  Widget _buildProgresoAtaque() {
    return StreamBuilder<String>(
      stream: _backend.progresoStream,
      initialData: "Preparado para atacar",
      builder: (context, snapshot) {
        String progreso = snapshot.data ?? "";

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "PROGRESO EN TIEMPO REAL",
                style: TextStyle(color: Colors.white24, fontSize: 10),
              ),
              const SizedBox(height: 5),
              Text(
                progreso,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandshakeStatus() {
    bool _lastValue = false;

    return StreamBuilder<bool>(
      stream: _backend.handshakeStream,
      initialData: false,
      builder: (context, snapshot) {
        final bool capturado = snapshot.data ?? false;

        // Evita rebuild si el valor no cambió
        if (capturado == _lastValue && context.mounted) {
          return const SizedBox.shrink();
        }
        _lastValue = capturado;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: capturado
                ? const Color(0xFF00FF41).withOpacity(0.2)
                : Colors.red.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: capturado ? const Color(0xFF00FF41) : Colors.white10,
              width: 2,
            ),
            boxShadow: capturado
                ? [
                    BoxShadow(
                      color: const Color(0xFF00FF41).withOpacity(0.5),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: capturado ? const Color(0xFF00FF41) : Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: capturado
                          ? const Color(0xFF00FF41).withOpacity(0.8)
                          : Colors.red.withOpacity(0.3),
                      blurRadius: capturado ? 10 : 5,
                    ),
                  ],
                ),
                child: capturado
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : const SizedBox(),
              ),
              const SizedBox(width: 15),
              Text(
                capturado ? "¡HANDSHAKE CAPTURADO!" : "ESPERANDO HANDSHAKE...",
                style: TextStyle(
                  color: capturado ? const Color(0xFF00FF41) : Colors.white24,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetrics() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _backend.targetDetailStream,
      builder: (context, snapshot) {
        final data =
            snapshot.data ?? {"pwr": 0, "distancia": 0.0, "velocidad": "0"};
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metric(
                "DISTANCIA",
                data['distancia'] < 0.1
                    ? "Calculando..."
                    : "${(data['distancia'] as double).toStringAsFixed(1)}m",
              ),
              _metric(
                "SEÑAL",
                data['pwr'] == 0 ? "Buscando..." : "-${data['pwr']}dBm",
              ),
              _metric("SPEED", "${data['velocidad']}Mb"),
            ],
          ),
        );
      },
    );
  }

  Widget _metric(String l, String v) => Column(
    children: [
      Text(l, style: const TextStyle(color: Colors.white24, fontSize: 8)),
      Text(
        v,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "TARGET",
                  style: TextStyle(color: AppColors.actionGreen, fontSize: 10),
                ),
                Text(
                  widget.target['essid']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "BSSID: ${widget.target['bssid']}",
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminal() {
    final debouncer = Debouncer(milliseconds: 100); // Añade esta clase

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: StreamBuilder<String>(
        stream: _backend.logStream,
        builder: (context, snapshot) {
          // Usa debouncer para evitar updates rápidos
          debouncer.run(() {});

          final data = snapshot.data ?? "Esperando...";
          final lines = data.split('\n');

          // LIMITA a 20 líneas máximo para evitar sobrecarga
          final limitedLines = lines.length > 20
              ? lines.sublist(lines.length - 20)
              : lines;

          final limitedText = limitedLines.join('\n');

          return SingleChildScrollView(
            reverse: true,
            child: Text(
              limitedText,
              style: const TextStyle(
                color: Color(0xFF00FF00), // Verde hacker
                fontSize: 12,
                fontFamily: 'Monospace',
              ),
            ),
          );
        },
      ),
    );
  }

  // Añade esta clase al final del archivo:

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.withOpacity(0.3),
                foregroundColor: Colors.purpleAccent,
                minimumSize: const Size(double.infinity, 40),
                side: const BorderSide(color: Colors.purpleAccent, width: 1),
              ),
              onPressed: () =>
                  _backend.diagnosticoRedEspecifica(widget.target['bssid']!),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 16),
                  SizedBox(width: 8),
                  Text(
                    "DIAGNÓSTICO DE RED OBJETIVO",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () {
                    _backend.lanzarDeauth(
                      widget.target['bssid']!,
                      widget.password,
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.flash_on, color: Colors.black),
                      SizedBox(width: 8),
                      Text(
                        "DEAUTH",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              StreamBuilder<bool>(
                stream: _backend.handshakeStream,
                builder: (context, snapshot) {
                  bool handshakeCapturado = snapshot.data ?? false;
                  return Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: handshakeCapturado
                            ? AppColors.actionGreen
                            : Colors.grey.withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: handshakeCapturado
                          ? () {
                              _backend.iniciarCracking(
                                widget.target['bssid']!,
                                '/usr/share/wordlists/rockyou.txt',
                                widget.password,
                              );
                            }
                          : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            handshakeCapturado ? Icons.lock_open : Icons.lock,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            handshakeCapturado ? "CRACK" : "ESPERANDO HS",
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerDisplay() {
    return StreamBuilder<int>(
      stream: _backend.timerStream,
      builder: (context, snapshot) {
        int segundos = snapshot.data ?? 600;
        String mins = (segundos ~/ 60).toString().padLeft(2, '0');
        String secs = (segundos % 60).toString().padLeft(2, '0');

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "TIEMPO DE ATAQUE",
                    style: TextStyle(color: Colors.white38, fontSize: 13),
                  ),
                  Text(
                    "$mins:$secs",
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: segundos / 600,
                backgroundColor: Colors.white10,
                color: Colors.orangeAccent,
                minHeight: 2,
              ),
            ],
          ),
        );
      },
    );
  }

  // ============ MÉTODOS AUXILIARES ============

  String _formatearBSSID(String bssid) {
    bssid = bssid.trim().toUpperCase();

    if (bssid.contains(':') || bssid.contains('-')) {
      bssid = bssid.replaceAll('-', ':').replaceAll(' ', '');
      return bssid;
    }

    if (bssid.length == 12) {
      StringBuffer formatted = StringBuffer();
      for (int i = 0; i < 12; i += 2) {
        if (i > 0) formatted.write(':');
        formatted.write(bssid.substring(i, i + 2));
      }
      return formatted.toString();
    }

    return bssid;
  }
}

class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}
