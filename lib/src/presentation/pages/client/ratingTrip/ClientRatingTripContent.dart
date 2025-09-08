import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:indriver_clone_flutter/src/domain/models/ClientRequestResponse.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/ratingTrip/bloc/ClientRatingTripBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/ratingTrip/bloc/ClientRatingTripEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/ratingTrip/bloc/ClientRatingTripState.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultButton.dart';

class ClientRatingTripContent extends StatelessWidget {
  final ClientRatingTripState state;
  final ClientRequestResponse? clientRequestResponse;

  ClientRatingTripContent(this.state, this.clientRequestResponse);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.05,
          vertical: size.height * 0.03,
        ),
        child: Column(
          children: [
            SizedBox(height: size.height * 0.02),
            Icon(
              Icons.check_circle_rounded,
              color: Colors.greenAccent,
              size: size.width * 0.25,
            ),
            SizedBox(height: size.height * 0.015),
            Text(
              '¡Viaje Finalizado!',
              style: TextStyle(
                fontSize: size.width * 0.06,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: size.height * 0.03),

            // Card de ubicaciones
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              color: Colors.white.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _locationTile(
                      icon: Icons.location_on,
                      title: 'LUGAR DE INCIDENTE',
                      subtitle: clientRequestResponse?.pickupDescription ?? '',
                      iconColor: Colors.redAccent,
                    ),
                    Divider(color: Colors.white54),
                    _locationTile(
                      icon: Icons.flag,
                      title: 'ATENDIDO POR',
                      subtitle:
                          clientRequestResponse?.destinationDescription ?? '',
                      iconColor: Colors.blueAccent,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: size.height * 0.04),

            // Precio
            Text(
              'RESPUESTA',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: size.width * 0.045,
                color: Colors.white70,
              ),
            ),
            Text(
              '${clientRequestResponse?.fareAssigned}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: size.width * 0.1,
                color: Colors.amber,
              ),
            ),

            SizedBox(height: size.height * 0.03),

            // Calificación
            Text(
              'Califica al Oficial',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: size.width * 0.05,
                color: Colors.white,
              ),
            ),
            SizedBox(height: size.height * 0.015),
            RatingBar.builder(
              itemBuilder: (context, _) =>
                  Icon(Icons.star_rounded, color: Colors.amber),
              initialRating: 0,
              itemCount: 5,
              itemSize: size.width * 0.1,
              allowHalfRating: true,
              unratedColor: Colors.grey[600],
              onRatingUpdate: (rating) {
                context.read<ClientRatingTripBloc>().add(
                  RatingChanged(rating: rating),
                );
              },
            ),

            SizedBox(height: size.height * 0.05),

            // Botón
            DefaultButton(
              text: 'CALIFICAR SERVICIO',
              onPressed: () {
                context.read<ClientRatingTripBloc>().add(
                  UpdateRating(idClientRequest: clientRequestResponse!.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.15),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.white70, fontSize: 14),
      ),
    );
  }
}
