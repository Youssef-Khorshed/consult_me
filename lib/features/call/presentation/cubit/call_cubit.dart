import 'dart:async';
import 'dart:developer';

import 'package:consult_me/core/navigation/navigation_service.dart';
import 'package:consult_me/features/call/data/datasources/call_remote_datasource.dart';
import 'package:consult_me/features/call/data/models/call_model.dart';
import 'package:consult_me/features/call/data/models/my_call_model.dart';
import 'package:consult_me/features/call/presentation/pages/video.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/Network/local/secure_storage.dart';
import '../../../../core/notifications/notification_file.dart';
import 'call_state.dart';

class CallCubit extends Cubit<CallState> {
  CallRemoteDataSource callRemoteDataSourc;

  CallCubit({required this.callRemoteDataSourc}) : super(CallInitial());

  Future<void> startCall({
    required int targetUserId,
    required int durationInMinutes,
    required String doctorImage,
  }) async {
    emit(StartCallLoading());
    try {
      final res = await callRemoteDataSourc.startCall(
        targetUserId: targetUserId,
        durationInMinutes: durationInMinutes,
      );
      res.fold(
        (e) {
          emit(CallFailure(e.toString()));
        },
        (ifRight) async {
          getAllCalls(
            ifRight,
            doctorImage: doctorImage,
            doctorId:
                await SharedPreferencesService.readId(
                  SharedPreferencesService.doctorId,
                ) ??
                0,
            patientId: targetUserId,

            endedAt: DateTime.now().add(Duration(minutes: durationInMinutes)),
          );
        },
      );
    } catch (e) {
      emit(CallFailure(e.toString()));
    }
  }

  Future<void> endCall({required int id}) async {
    emit(EndCallLoading());
    try {
      final res = await callRemoteDataSourc.endCall(id: id);
      res.fold(
        (e) {
          emit(CallFailure(e.toString()));
        },
        (ifRight) {
          emit(EndCallSuccess());
        },
      );
    } catch (e) {
      emit(CallFailure(e.toString()));
    }
  }

  Future<void> getAllCalls(
    CallModel call, {
    required int doctorId,
    required int patientId,
    required DateTime endedAt,
        required String doctorImage,
  }) async {
    emit(GetAllMyCallsLoading());
    try {
      final res = await callRemoteDataSourc.getmyCalls();
      res.fold(
        (e) {
          emit(CallFailure(e.toString()));
        },
        (ifRight) async {
          final res = await callRemoteDataSourc.getPatientDeviceToken(
            id: ifRight.last.patientId!,
          );
          res.fold(
            (e) {
              emit(CallFailure(e.toString()));
            },
            (deviceToken) {
              log(
                "Call Data ${call.toCallModel(doctorImage: doctorImage,patientId: patientId, endedAt: endedAt, doctorId: doctorId).toJson()}",
              );
              NotificationService.instance().sendPushNotification(
                deviceToken: deviceToken,
                title: 'Incoming Call',
                body: 'You have a new call.',
                data: call.toCallModel(
                  patientId: patientId,
                  doctorImage: doctorImage,
                  endedAt: endedAt,
                  doctorId: doctorId,
                ),
              );

              NavigationService.push(
                Video(
                  call: call.toCallModel(
                    patientId: patientId,
                    endedAt: endedAt,
                    doctorImage: doctorImage,
                    doctorId: doctorId,
                  ),
                ),
              );
              emit(GetAllMyCallsSuccess(calls: ifRight));
            },
          );
        },
      );
    } catch (e) {
      emit(CallFailure(e.toString()));
    }
  }

  Future<void> getAllCallForPatient() async {
    emit(GetAllMyCallsLoading());
    try {
      final res = await callRemoteDataSourc.getmyCalls();
      res.fold(
        (e) {
          emit(CallFailure(e.toString()));
        },
        (ifRight) async {
          Timer(Duration(seconds: 1), () {
            emit(GetAllMyCallsSuccess(calls: ifRight));
          });
        },
      );
    } catch (e) {
      emit(CallFailure(e.toString()));
    }
  }
}
