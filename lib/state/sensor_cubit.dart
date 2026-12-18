import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SensorCubit extends Cubit<Map<String, double>> {
  SensorCubit()
    : super(const {
        'ketinggian_air': 126.5,
        'pergeseran_tanah': 2.1,
        'curah_hujan': 38.2,
      });
  void recordLatest() => emit(
    Map.unmodifiable({...state, 'ketinggian_air': 126.5, 'curah_hujan': 38.2}),
  );
}

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);
  void toggle() =>
      emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
}
