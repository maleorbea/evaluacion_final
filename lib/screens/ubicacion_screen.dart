import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

// Coordenadas fijas del campus UIDE Loja (referencia para el feature).
const double campusLat = -4.0079;
const double campusLng = -79.2113;

class UbicacionScreen extends StatefulWidget {
  const UbicacionScreen({super.key});

  @override
  State<UbicacionScreen> createState() => _UbicacionScreenState();
}

class _UbicacionScreenState extends State<UbicacionScreen> {
  Position? _posicionActual;
  StreamSubscription<Position>? _subscription;

  @override
  void initState() {
    super.initState();
    _iniciarSeguimiento();
  }

  Future<void> _iniciarSeguimiento() async {
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) return;
    }

    _subscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position posicion) {
      setState(() {
        _posicionActual = posicion;
      });
      // ignore: avoid_print
      print('Posición recibida: ${posicion.latitude}, ${posicion.longitude}');
    });
  }

  @override
  void dispose() {
    // Cancelamos la suscripción al stream de ubicación para que deje de
    // emitir posiciones (y de ejecutar el listener) al salir de la pantalla.
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi ubicación')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _posicionActual == null
                ? const Text('Obteniendo ubicación...')
                : Text(
                    'Lat: ${_posicionActual!.latitude.toStringAsFixed(5)}\n'
                    'Lng: ${_posicionActual!.longitude.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 16),
                  ),
            const SizedBox(height: 24),
            if (_posicionActual != null) _buildMensajeProximidad(),
          ],
        ),
      ),
    );
  }

  Widget _buildMensajeProximidad() {
    final double distanciaMetros = Geolocator.distanceBetween(
      _posicionActual!.latitude,
      _posicionActual!.longitude,
      campusLat,
      campusLng,
    );

    final bool cercaDelCampus = distanciaMetros < 500;

    return Row(
      children: [
        Icon(
          cercaDelCampus ? Icons.location_on : Icons.location_off,
          color: cercaDelCampus ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            cercaDelCampus
                ? 'Estás cerca del campus UIDE (${distanciaMetros.toStringAsFixed(0)} m)'
                : 'Estás a ${distanciaMetros.toStringAsFixed(0)} m del campus UIDE',
          ),
        ),
      ],
    );
  }
}
