/// Practical Lab Group / Section Model
class LabGroupModel {
  final String groupId;
  final String courseId;
  final String courseCode;
  final String courseTitle;
  final String sectionNumber;
  final String labRoomName;
  final String dayOfWeek;
  final String timeSlot;
  final int totalStudents;
  final int totalExperiments;
  final int completedExperiments;

  const LabGroupModel({
    required this.groupId,
    required this.courseId,
    required this.courseCode,
    required this.courseTitle,
    required this.sectionNumber,
    required this.labRoomName,
    required this.dayOfWeek,
    required this.timeSlot,
    required this.totalStudents,
    this.totalExperiments = 12,
    this.completedExperiments = 0,
  });

  double get progressPercentage {
    if (totalExperiments == 0) return 0.0;
    return (completedExperiments / totalExperiments) * 100.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'course_id': courseId,
      'course_code': courseCode,
      'course_title': courseTitle,
      'section_number': sectionNumber,
      'lab_room_name': labRoomName,
      'day_of_week': dayOfWeek,
      'time_slot': timeSlot,
      'total_students': totalStudents,
      'total_experiments': totalExperiments,
      'completed_experiments': completedExperiments,
    };
  }

  factory LabGroupModel.fromJson(Map<String, dynamic> json) {
    return LabGroupModel(
      groupId: json['group_id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '01',
      labRoomName: json['lab_room_name'] as String? ?? 'معمل الحاسوب 1',
      dayOfWeek: json['day_of_week'] as String? ?? 'الأحد',
      timeSlot: json['time_slot'] as String? ?? '08:00 - 10:00 ص',
      totalStudents: json['total_students'] as int? ?? 0,
      totalExperiments: json['total_experiments'] as int? ?? 12,
      completedExperiments: json['completed_experiments'] as int? ?? 0,
    );
  }
}
