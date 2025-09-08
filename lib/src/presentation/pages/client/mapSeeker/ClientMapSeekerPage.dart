import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/bloc/ClientMapSeekerBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/bloc/ClientMapSeekerEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/bloc/ClientMapSeekerState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/SOSBottomPanel.dart';

class ClientMapSeekerPage extends StatefulWidget {
  const ClientMapSeekerPage({super.key});

  @override
  State<ClientMapSeekerPage> createState() => _ClientMapSeekerPageState();
}

class _ClientMapSeekerPageState extends State<ClientMapSeekerPage> {
  String? selectedIncidente;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<ClientMapSeekerBloc>();
      bloc.add(ClientMapSeekerInitEvent());
      bloc.add(ListenDriversPositionSocketIO());
      bloc.add(ListenDriversDisconnectedSocketIO());
      bloc.add(FindPosition());
    });
  }

  void _onIncidenteSelected(String? incidente) {
    setState(() {
      selectedIncidente = incidente;
    });
  }

  void _goToBookingPage(ClientMapSeekerState state) {
    Navigator.pushNamed(
      context,
      'client/map/booking',
      arguments: {
        'pickUpLatLng': state.pickUpLatLng,
        'destinationLatLng': state.destinationLatLng,
        'pickUpDescription': state.pickUpDescription,
        'destinationDescription': state.destinationDescription,
        'incidente': selectedIncidente,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: BlocBuilder<ClientMapSeekerBloc, ClientMapSeekerState>(
        builder: (context, state) {
          return Column(
            children: [
              /// Mensaje de advertencia arriba del mapa
              Container(
                width: double.infinity,
                color: Colors.black.withOpacity(0.7),
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                child: const Text(
                  '⚠️ La ubicación mostrada es aproximada y representa el área de cobertura del oficial, no su ubicación exacta.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              /// Mapa (mitad superior)
              Expanded(
                flex: 45,
                child: GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: state.cameraPosition,
                  markers: Set<Marker>.of(state.markers.values),
                  circles: Set<Circle>.of(state.circles.values),
                  onCameraMove: (cameraPosition) {
                    context.read<ClientMapSeekerBloc>().add(
                      OnCameraMove(cameraPosition: cameraPosition),
                    );
                  },
                  onMapCreated: (GoogleMapController controller) {
                    controller.setMapStyle(null);
                    if (state.controller != null &&
                        !state.controller!.isCompleted) {
                      state.controller?.complete(controller);
                    }
                  },
                ),
              ),

              /// Panel SOS
              Expanded(
                flex: 60,
                child: Column(
                  children: [
                    /// Mostrar incidente seleccionado
                    if (selectedIncidente != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Incidente seleccionado: $selectedIncidente',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    /// Panel de selección
                    Expanded(
                      child: SOSBottomPanel(
                        currentAddress: state.pickUpDescription.isNotEmpty
                            ? state.pickUpDescription
                            : 'Buscando ubicación...',
                        onSOSPressed: (String? incidente) {
                          _onIncidenteSelected(incidente);
                          _goToBookingPage(state);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
