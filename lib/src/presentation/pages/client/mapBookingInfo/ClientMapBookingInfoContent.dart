import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:indriver_clone_flutter/src/data/api/ApiConfig.dart';
import 'package:indriver_clone_flutter/src/domain/models/TimeAndDistanceValues.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapBookingInfo/bloc/ClientMapBookingInfoBloc.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapBookingInfo/bloc/ClientMapBookingInfoEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapBookingInfo/bloc/ClientMapBookingInfoState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/SOSBottonPanelSend.dart';
import 'package:indriver_clone_flutter/src/presentation/widgets/DefaultIconBack.dart';

class ClientMapBookingInfoContent extends StatelessWidget {
  final ClientMapBookingInfoState state;
  final TimeAndDistanceValues timeAndDistanceValues;

  const ClientMapBookingInfoContent(
    this.state,
    this.timeAndDistanceValues, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Mitad superior: Mapa
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.45,
          child: Stack(
            children: [
              _googleMaps(context),
              Positioned(top: 50, left: 20, child: DefaultIconBack()),
            ],
          ),
        ),

        // Mitad inferior: Panel
        Expanded(
          child: SosBottomPanelSend(
            state: state,
            timeAndDistanceValues: timeAndDistanceValues,
          ),
        ),
      ],
    );
  }

  Widget _googleMaps(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.60,
      child: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: state.cameraPosition,
        markers: Set<Marker>.of(state.markers.values),
        polylines: Set<Polyline>.of(state.polylines.values),
        onMapCreated: (GoogleMapController controller) {
          controller.setMapStyle(null);
          if (!state.controller!.isCompleted) {
            state.controller?.complete(controller);
          }
        },
      ),
    );
  }
}
