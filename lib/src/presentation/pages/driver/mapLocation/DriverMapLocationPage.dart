import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:indriver_clone_flutter/blocSocketIO/BlocSocketIO.dart';
import 'package:indriver_clone_flutter/blocSocketIO/BlocSocketIOEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/mapLocation/bloc/DriverMapLocationEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/mapLocation/bloc/DriverMapLocationBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/mapLocation/bloc/DriverMapLocationState.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultButton.dart';
import 'package:toggle_switch/toggle_switch.dart';

class DriverMapLocationPage extends StatefulWidget {
  const DriverMapLocationPage({super.key});

  @override
  State<DriverMapLocationPage> createState() => _DriverMapLocationPageState();
}

class _DriverMapLocationPageState extends State<DriverMapLocationPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      context.read<DriverMapLocationBloc>().add(DriverMapLocationInitEvent());
      context.read<DriverMapLocationBloc>().add(FindPosition());
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DriverMapLocationBloc, DriverMapLocationState>(
          builder: (context, state) {
            final isConnected = state.position != null;

            return Stack(
              children: [
                GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: state.cameraPosition,
                  markers: Set<Marker>.of(state.markers.values),
                  onMapCreated: (GoogleMapController controller) {
                    controller.setMapStyle(null);
                    if (!state.controller!.isCompleted) {
                      state.controller?.complete(controller);
                    }
                  },
                ),

                // Panel con ToggleSwitch y estado
                Positioned(
                  bottom: 30,
                  left: size.width * 0.1,
                  right: size.width * 0.1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.6)
                          : Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isConnected
                                  ? Icons.check_circle
                                  : Icons.cancel_outlined,
                              color: isConnected ? Colors.green : Colors.red,
                            ),
                            SizedBox(width: 8),
                            Text(
                              isConnected ? 'Conectado' : 'Desconectado',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isConnected
                                    ? Colors.green
                                    : Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        ToggleSwitch(
                          minWidth: size.width * 0.35,
                          minHeight: 50,
                          cornerRadius: 20.0,
                          activeBgColors: [
                            [Colors.green], // Verde para conectado
                            [Colors.grey], // Gris para desconectado
                          ],
                          activeFgColor: Colors.white,
                          inactiveBgColor: Colors.grey[300],
                          inactiveFgColor: Colors.white,
                          initialLabelIndex: isConnected ? 0 : 1,
                          totalSwitches: 2,
                          customTextStyles: [
                            TextStyle(
                              color: const Color.fromARGB(255, 71, 69, 69),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ],
                          labels: ['Conectado', 'Desconectado'],
                          radiusStyle: true,
                          onToggle: (index) {
                            if (index == 0) {
                              context.read<BlocSocketIO>().add(
                                ConnectSocketIO(),
                              );
                              context.read<DriverMapLocationBloc>().add(
                                FindPosition(),
                              );
                            } else {
                              context.read<BlocSocketIO>().add(
                                DisconnectSocketIO(),
                              );
                              context.read<DriverMapLocationBloc>().add(
                                StopLocation(),
                              );
                            }
                            print('Switched to: $index');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget connectionPanel(bool isConnected, void Function() onPressed) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green[100] : Colors.red[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(66, 223, 221, 221),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected ? Icons.check_circle : Icons.cancel,
            color: isConnected ? Colors.green : Colors.red,
          ),
          SizedBox(width: 10),
          Text(
            isConnected ? 'Conectado' : 'Desconectado',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isConnected ? Colors.green : Colors.red[900],
            ),
          ),
          SizedBox(width: 16),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: isConnected ? Colors.red : Colors.green,
            ),
            child: Text(isConnected ? 'Desconectar' : 'Conectar'),
          ),
        ],
      ),
    );
  }
}
