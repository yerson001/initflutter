import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:indriver_clone_flutter/src/domain/models/ClientRequestResponse.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/ratingTrip/bloc/DriverRatingTripBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/ratingTrip/bloc/DriverRatingTripEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/ratingTrip/bloc/DriverRatingTripState.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultButton.dart';

class DriverRatingTripContent extends StatelessWidget {
  final DriverRatingTripState driverRatingTripState;
  final ClientRequestResponse? clientRequestResponse;

  DriverRatingTripContent(
    this.driverRatingTripState,
    this.clientRequestResponse,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Colors.deepPurple.shade600],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 90, color: Colors.white),
          const SizedBox(height: 16),
          Text(
            '¡Viaje finalizado!',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Tu opinión es muy valiosa para nosotros. Califica a tu ciudadano.',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.05),
          _locationTile(
            icon: Icons.location_on_outlined,
            label: 'lugar de incidente',
            description: clientRequestResponse?.pickupDescription ?? '',
          ),
          const SizedBox(height: 12),
          _locationTile(
            icon: Icons.flag_outlined,
            label: 'Atendido por',
            description: clientRequestResponse?.destinationDescription ?? '',
          ),
          SizedBox(height: screenHeight * 0.06),
          Text(
            'Respuesta al incidente',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${clientRequestResponse?.fareAssigned ?? '0.00'}',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.amberAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: screenHeight * 0.04),
          Text(
            'Califica a tu ciudadano',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          RatingBar.builder(
            itemBuilder: (context, _) =>
                const Icon(Icons.star, color: Colors.amber),
            initialRating: 0,
            minRating: 1,
            itemCount: 5,
            direction: Axis.horizontal,
            allowHalfRating: true,
            unratedColor: Colors.white30,
            onRatingUpdate: (rating) {
              context.read<DriverRatingTripBloc>().add(
                RatingChanged(rating: rating),
              );
            },
          ),
          const Spacer(),
          DefaultButton(
            text: 'CALIFICAR CIUDADANO',
            onPressed: () {
              context.read<DriverRatingTripBloc>().add(
                UpdateRating(idClientRequest: clientRequestResponse!.id),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _locationTile({
    required IconData icon,
    required String label,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white70, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
