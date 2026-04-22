class TeacherModel {
  final String id;
  final String name;
  final int totalHours;
  final int assignedHours;
  final List<String> departments;
  final List<String> groupIds;

  TeacherModel({
    required this.id,
    required this.name,
    required this.totalHours,
    required this.assignedHours,
    required this.departments,
    required this.groupIds,
  });

  int get remainingHours => totalHours - assignedHours;

  factory TeacherModel.fromMap(Map<String, dynamic> map, String docId) {
    return TeacherModel(
      id: docId,
      name: map['name'] ?? '',
      totalHours: (map['totalHours'] ?? 0) as int,
      assignedHours: (map['assignedHours'] ?? 0) as int,
      departments: List<String>.from(map['departments'] ?? const []),
      groupIds: List<String>.from(map['groupIds'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'totalHours': totalHours,
      'assignedHours': assignedHours,
      'departments': departments,
      'groupIds': groupIds,
    };
  }
}

class GroupModel {
  final String id;
  final String name;
  final String department;
  final String language;
  final int shift;

  GroupModel({
    required this.id,
    required this.name,
    required this.department,
    required this.language,
    required this.shift,
  });

  factory GroupModel.fromMap(Map<String, dynamic> map, String docId) {
    return GroupModel(
      id: docId,
      name: map['name'] ?? '',
      department: map['department'] ?? '',
      language: map['language'] ?? 'kz',
      shift: (map['shift'] ?? 1) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'department': department,
      'language': language,
      'shift': shift,
    };
  }
}

class RoomModel {
  final String id;
  final String name;
  final String type;

  RoomModel({
    required this.id,
    required this.name,
    required this.type,
  });

  factory RoomModel.fromMap(Map<String, dynamic> map, String docId) {
    return RoomModel(
      id: docId,
      name: map['name'] ?? '',
      type: map['type'] ?? 'regular',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
    };
  }
}

class ScheduleEntryModel {
  final String id;
  final String groupId;
  final String groupName;
  final String teacherId;
  final String teacherName;
  final String subject;
  final String roomId;
  final String roomName;
  final int dayOfWeek;
  final int pairNumber;
  final int weekNumber;
  final int shift;

  ScheduleEntryModel({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.teacherId,
    required this.teacherName,
    required this.subject,
    required this.roomId,
    required this.roomName,
    required this.dayOfWeek,
    required this.pairNumber,
    required this.weekNumber,
    required this.shift,
  });

  factory ScheduleEntryModel.fromMap(Map<String, dynamic> map, String docId) {
    return ScheduleEntryModel(
      id: docId,
      groupId: map['groupId'] ?? '',
      groupName: map['groupName'] ?? '',
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      subject: map['subject'] ?? '',
      roomId: map['roomId'] ?? '',
      roomName: map['roomName'] ?? '',
      dayOfWeek: (map['dayOfWeek'] ?? 1) as int,
      pairNumber: (map['pairNumber'] ?? 1) as int,
      weekNumber: (map['weekNumber'] ?? 1) as int,
      shift: (map['shift'] ?? 1) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'groupName': groupName,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'subject': subject,
      'roomId': roomId,
      'roomName': roomName,
      'dayOfWeek': dayOfWeek,
      'pairNumber': pairNumber,
      'weekNumber': weekNumber,
      'shift': shift,
    };
  }
}