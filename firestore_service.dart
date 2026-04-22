import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get teachersRef => _db.collection('teachers');
  CollectionReference<Map<String, dynamic>> get groupsRef => _db.collection('groups');
  CollectionReference<Map<String, dynamic>> get roomsRef => _db.collection('rooms');
  CollectionReference<Map<String, dynamic>> get scheduleRef => _db.collection('schedule');
  DocumentReference<Map<String, dynamic>> get settingsRef => _db.collection('settings').doc('semester');

  // ИСПРАВЛЕНО: Правильная ссылка на коллекцию заявок (вместо null)
  CollectionReference<Map<String, dynamic>> get requestsRef => _db.collection('requests');

  // НОВОЕ: Сохраняем дату начала семестра
  Future<void> saveSemesterSettings({
    required int totalWeeks,
    required int theoryWeeks,
    required List<DateTime> holidays,
    required DateTime startDate,
  }) async {
    await settingsRef.set({
      'totalWeeks': totalWeeks,
      'theoryWeeks': theoryWeeks,
      'practiceWeeks': totalWeeks - theoryWeeks,
      'startDate': startDate.toIso8601String(),
      'holidays': holidays.map((d) => d.toIso8601String()).toList(),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchSemesterSettings() {
    return settingsRef.snapshots();
  }

  Stream<List<TeacherModel>> watchTeachers() {
    return teachersRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => TeacherModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<GroupModel>> watchGroups() {
    return groupsRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => GroupModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<RoomModel>> watchRooms() {
    return roomsRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => RoomModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<ScheduleEntryModel>> watchSchedule() {
    return scheduleRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => ScheduleEntryModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) {
        if (a.shift != b.shift) return a.shift.compareTo(b.shift);
        if (a.weekNumber != b.weekNumber) return a.weekNumber.compareTo(b.weekNumber);
        if (a.dayOfWeek != b.dayOfWeek) return a.dayOfWeek.compareTo(b.dayOfWeek);
        return a.pairNumber.compareTo(b.pairNumber);
      });
      return list;
    });
  }

  Future<void> addTeacher({required String name, required int totalHours, required List<String> departments, required List<String> groupIds}) async {
    final doc = teachersRef.doc();
    final teacher = TeacherModel(id: doc.id, name: name, totalHours: totalHours, assignedHours: 0, departments: departments, groupIds: groupIds);
    await doc.set(teacher.toMap());
  }

  Future<void> updateTeacher({required String teacherId, required String name, required int totalHours, required int assignedHours, required List<String> departments, required List<String> groupIds}) async {
    await teachersRef.doc(teacherId).update({'name': name, 'totalHours': totalHours, 'assignedHours': assignedHours, 'departments': departments, 'groupIds': groupIds});
  }

  Future<void> deleteTeacher(String teacherId) async {
    await teachersRef.doc(teacherId).delete();
  }

  Future<void> addGroup({required String name, required String department, required String language, required int shift}) async {
    final doc = groupsRef.doc();
    final group = GroupModel(id: doc.id, name: name, department: department, language: language, shift: shift);
    await doc.set(group.toMap());
  }

  Future<void> updateGroup({required String groupId, required String name, required String department, required String language, required int shift}) async {
    await groupsRef.doc(groupId).update({'name': name, 'department': department, 'language': language, 'shift': shift});
  }

  Future<void> deleteGroup(String groupId) async {
    await groupsRef.doc(groupId).delete();
  }

  bool _isPhysicalEducationSubject(String subject) {
    final s = subject.toLowerCase();
    return s.contains('физ') || s.contains('дене') || s.contains('спорт');
  }

  bool _isLabSubject(String subject) {
    final s = subject.toLowerCase();
    return s.contains('web') || s.contains('бағдар') || s.contains('программ') ||
        s.contains('database') || s.contains('деректер') || s.contains('photoshop') ||
        s.contains('3d') || s.contains('autocad') || s.contains('граф');
  }

  List<String> _subjectsForDepartment(String department, String language, bool isPractice) {
    final isRu = language == 'ru';
    if (isPractice) {
      return isRu
          ? ['Производственная практика', 'Учебная практика', 'Лабораторный практикум']
          : ['Өндірістік практика', 'Оқу практикасы', 'Зертханалық практикум'];
    }
    switch (department) {
      case 'ПВТ': return isRu ? ['Программирование', 'Базы данных', 'Web-разработка', 'Алгоритмы', 'Компьютерные сети', 'Операционные системы', 'Физическая культура'] : ['Бағдарламалау', 'Деректер базасы', 'Web әзірлеу', 'Алгоритмдер', 'Компьютерлік желілер', 'Операциялық жүйелер', 'Дене шынықтыру'];
      case 'АСП': return isRu ? ['Архитектурное проектирование', 'Черчение', 'Строительные материалы', 'AutoCAD', 'Инженерная графика', 'Физическая культура'] : ['Сәулеттік жобалау', 'Сызу', 'Құрылыс материалдары', 'AutoCAD', 'Инженерлік графика', 'Дене шынықтыру'];
      case 'ГМД': return isRu ? ['Графический дизайн', '3D моделирование', 'Композиция', 'Цифровая графика', 'Photoshop', 'Физическая культура'] : ['Графикалық дизайн', '3D модельдеу', 'Композиция', 'Сандық графика', 'Photoshop', 'Дене шынықтыру'];
      case 'ЭМО': return isRu ? ['Электрооборудование', 'Схемотехника', 'Электромонтаж', 'Безопасность труда', 'Физическая культура'] : ['Электр жабдықтары', 'Схемотехника', 'Электр монтажы', 'Еңбек қауіпсіздігі', 'Дене шынықтыру'];
      case 'ДЗО': return isRu ? ['Делопроизводство', 'Документооборот', 'Офисные технологии', 'Архивное дело', 'Физическая культура'] : ['Іс жүргізу', 'Құжат айналымы', 'Кеңсе технологиялары', 'Мұрағат ісі', 'Дене шынықтыру'];
      case 'ДПИ': return isRu ? ['Декоративное искусство', 'Рисунок', 'Композиция', 'Материаловедение', 'Физическая культура'] : ['Сәндік өнер', 'Сурет', 'Композиция', 'Материалтану', 'Дене шынықтыру'];
      default: return isRu ? ['Основной предмет', 'Практика', 'Физическая культура'] : ['Негізгі пән', 'Практика', 'Дене шынықтыру'];
    }
  }

  int _countGroupLessonsForDay(List<ScheduleEntryModel> entries, String groupId, int day) {
    return entries.where((e) => e.groupId == groupId && e.dayOfWeek == day).length;
  }

  int _countTeacherLessonsForDay(List<ScheduleEntryModel> entries, String teacherId, int day) {
    return entries.where((e) => e.teacherId == teacherId && e.dayOfWeek == day).length;
  }

  bool _hasTeacherLessonAtPair(List<ScheduleEntryModel> entries, String teacherId, int day, int pair) {
    return entries.any((e) => e.teacherId == teacherId && e.dayOfWeek == day && e.pairNumber == pair);
  }

  bool _hasGroupLessonAtPair(List<ScheduleEntryModel> entries, String groupId, int day, int pair) {
    return entries.any((e) => e.groupId == groupId && e.dayOfWeek == day && e.pairNumber == pair);
  }

  bool _hasRoomLessonAtPair(List<ScheduleEntryModel> entries, String roomId, int day, int pair) {
    return entries.any((e) => e.roomId == roomId && e.dayOfWeek == day && e.pairNumber == pair);
  }

  bool _teacherHasAdjacentLesson(List<ScheduleEntryModel> entries, String teacherId, int day, int pair) {
    return entries.any((e) => e.teacherId == teacherId && e.dayOfWeek == day && (e.pairNumber == pair - 1 || e.pairNumber == pair + 1));
  }

  bool _groupHasAdjacentLesson(List<ScheduleEntryModel> entries, String groupId, int day, int pair) {
    return entries.any((e) => e.groupId == groupId && e.dayOfWeek == day && (e.pairNumber == pair - 1 || e.pairNumber == pair + 1));
  }

  int _scoreCandidate({
    required GroupModel group, required TeacherModel teacher, required RoomModel room,
    required String subject, required int day, required int pair, required List<ScheduleEntryModel> currentEntries,
  }) {
    int score = 0;
    final isPe = _isPhysicalEducationSubject(subject);
    final isLab = _isLabSubject(subject);

    if (teacher.groupIds.contains(group.id)) score += 50;
    if (teacher.departments.contains(group.department)) score += 30;

    score -= _countGroupLessonsForDay(currentEntries, group.id, day) * 12;
    score -= _countTeacherLessonsForDay(currentEntries, teacher.id, day) * 10;

    if (_groupHasAdjacentLesson(currentEntries, group.id, day, pair)) score += 8;
    if (_teacherHasAdjacentLesson(currentEntries, teacher.id, day, pair)) score -= 6;
    if (pair == 1 || pair == 2) score += 4;

    if (isPe && room.type == 'gym') score += 40;
    if (!isPe && room.type == 'gym') score -= 1000;
    if (isLab && room.type == 'lab') score += 20;
    if (!isLab && room.type == 'regular') score += 8;
    if (!isPe && room.type == 'regular') score += 5;

    return score;
  }

  Future<String?> checkConflict(ScheduleEntryModel newEntry) async {
    final snapshot = await scheduleRef
        .where('dayOfWeek', isEqualTo: newEntry.dayOfWeek)
        .where('pairNumber', isEqualTo: newEntry.pairNumber)
        .where('weekNumber', isEqualTo: newEntry.weekNumber)
        .where('shift', isEqualTo: newEntry.shift)
        .get();

    for (final doc in snapshot.docs) {
      final existing = ScheduleEntryModel.fromMap(doc.data(), doc.id);
      if (existing.groupId == newEntry.groupId) return 'Бұл топта осы уақытта сабақ бар';
      if (existing.teacherId == newEntry.teacherId) return 'Бұл мұғалім осы уақытта бос емес';
      if (!_isPhysicalEducationSubject(newEntry.subject) && existing.roomId == newEntry.roomId) {
        return 'Бұл аудитория осы уақытта бос емес';
      }
    }
    return null;
  }

  Future<String?> addScheduleEntry(ScheduleEntryModel entry) async {
    final conflict = await checkConflict(entry);
    if (conflict != null) return conflict;

    final teacherDoc = await teachersRef.doc(entry.teacherId).get();
    if (!teacherDoc.exists) return 'Мұғалім табылмады';

    final teacher = TeacherModel.fromMap(teacherDoc.data()!, teacherDoc.id);
    if (teacher.assignedHours + 1 > teacher.totalHours) return 'Мұғалімнің жүктемесі асып кетті';

    await scheduleRef.add(entry.toMap());
    await teachersRef.doc(entry.teacherId).update({'assignedHours': teacher.assignedHours + 1});
    return null;
  }

  Future<void> deleteScheduleEntry(ScheduleEntryModel entry) async {
    await scheduleRef.doc(entry.id).delete();
    final teacherDoc = await teachersRef.doc(entry.teacherId).get();
    if (teacherDoc.exists) {
      final teacher = TeacherModel.fromMap(teacherDoc.data()!, teacherDoc.id);
      await teachersRef.doc(entry.teacherId).update({
        'assignedHours': teacher.assignedHours > 0 ? teacher.assignedHours - 1 : 0,
      });
    }
  }

  Future<String> generateAutomaticSchedule({
    required int weekNumber,
    required int shift,
    int lessonsPerGroup = 5,
  }) async {
    final settingsDoc = await settingsRef.get();
    int theoryWeeks = 12;
    DateTime? startDate;
    List<DateTime> holidays = [];

    if (settingsDoc.exists && settingsDoc.data() != null) {
      final data = settingsDoc.data()!;
      theoryWeeks = data['theoryWeeks'] ?? 12;
      if (data['startDate'] != null) startDate = DateTime.parse(data['startDate']);
      if (data['holidays'] != null) {
        holidays = (data['holidays'] as List).map((s) => DateTime.parse(s)).toList();
      }
    }

    bool isPracticeWeek = weekNumber > theoryWeeks;

    final groupsSnapshot = await groupsRef.where('shift', isEqualTo: shift).get();
    final teachersSnapshot = await teachersRef.get();
    final roomsSnapshot = await roomsRef.get();
    final existingSnapshot = await scheduleRef.where('weekNumber', isEqualTo: weekNumber).where('shift', isEqualTo: shift).get();

    final groups = groupsSnapshot.docs.map((doc) => GroupModel.fromMap(doc.data(), doc.id)).toList();
    final teachers = teachersSnapshot.docs.map((doc) => TeacherModel.fromMap(doc.data(), doc.id)).toList();
    final rooms = roomsSnapshot.docs.map((doc) => RoomModel.fromMap(doc.data(), doc.id)).toList();
    final currentEntries = existingSnapshot.docs.map((doc) => ScheduleEntryModel.fromMap(doc.data(), doc.id)).toList();

    if (groups.isEmpty) return 'Топтар табылмады';
    if (teachers.isEmpty) return 'Мұғалімдер табылмады';
    if (rooms.isEmpty) return 'Аудиториялар табылмады';

    final teacherAssignedHours = <String, int>{
      for (final t in teachers) t.id: t.assignedHours,
    };

    int created = 0;
    int skipped = 0;
    int holidaysSkipped = 0; // Считаем, сколько пар ИИ отменил из-за праздников

    for (final group in groups) {
      final subjects = _subjectsForDepartment(group.department, group.language, isPracticeWeek);
      int generatedForGroup = 0;
      int subjectIndex = 0;

      while (generatedForGroup < lessonsPerGroup) {
        final subject = subjects[subjectIndex % subjects.length];
        subjectIndex++;
        final isPe = _isPhysicalEducationSubject(subject);

        TeacherModel? bestTeacher;
        RoomModel? bestRoom;
        int? bestDay;
        int? bestPair;
        int bestScore = -999999;

        for (int day = 1; day <= 5; day++) {
          // ИСПРАВЛЕНО: УМНЫЙ ПРОПУСК ПРАЗДНИКОВ с учетом Понедельника
          if (startDate != null) {
            DateTime startMonday = startDate.subtract(Duration(days: startDate.weekday - 1));
            int daysToAdd = ((weekNumber - 1) * 7) + (day - 1);
            DateTime currentDate = startMonday.add(Duration(days: daysToAdd));

            bool isHoliday = holidays.any((h) => h.year == currentDate.year && h.month == currentDate.month && h.day == currentDate.day);
            if (isHoliday) {
              holidaysSkipped++;
              continue; // Переходим к следующему дню, сегодня праздник!
            }
          }

          if (_countGroupLessonsForDay(currentEntries, group.id, day) >= 2) continue;

          for (int pair = 1; pair <= 5; pair++) {
            if (_hasGroupLessonAtPair(currentEntries, group.id, day, pair)) continue;

            final eligibleTeachers = teachers.where((teacher) {
              final currentHours = teacherAssignedHours[teacher.id] ?? 0;
              if (!(teacher.departments.contains(group.department) || teacher.groupIds.contains(group.id))) return false;
              if (currentHours >= teacher.totalHours) return false;
              if (_hasTeacherLessonAtPair(currentEntries, teacher.id, day, pair)) return false;
              if (_countTeacherLessonsForDay(currentEntries, teacher.id, day) >= 4) return false;
              return true;
            }).toList();

            for (final teacher in eligibleTeachers) {
              final eligibleRooms = rooms.where((room) {
                if (_hasRoomLessonAtPair(currentEntries, room.id, day, pair)) return false;
                return isPe ? room.type == 'gym' : room.type != 'gym';
              }).toList();

              for (final room in eligibleRooms) {
                final score = _scoreCandidate(
                  group: group, teacher: teacher, room: room, subject: subject,
                  day: day, pair: pair, currentEntries: currentEntries,
                );

                if (score > bestScore) {
                  bestScore = score;
                  bestTeacher = teacher;
                  bestRoom = room;
                  bestDay = day;
                  bestPair = pair;
                }
              }
            }
          }
        }

        if (bestTeacher == null || bestRoom == null || bestDay == null || bestPair == null) {
          skipped++;
          break;
        }

        final entry = ScheduleEntryModel(
          id: '', groupId: group.id, groupName: group.name,
          teacherId: bestTeacher.id, teacherName: bestTeacher.name,
          subject: subject, roomId: bestRoom.id, roomName: bestRoom.name,
          dayOfWeek: bestDay, pairNumber: bestPair, weekNumber: weekNumber, shift: shift,
        );

        await scheduleRef.add(entry.toMap());
        currentEntries.add(entry);
        teacherAssignedHours[bestTeacher.id] = (teacherAssignedHours[bestTeacher.id] ?? 0) + 1;

        generatedForGroup++;
        created++;
      }
    }

    for (final teacher in teachers) {
      await teachersRef.doc(teacher.id).update({
        'assignedHours': teacherAssignedHours[teacher.id] ?? teacher.assignedHours,
      });
    }

    String typeText = isPracticeWeek ? 'ПРАКТИКА' : 'ТЕОРИЯ';
    if (holidaysSkipped > 0) {
      return '$typeText: Создано $created пар. Из-за праздников отменено $holidaysSkipped пар!';
    }
    return '$typeText: Успешно сгенерировано $created пар.';
  }

  // =======================================================================
  // ИСПРАВЛЕНО: Рабочие функции для отправки и удаления заявок
  // =======================================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> watchRequests() {
    return requestsRef.orderBy('timestamp', descending: true).snapshots();
  }

  Future<void> deleteRequest(String id) async {
    await requestsRef.doc(id).delete();
  }

  Future<void> sendTeacherRequest(String teacherId, String teacherName, String text) async {
    await requestsRef.add({
      'teacherId': teacherId,
      'teacherName': teacherName,
      'text': text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}