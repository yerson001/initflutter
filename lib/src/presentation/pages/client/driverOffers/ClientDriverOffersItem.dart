import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:indriver_clone_flutter/src/domain/models/DriverTripRequest.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/driverOffers/bloc/ClientDriverOffersBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/driverOffers/bloc/ClientDriverOffersEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultButton.dart';

class ClientDriverOffersItem extends StatelessWidget {
  DriverTripRequest? driverTripRequest;

  ClientDriverOffersItem(this.driverTripRequest);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card para el "OFICIAL" (información del conductor)
          Center(
            child: Text(
              "Oficial de Policía",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 15,
              ),

              leading: _imageUser(),
              title: Row(
                children: [
                  Icon(
                    Icons.check,
                    size: 20,
                    color: const Color.fromARGB(
                      255,
                      81,
                      81,
                      82,
                    ), // El color puede ser ajustado si prefieres otro
                  ),
                  const SizedBox(width: 8), // Espacio entre el ícono y el texto
                  Text(
                    '${driverTripRequest?.driver?.name ?? ''} ${driverTripRequest?.driver?.lastname ?? ''}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              subtitle: Row(
                children: [
                  Icon(Icons.directions_car, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 6),
                  Text(
                    driverTripRequest?.car?.brand ?? 'Mobilidad',
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ),

          // Tiempo y Distancia (sin envolver en Card)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoRow(
                  Icons.access_time,
                  '${driverTripRequest?.time} min',
                ),
                _buildInfoRow(Icons.place, '${driverTripRequest?.distance} km'),
              ],
            ),
          ),

          // Respuesta (sin envolver en Card)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  Icons.question_answer,
                  size: 20,
                  color: const Color.fromARGB(
                    255,
                    78,
                    80,
                    236,
                  ), // Color similar al de la tarifa
                ),
                const SizedBox(width: 8), // Espaciado entre el ícono y el texto
                Text(
                  '${driverTripRequest?.fareOffered}',
                  style: TextStyle(
                    fontSize: 18,

                    color: const Color.fromARGB(
                      255,
                      22,
                      22,
                      21,
                    ), // Mismo color que el ícono
                    overflow: TextOverflow
                        .ellipsis, // Evitar que el texto se desborde
                  ),
                ),
              ],
            ),
          ),
          // Botón "Aceptar" al final
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: DefaultButton(
              text: 'Aceptar',
              onPressed: () {
                context.read<ClientDriverOffersBloc>().add(
                  AssignDriver(
                    idClientRequest: driverTripRequest!.idClientRequest,
                    idDriver: driverTripRequest!.idDriver,
                    fareAssigned: driverTripRequest!.fareOffered,
                    context: context,
                  ),
                );
              },
              width: double.infinity, // Full width
              height: 50,
              margin: EdgeInsets.zero,
              color: Colors.blueAccent,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build the info row with icon + text
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color.fromARGB(255, 8, 110, 97)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 14, color: Colors.blueAccent)),
      ],
    );
  }

  Widget _imageUser() {
    return Container(
      width: 60,
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipOval(
          child: driverTripRequest != null
              ? driverTripRequest!.driver!.image != null
                    ? FadeInImage.assetNetwork(
                        placeholder: 'assets/img/user_image.png',
                        image: driverTripRequest!.driver!.image!,
                        fit: BoxFit.cover,
                        fadeInDuration: Duration(seconds: 1),
                      )
                    : Image.asset('assets/img/user_image.png')
              : Container(),
        ),
      ),
    );
  }
}
