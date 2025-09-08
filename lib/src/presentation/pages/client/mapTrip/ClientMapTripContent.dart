import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:indriver_clone_flutter/src/domain/models/ClientRequestResponse.dart';
import 'package:indriver_clone_flutter/src/domain/models/TimeAndDistanceValues.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapTrip/bloc/ClientMapTripBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapTrip/bloc/ClientMapTripEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapTrip/bloc/ClientMapTripState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/phone_launcher.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultImageUrl.dart';

class ClientMapTripContent extends StatelessWidget {
  final ClientMapTripState state;
  final ClientRequestResponse? clientRequest;

  ClientMapTripContent(this.state, this.clientRequest);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _googleMaps(context),
        Align(
          alignment: Alignment.bottomCenter,
          child: _cardBookingInfo(context),
        ),
      ],
    );
  }

  // Tarjeta de información del oficial y el incidente
  Widget _cardBookingInfo(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.49,
      padding: EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Colors.white, Color.fromARGB(255, 186, 186, 186)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 15),
          Text(
            'DATOS DEL OFICIAL',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: Colors.blueAccent,
            ),
          ),
          ListTile(
            title: Row(
              children: [
                Icon(
                  Icons.check_circle, // Ícono de check
                  color: Colors.green, // Color verde
                  size: 20, // Tamaño del icono
                ),
                Text(
                  ' ${clientRequest?.driver?.name} ${clientRequest?.driver?.lastname}',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(width: 8), // Espacio entre el texto y el icono
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 5, // Sombra del card
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      15,
                    ), // Bordes redondeados
                  ),
                  margin: EdgeInsets.symmetric(
                    vertical: 10,
                  ), // Margen superior e inferior
                  child: Padding(
                    padding: const EdgeInsets.all(
                      15,
                    ), // Espaciado dentro del card
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // GestureDetector para llamar al oficial
                        GestureDetector(
                          onTap: () =>
                              callPhoneNumber(clientRequest?.driver?.phone),
                          child: Row(
                            children: [
                              Icon(
                                Icons.call,
                                size: 18,
                                color: Colors.green,
                              ), // Icono de llamada
                              const SizedBox(width: 8),
                              Text(
                                'Llamar al oficial',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            trailing: DefaultImageUrl(
              url: clientRequest?.driver?.image,
              width: 60,
            ),
          ),
          ListTile(
            title: Text(clientRequest?.car?.brand ?? ''),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${clientRequest?.car?.color} - ${clientRequest?.car?.plate}',
                ),
                Text(
                  'Llega en ${state.timeAndDistanceValues?.duration.text} Aproximadamente',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[900],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            trailing: Image.asset('assets/img/card.png', height: 60, width: 60),
          ),
          SizedBox(height: 10),
          Text(
            'DATOS DEL INCIDENTE',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: Colors.blueAccent,
            ),
          ),
          ListTile(
            title: Text('Ubicaciones', style: TextStyle(fontSize: 15)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lugar de Incidente: ${clientRequest?.pickupDescription}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Respuesta: ${clientRequest?.destinationDescription}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            leading: Icon(Icons.location_on),
          ),
        ],
      ),
    );
  }

  // Mapa de Google
  Widget _googleMaps(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.53,
      child: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: state.cameraPosition,
        markers: Set<Marker>.of(state.markers.values),
        polylines: Set<Polyline>.of(state.polylines.values),
        onMapCreated: (GoogleMapController controller) {
          controller.setMapStyle(null);
          if (state.controller != null) {
            if (!state.controller!.isCompleted) {
              state.controller?.complete(controller);
              if (clientRequest != null) {
                context.read<ClientMapTripBloc>().add(
                  AddMarkerPickup(
                    lat: clientRequest!.pickupPosition.y,
                    lng: clientRequest!.pickupPosition.x,
                  ),
                );
              }
            }
          }
        },
      ),
    );
  }
}
