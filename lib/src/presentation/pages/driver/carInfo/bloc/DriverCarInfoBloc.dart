import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:indriver_clone_flutter/src/domain/models/AuthResponse.dart';
import 'package:indriver_clone_flutter/src/domain/models/DriverCarInfo.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/auth/AuthUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/driver-car-info/DriverCarInfoUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/useCases/users/UsersUseCases.dart';
import 'package:indriver_clone_flutter/src/domain/utils/Resource.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/bloc/DriverCarInfoEvent.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/carInfo/bloc/DriverCarInfoState.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';

class DriverCarInfoBloc extends Bloc<DriverCarInfoEvent, DriverCarInfoState> {
  AuthUseCases authUseCases;
  DriverCarInfoUseCases driverCarInfoUseCases;
  final formKey = GlobalKey<FormState>();

  DriverCarInfoBloc(this.authUseCases, this.driverCarInfoUseCases)
    : super(DriverCarInfoState()) {
    on<DriverCarInfoInitEvent>((event, emit) async {
      print('**************DriverCarInfoInitEvent ejecutado*************');
      emit(state.copyWith(formKey: formKey));
      AuthResponse authResponse = await authUseCases.getUserSession.run();
      print('ID del conductor: ${authResponse.user.id}');
      Resource response = await driverCarInfoUseCases.getDriverCarInfo.run(
        authResponse.user.id!,
      );
      if (response is Success) {
        final driverCarInfo = response.data as DriverCarInfo;
        print('Datos traídos del backend:');
        print('Marca: ${driverCarInfo.brand}');
        print('Placa: ${driverCarInfo.plate}');
        print('Color: ${driverCarInfo.color}');
        emit(
          state.copyWith(
            idDriver: authResponse.user.id!,
            brand: BlocFormItem(value: driverCarInfo.brand),
            plate: BlocFormItem(value: driverCarInfo.plate),
            color: BlocFormItem(value: driverCarInfo.color),
            formKey: formKey,
          ),
        );
      } else {
        print('No se encontraron datos de vehículo para este conductor.');
        emit(state.copyWith(idDriver: authResponse.user.id!, formKey: formKey));
      }
    });
    on<BrandChanged>((event, emit) {
      emit(
        state.copyWith(
          brand: BlocFormItem(
            value: event.brand.value,
            error: event.brand.value.isEmpty ? 'Ingresa la marca' : null,
          ),
          formKey: formKey,
        ),
      );
    });
    on<PlateChanged>((event, emit) {
      emit(
        state.copyWith(
          plate: BlocFormItem(
            value: event.plate.value,
            error: event.plate.value.isEmpty
                ? 'Ingresa la placa del vehiculo'
                : null,
          ),
          formKey: formKey,
        ),
      );
    });
    on<ColorChanged>((event, emit) {
      emit(
        state.copyWith(
          color: BlocFormItem(
            value: event.color.value,
            error: event.color.value.isEmpty
                ? 'Ingresa el color del vehiculo'
                : null,
          ),
          formKey: formKey,
        ),
      );
    });

    on<FormSubmit>((event, emit) async {
      if (state.idDriver == null) {
        emit(state.copyWith(formKey: formKey));
        print('No se pudo obtener el id del conductor');
        return;
      }
      emit(state.copyWith(response: Loading(), formKey: formKey));
      print(
        'Form submitted with values:${state.idDriver}, ${state.brand.value}, ${state.plate.value}, ${state.color.value}',
      );

      Resource response = await driverCarInfoUseCases.createDriverCarInfo.run(
        DriverCarInfo(
          idDriver: state.idDriver,
          brand: state.brand.value,
          plate: state.plate.value,
          color: state.color.value,
        ),
      );
      emit(state.copyWith(response: response, formKey: formKey));
    });
  }
}
