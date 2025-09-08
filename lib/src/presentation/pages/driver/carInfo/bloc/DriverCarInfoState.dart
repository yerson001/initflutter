import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:indriver_clone_flutter/src/domain/models/user.dart';
import 'package:indriver_clone_flutter/src/domain/utils/Resource.dart';
import 'package:indriver_clone_flutter/src/presentation/utils/BlocFormItem.dart';

class DriverCarInfoState extends Equatable {
  final int? idDriver;
  final BlocFormItem brand;
  final BlocFormItem plate;
  final BlocFormItem color;
  final Resource? response;
  final GlobalKey<FormState>? formKey;

  DriverCarInfoState({
    this.idDriver,
    this.brand = const BlocFormItem(error: 'Ingresa el marca'),
    this.plate = const BlocFormItem(error: 'Ingresa el placa'),
    this.color = const BlocFormItem(error: 'Ingresa el color'),
    this.formKey,
    this.response,
  });

  DriverCarInfoState copyWith({
    int? idDriver,
    BlocFormItem? brand,
    BlocFormItem? plate,
    BlocFormItem? color,
    GlobalKey<FormState>? formKey,
    Resource? response,
  }) {
    return DriverCarInfoState(
      idDriver: idDriver ?? this.idDriver,
      brand: brand ?? this.brand,
      plate: plate ?? this.plate,
      color: color ?? this.color,
      formKey: formKey,
      response: response,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [brand, plate, color, response, idDriver];
}
