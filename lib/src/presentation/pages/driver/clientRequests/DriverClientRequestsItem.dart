import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:indriver_clone_flutter/src/domain/models/ClientRequestResponse.dart';
import 'package:indriver_clone_flutter/src/domain/models/DriverTripRequest.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/clientRequests/bloc/DriverClientRequestsBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/clientRequests/bloc/DriverClientRequestsEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/clientRequests/bloc/DriverClientRequestsState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/phone_launcher.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/default_text_field.dart';

class DriverClientRequestsItem extends StatelessWidget {
  DriverClientRequestsState state;
  ClientRequestResponse? clientRequest;

  DriverClientRequestsItem(this.state, this.clientRequest);

  @override
  Widget build(BuildContext context) {
    print(
      'Nuevo incidente mostrado: ${clientRequest?.pickupDescription ?? ''}',
    );
    return GestureDetector(
      onTap: () {
        FareOfferedDialog(context, () {
          if (clientRequest != null &&
              state.idDriver != null &&
              context
                  .read<DriverClientRequestsBloc>()
                  .state
                  .fareOffered
                  .value
                  .isNotEmpty) {
            context.read<DriverClientRequestsBloc>().add(
              CreateDriverTripRequest(
                driverTripRequest: DriverTripRequest(
                  idDriver: state.idDriver!,
                  idClientRequest: clientRequest!.id,
                  fareOffered: context
                      .read<DriverClientRequestsBloc>()
                      .state
                      .fareOffered
                      .value, // Ya es String, no se parsea
                  time:
                      clientRequest!.googleDistanceMatrix!.duration.value
                          .toDouble() /
                      60,
                  distance:
                      clientRequest!.googleDistanceMatrix!.distance.value
                          .toDouble() /
                      1000,
                ),
              ),
            );
          } else {
            Fluttertoast.showToast(
              msg: 'No se puede enviar la respuesta',
              toastLength: Toast.LENGTH_LONG,
            );
          }
        });
      },
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: const Color(0xFFFDF6F6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Incidente destacado en rojo
              Card(
                color: const Color(0xFFD32F2F),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                  title: Text(
                    'Incidente: ${clientRequest?.fareOffered ?? "Alerta"}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1.1,
                    ),
                  ),

                  // 👇 aquí reemplazamos el Text por un Row con icono
                  subtitle: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${clientRequest?.client.name ?? ""} ${clientRequest?.client.lastname ?? ""}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            callPhoneNumber(clientRequest?.client?.phone),
                        child: const Icon(
                          Icons.phone,
                          color: Colors.greenAccent,
                          size: 30,
                        ),
                      ),
                    ],
                  ),

                  trailing: _imageUser(),
                ),
              ),
              const SizedBox(height: 10),
              // Datos del viaje
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.location_on,
                    color: Color(0xFF128C7E),
                  ),
                  title: const Text(
                    'Lugar de los hechos',
                    style: TextStyle(
                      color: Color(0xFF128C7E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_textPickup(), _textDestination()],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Tiempo y distancia
              Card(
                color: const Color(0xFFFFF3E0),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.timer, color: Colors.deepOrange),
                  title: const Text(
                    'Tiempo y Distancia',
                    style: TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_textMinutes(), _textDistance()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textMinutes() {
    return Row(
      children: [
        Container(
          width: 140,
          child: Text(
            'Tiempo de llegada: ',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        Flexible(
          child: Text(clientRequest?.googleDistanceMatrix?.duration.text ?? ''),
        ),
      ],
    );
  }

  Widget _textDistance() {
    return Row(
      children: [
        Container(
          width: 140,
          child: Text(
            'Recorrido: ',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        Flexible(
          child: Text(clientRequest?.googleDistanceMatrix?.distance.text ?? ''),
        ),
      ],
    );
  }

  Widget _textPickup() {
    return Row(
      children: [
        Container(
          width: 90,
          child: Text(
            'Ubicación: ',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        Flexible(child: Text(clientRequest?.pickupDescription ?? '')),
      ],
    );
  }

  Widget _textDestination() {
    return Row(
      children: [
        Container(
          width: 90,
          child: Text(
            'Atención: ',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        Flexible(child: Text(clientRequest?.destinationDescription ?? '')),
      ],
    );
  }

  Widget _imageUser() {
    return Container(
      width: 60,
      // margin: EdgeInsets.only(top: 25, bottom: 15),
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipOval(
          child: clientRequest != null
              ? clientRequest!.client.image != null
                    ? FadeInImage.assetNetwork(
                        placeholder: 'assets/img/user_image.png',
                        image: clientRequest?.client.image,
                        fit: BoxFit.cover,
                        fadeInDuration: Duration(seconds: 1),
                      )
                    : Image.asset('assets/img/user_image.png')
              : Container(),
        ),
      ),
    );
  }

  FareOfferedDialog(BuildContext context, Function() submit) {
    return showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: const Color(0xFFF8FFFB),
        title: Row(
          children: const [
            Icon(Icons.message, color: Color(0xFF128C7E), size: 28),
            SizedBox(width: 10),
            Text(
              'Respuesta rápida',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF128C7E),
              ),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
        content: DefaultTexfield(
          text: 'Respuesta',
          icon: Icons.message,
          keyboardType: TextInputType.text,
          //initialValue: 'aceptado',
          background: const Color.fromARGB(255, 19, 18, 18),
          onChanged: (text) {
            context.read<DriverClientRequestsBloc>().add(
              FareOfferedChange(fareOffered: BlocFormItem(value: text)),
            );
          },
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                elevation: 4,
              ),
              icon: const Icon(Icons.send),
              label: const Text('Enviar respuesta'),
              onPressed: () {
                Navigator.pop(context);
                submit();
              },
            ),
          ),
        ],
      ),
    );
  }
}
