import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:indriver_clone_flutter/blocSocketIO/BlocSocketIO.dart';
import 'package:indriver_clone_flutter/src/domain/models/PlacemarkData.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/geolocator/GeolocatorUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/socket/SocketUseCases.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/bloc/ClientMapSeekerEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/client/mapSeeker/bloc/ClientMapSeekerState.dart';
import 'package:socket_io_client/socket_io_client.dart';

class ClientMapSeekerBloc
    extends Bloc<ClientMapSeekerEvent, ClientMapSeekerState> {
  GeolocatorUseCases geolocatorUseCases;
  SocketUseCases socketUseCases;
  BlocSocketIO blocSocketIO;

  ClientMapSeekerBloc(
    this.blocSocketIO,
    this.geolocatorUseCases,
    this.socketUseCases,
  ) : super(ClientMapSeekerState()) {
    on<ClientMapSeekerInitEvent>((event, emit) {
      Completer<GoogleMapController> controller =
          Completer<GoogleMapController>();
      emit(state.copyWith(controller: controller));
      // Inmediatamente después de inicializar, pedimos la posición.
      _addComisariaMarkerAndCircle(emit);

      add(FindPosition());
    });

    on<FindPosition>((event, emit) async {
      Position position = await geolocatorUseCases.findPosition.run();

      add(
        ChangeMapCameraPosition(
          lat: position.latitude,
          lng: position.longitude,
        ),
      );

      add(AddMyPositionMarker(lat: position.latitude, lng: position.longitude));

      LatLng userLatLng = LatLng(position.latitude, position.longitude);

      // ✅ Obtener dirección desde geolocator
      CameraPosition cameraPosition = CameraPosition(
        target: userLatLng,
        zoom: 15,
      );

      PlacemarkData placemarkData = await geolocatorUseCases.getPlacemarkData
          .run(cameraPosition);

      // ✅ Guardar también la dirección
      emit(
        state.copyWith(
          position: position,
          pickUpLatLng: userLatLng,
          pickUpDescription: placemarkData.address,
          placemarkData: placemarkData,
        ),
      );
    });

    on<ChangeMapCameraPosition>((event, emit) async {
      try {
        GoogleMapController googleMapController =
            await state.controller!.future;
        await googleMapController.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(event.lat, event.lng),
              zoom: 17,
              bearing: 0,
            ),
          ),
        );
      } catch (e) {
        print('ERROR EN ChangeMapCameraPosition: $e');
      }
    });

    on<OnCameraMove>((event, emit) {
      emit(state.copyWith(cameraPosition: event.cameraPosition));
    });

    on<OnCameraIdle>((event, emit) async {
      try {
        PlacemarkData placemarkData = await geolocatorUseCases.getPlacemarkData
            .run(state.cameraPosition);
        emit(state.copyWith(placemarkData: placemarkData));
      } catch (e) {
        print('OnCameraIdle Error: $e');
      }
    });

    on<OnAutoCompletedPickUpSelected>((event, emit) {
      emit(
        state.copyWith(
          pickUpLatLng: LatLng(event.lat, event.lng),
          pickUpDescription: event.pickUpDescription,
        ),
      );
    });

    on<OnAutoCompletedDestinationSelected>((event, emit) {
      emit(
        state.copyWith(
          destinationLatLng: LatLng(event.lat, event.lng),
          destinationDescription: event.destinationDescription,
        ),
      );
    });

    on<ListenDriversPositionSocketIO>((event, emit) async {
      if (blocSocketIO.state.socket != null) {
        blocSocketIO.state.socket?.on('new_driver_position', (data) {
          add(
            AddDriverPositionMarker(
              idSocket: data['id_socket'] as String,
              id: data['id'] as int,
              lat: data['lat'] as double,
              lng: data['lng'] as double,
            ),
          );
        });
      }
    });

    on<ListenDriversDisconnectedSocketIO>((event, emit) {
      if (blocSocketIO.state.socket != null) {
        blocSocketIO.state.socket?.on('driver_disconnected', (data) {
          print('Id: ${data['id_socket']}');
          add(
            RemoveDriverPositionMarker(idSocket: data['id_socket'] as String),
          );
        });
      }
    });

    on<RemoveDriverPositionMarker>((event, emit) {
      final newMarkers = Map.of(state.markers);
      final newCircles = Map.of(state.circles);
      newMarkers.remove(MarkerId(event.idSocket));
      newCircles.remove(CircleId(event.idSocket));

      emit(state.copyWith(markers: newMarkers, circles: newCircles));
    });

    on<AddMyPositionMarker>((event, emit) async {
      BitmapDescriptor imageMarker = await geolocatorUseCases.createMarker.run(
        'assets/img/my_location.png',
      );
      Marker marker = geolocatorUseCases.getMarker.run(
        'My Position',
        event.lat,
        event.lng,
        'Mi posición',
        '',
        imageMarker,
      );
      emit(
        state.copyWith(
          markers: Map.of(state.markers)..[marker.markerId] = marker,
        ),
      );
    });

    on<AddDriverPositionMarker>((event, emit) async {
      BitmapDescriptor descriptor = await geolocatorUseCases.createMarker.run(
        'assets/img/my_police.png',
      );

      Marker marker = geolocatorUseCases.getMarker.run(
        event.idSocket,
        event.lat,
        event.lng,
        'oficial',
        'En servicio',
        descriptor,
      );

      CircleId circleId = CircleId(event.idSocket);
      Circle circle = Circle(
        circleId: circleId,
        center: LatLng(event.lat, event.lng),
        radius: 500, // radio de la geocerca en metros
        strokeWidth: 1,
        strokeColor: Colors.blue.withOpacity(0.5),
        fillColor: Colors.blue.withOpacity(0.1),
      );

      emit(
        state.copyWith(
          markers: Map.of(state.markers)..[marker.markerId] = marker,
          circles: Map.of(state.circles)..[circle.circleId] = circle,
        ),
      );
    });
  }

  void _addComisariaMarkerAndCircle(Emitter<ClientMapSeekerState> emit) async {
    final LatLng comisariaLatLng = LatLng(
      -16.383393393142416,
      -71.51738761843626,
    );

    // Usa un ícono personalizado si tienes, si no usa uno predeterminado
    BitmapDescriptor comisariaIcon = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(48, 48)),
      'assets/img/police_station.png', // tu icono personalizado
    );

    Marker comisariaMarker = Marker(
      markerId: MarkerId('comisaria_fija'),
      position: comisariaLatLng,
      icon: comisariaIcon,
      infoWindow: InfoWindow(title: 'Comisaría Central'),
    );

    Circle comisariaCircle = Circle(
      circleId: CircleId('comisaria_geocerca'),
      center: comisariaLatLng,
      radius: 500, // metros de cobertura
      strokeWidth: 1,
      strokeColor: const Color.fromARGB(108, 244, 67, 54).withOpacity(0.7),
      fillColor: const Color.fromARGB(134, 244, 67, 54).withOpacity(0.2),
    );

    emit(
      state.copyWith(
        markers: Map.of(state.markers)
          ..[comisariaMarker.markerId] = comisariaMarker,
        circles: Map.of(state.circles)
          ..[comisariaCircle.circleId] = comisariaCircle,
      ),
    );
  }
}
