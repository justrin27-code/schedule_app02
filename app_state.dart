import 'package:flutter/material.dart';
import 'dart:ui';
import 'core/constants/groups_seed.dart';
import 'core/constants/rooms.dart';
import 'core/constants/roles.dart';
import 'features/shared/domain/app_notification.dart';
import 'features/shared/domain/lesson.dart';

class TeacherAction {
  final String id;
  final DateTime createdAt;
  final String teacherId;
  final String roomId;
  final int day;
  final int pair;
  final String? groupId;
  final String? subject;
  final String message;
  ActionStatus status;

  TeacherAction({
    required this.id,
    required this.createdAt,
    required this.teacherId,
    required this.roomId,
    required this.day,
    required this.pair,
    required this.message,
    this.groupId,
    this.subject,
    this.status = ActionStatus.pending,
  });
}

class RoomStatus {
  final String roomId;
  final int day;
  final int pair;
  final bool isBusy;
  final OccupancySource? source;
  final String? teacherId;
  final String? groupId;
  final String? subject;

  RoomStatus({
    required this.roomId,
    required this.day,
    required this.pair,
    required this.isBusy,
    this.source,
    this.teacherId,
    this.groupId,
    this.subject,
  });
}

class AppState extends ChangeNotifier {
  String? currentTeacherId;
  String? currentTeacherName;

  void loginAsTeacher(String id, String name) {
    currentTeacherId = id;
    currentTeacherName = name;
    notifyListeners();
  }
  final List<Group> groups = List<Group>.from(kSeedGroups);
  final List<Room> rooms = List<Room>.from(kRooms);
  final List<Lesson> dispatcherLessons = [];
  final List<TeacherAction> teacherActions = [];
  final List<AppNotification> notifications = [];

  // Настройки темы и языка
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('ru');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Теперь эта функция просто меняет язык и больше ничего лишнего
  void setLanguage(String langCode) {
    _locale = Locale(langCode);
    notifyListeners();
  }

  Group? getGroupById(String id) {
    try {
      return groups.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  void addGroup(Group g) {
    groups.add(g);
    notifyListeners();
  }

  void updateGroup(
      String id, {
        String? name,
        int? course,
        int? studentCount,
      }) {
    final i = groups.indexWhere((g) => g.id == id);
    if (i == -1) return;

    groups[i] = groups[i].copyWith(
      name: name,
      course: course,
      studentCount: studentCount,
    );
    notifyListeners();
  }

  void deleteGroup(String id) {
    groups.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  RoomStatus getRoomStatus({
    required String roomId,
    required int day,
    required int pair,
  }) {
    final lesson = dispatcherLessons.where((l) {
      return l.roomId == roomId && l.day == day && l.pair == pair;
    });

    if (lesson.isNotEmpty) {
      final l = lesson.first;
      return RoomStatus(
        roomId: roomId,
        day: day,
        pair: pair,
        isBusy: true,
        source: OccupancySource.dispatcher,
        teacherId: l.teacherId,
        groupId: l.groupId,
        subject: l.subject,
      );
    }

    final act = teacherActions.where((a) {
      return a.roomId == roomId && a.day == day && a.pair == pair;
    });

    if (act.isNotEmpty) {
      return RoomStatus(
        roomId: roomId,
        day: day,
        pair: pair,
        isBusy: true,
        source: OccupancySource.teacher,
      );
    }

    return RoomStatus(
      roomId: roomId,
      day: day,
      pair: pair,
      isBusy: false,
    );
  }

  Color getRoomColor({
    required String roomId,
    required int day,
    required int pair,
  }) {
    final todayLessons = dispatcherLessons.where((l) {
      return l.roomId == roomId && l.day == day;
    }).toList();

    if (todayLessons.length == 5) {
      return Colors.red;
    }

    final currentLesson = dispatcherLessons.where((l) {
      return l.roomId == roomId && l.day == day && l.pair == pair;
    });

    if (currentLesson.isNotEmpty) {
      return Colors.grey;
    }

    final teacherRequest = teacherActions.where((a) {
      return a.roomId == roomId && a.day == day && a.pair == pair;
    });

    if (teacherRequest.isNotEmpty) {
      return Colors.yellow;
    }

    if (todayLessons.isNotEmpty) {
      return Colors.blue;
    }

    return Colors.green;
  }

  Map<String, String?> getRoomLiveInfo({
    required String roomId,
    required int day,
    required int pair,
  }) {
    final today = dispatcherLessons.where((l) {
      return l.roomId == roomId && l.day == day;
    }).toList();

    if (today.isEmpty) {
      return {
        "now": "FREE",
        "nowTime": null,
        "next": null,
        "nextTime": null,
      };
    }

    today.sort((a, b) => a.pair.compareTo(b.pair));

    if (today.length == 5) {
      final current = today.where((l) => l.pair == pair).toList();
      final next = today.where((l) => l.pair > pair).toList();

      return {
        "now": current.isNotEmpty ? current.first.subject : "FULL DAY",
        "nowTime": current.isNotEmpty ? current.first.pair.toString() : null,
        "next": next.isNotEmpty ? next.first.subject : null,
        "nextTime": next.isNotEmpty ? next.first.pair.toString() : null,
      };
    }

    final current = today.where((l) => l.pair == pair).toList();
    if (current.isNotEmpty) {
      final next = today.where((l) => l.pair > pair).toList();

      return {
        "now": current.first.subject,
        "nowTime": current.first.pair.toString(),
        "next": next.isNotEmpty ? next.first.subject : null,
        "nextTime": next.isNotEmpty ? next.first.pair.toString() : null,
      };
    }

    final next = today.where((l) => l.pair > pair).toList();
    if (next.isNotEmpty) {
      return {
        "now": "FREE",
        "nowTime": null,
        "next": next.first.subject,
        "nextTime": next.first.pair.toString(),
      };
    }

    return {
      "now": "FREE",
      "nowTime": null,
      "next": null,
      "nextTime": null,
    };
  }

  void setDispatcherLesson(Lesson lesson) {
    dispatcherLessons.removeWhere((l) {
      return l.roomId == lesson.roomId &&
          l.day == lesson.day &&
          l.pair == lesson.pair;
    });

    dispatcherLessons.add(lesson);

    addNotification(
      "New lesson",
      "${lesson.subject} • Room ${lesson.roomId}",
    );

    notifyListeners();
  }

  void clearDispatcherLesson({
    required String roomId,
    required int day,
    required int pair,
  }) {
    dispatcherLessons.removeWhere((l) {
      return l.roomId == roomId && l.day == day && l.pair == pair;
    });

    notifyListeners();
  }

  void addTeacherAction(TeacherAction action) {
    teacherActions.removeWhere((a) {
      return a.roomId == action.roomId &&
          a.day == action.day &&
          a.pair == action.pair;
    });

    teacherActions.add(action);
    notifyListeners();
  }

  void acceptTeacherAction(String id, bool accepted) {
    final i = teacherActions.indexWhere((a) => a.id == id);
    if (i == -1) return;

    teacherActions[i].status =
    accepted ? ActionStatus.accepted : ActionStatus.rejected;

    notifyListeners();
  }

  void approveActionAndAssign(String id) {
    final i = teacherActions.indexWhere((a) => a.id == id);
    if (i == -1) return;

    final a = teacherActions[i];

    final lesson = Lesson(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      day: a.day,
      pair: a.pair,
      groupId: a.groupId ?? groups.first.id,
      teacherId: a.teacherId,
      roomId: a.roomId,
      subject: a.subject ?? "Replacement",
    );

    setDispatcherLesson(lesson);
    teacherActions[i].status = ActionStatus.accepted;

    notifyListeners();
  }

  void removeTeacherAction(String id) {
    teacherActions.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void addNotification(String title, String message) {
    notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: message,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final i = notifications.indexWhere((n) => n.id == id);
    if (i == -1) return;

    notifications[i].read = true;
    notifyListeners();
  }

  int get unreadNotifications {
    return notifications.where((n) => !n.read).length;
  }

  String translate(String key) {
    const Map<String, Map<String, String>> dictionary = {
      'ru': {
        'profile_title': 'Профиль и настройки',
        'security': 'Безопасность',
        'language': 'Язык приложения',
        'dark_mode': 'Темная тема',
        'logout': 'Выйти из аккаунта',
      },
      'kz': {
        'profile_title': 'Профиль және баптаулар',
        'security': 'Қауіпсіздік',
        'language': 'Қолданба тілі',
        'dark_mode': 'Қараңғы тақырып',
        'logout': 'Жүйеден шығу',
      },
      'en': {
        'profile_title': 'Profile & Settings',
        'security': 'Security',
        'language': 'App Language',
        'dark_mode': 'Dark Mode',
        'logout': 'Log Out',
      }
    };

    final currentLang = _locale.languageCode;
    return dictionary[currentLang]?[key] ?? key;
  }
}