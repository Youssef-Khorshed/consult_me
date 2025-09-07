import 'dart:developer';

class MyCallModel {
  final int? id;
  final int? doctorId;
  final int? patientId;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? channelName;
  final String? agoraToken;
  final int? durationInMinutes;
  final String? doctorImage;
  MyCallModel({
    this.id,
    this.doctorId,
    this.patientId,
    this.startedAt,
    this.endedAt,
    this.channelName,
    this.agoraToken,
    this.durationInMinutes,
    this.doctorImage,
  });

  factory MyCallModel.fromJson(Map<String, dynamic> json) {
    return MyCallModel(
      id: _toInt(json['id']),
      doctorId: _toInt(json['doctorId']),
      patientId: _toInt(json['patientId']),
      startedAt: json['startedAt'] != null ? DateTime.tryParse(json['startedAt']!) : null,
      endedAt: json['endedAt'] != null ? DateTime.tryParse(json['endedAt']!) : null,
      channelName: json['channelName'] as String,
      agoraToken: json['agoraToken'] as String,
      durationInMinutes: _toInt(json['durationInMinutes']),
      doctorImage: json['doctorImage']??"",
    );
  }

  // ✅ Helper to safely convert dynamic to int?
  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  factory MyCallModel.empty() {
    return MyCallModel(
      id: 0,
      doctorId: 0,
      patientId: 0,
      startedAt: DateTime.now(),
      endedAt: DateTime.now().add(const Duration(hours: 1)),
      channelName: "ChannelName",
      agoraToken: "c74d620ba147479ea30543c30b9dc1c6",
      durationInMinutes: 2,
      doctorImage: ""
    );
  }


  MyCallModel copyWithNewAgoraToken(String newAgoraToken) {
    log("newAgoraToken $newAgoraToken");
    return MyCallModel(
      id: id,
      doctorId: doctorId,
      patientId: patientId,
      startedAt: startedAt,
      endedAt: endedAt,
      channelName: channelName,
      agoraToken: newAgoraToken,
      durationInMinutes: durationInMinutes,
      doctorImage: doctorImage
    );
  }

  @override
  String toString() {
    return "MyCallModel(id: $id, doctorId: $doctorId, patientId: $patientId, startedAt: $startedAt, endedAt: $endedAt, channelName: $channelName, agoraToken: $agoraToken, durationInMinutes: $durationInMinutes , doctorImage: $doctorImage )";
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id?.toString(),
      'doctorId': doctorId?.toString(),
      'patientId': patientId?.toString(),
      'startedAt': startedAt?.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'channelName': channelName,
      'agoraToken': agoraToken,
      'doctorImage': doctorImage,
      'durationInMinutes': durationInMinutes?.toString(),
    };
  }
}