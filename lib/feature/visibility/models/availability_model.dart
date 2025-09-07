class AvailabilityModel {
  final int availabilityId;
  final String startDate;
  final String endDate;
  final List<WeeklyAvailability> weeklyAvailability;
  final int totalSlots;

  AvailabilityModel({
    required this.availabilityId,
    required this.startDate,
    required this.endDate,
    required this.weeklyAvailability,
    required this.totalSlots,
  });

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) => AvailabilityModel(
        availabilityId: json["availabilityId"] ?? 0,
        startDate: json["startDate"] ?? "",
        endDate: json["endDate"] ?? "",
        weeklyAvailability: List<WeeklyAvailability>.from((json["weeklyAvailability"] ?? []).map((x) => WeeklyAvailability.fromJson(x))),
        totalSlots: json["totalSlots"] ?? 0,
      );
}

class WeeklyAvailability {
  final String day;
  final String startTime;
  final String endTime;
  final int consultationDurationMinutes;
  final double consultationPrice;
  final List<String> sessionTypes;

  WeeklyAvailability({
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.consultationDurationMinutes,
    required this.consultationPrice,
    required this.sessionTypes,
  });

  factory WeeklyAvailability.fromJson(Map<String, dynamic> json) => WeeklyAvailability(
        day: json["day"] ?? "",
        startTime: json["startTime"] ?? "",
        endTime: json["endTime"] ?? "",
        consultationDurationMinutes: json["consultationDurationMinutes"] ?? 0,
        consultationPrice: json["consultationPrice"]?.toDouble() ?? 0.0,
        sessionTypes: List<String>.from(json["sessionTypes"]?.cast<String>() ?? []),
      );
}