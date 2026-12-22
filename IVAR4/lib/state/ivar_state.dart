part of 'fit_state.dart';

extension IvarState on FitState {
  Set<String> get completedRoutineIds => _remember('ivarCompleted',
      () => {for (final s in sessions) if (s.routineId != null) s.routineId!});

  LoggedSession? lastWorkingSession(String id) {
    final cache = _remember('ivarLastWork', () => <String, LoggedSession?>{});
    return cache.putIfAbsent(id, () {
      for (final s in sessions.reversed) {
        for (final e in s.exercises) {
          if (e.id == id && e.sets.any((set) => set.counts)) return s;
        }
      }
      return null;
    });
  }

  List<LoggedSession> get recentHomeSessions => _remember('ivarRecent', () {
    final recent = <LoggedSession>[];
    final starts = <DateTime>[];
    for (final s in sessions) {
      final start = s.day;
      if (starts.length == 3 && !start.isAfter(starts.last)) continue;
      var i = 0;
      while (i < starts.length && !start.isAfter(starts[i])) { i++; }
      starts.insert(i, start);
      recent.insert(i, s);
      if (recent.length > 3) { recent.removeLast(); starts.removeLast(); }
    }
    return recent;
  });

  void selectIvarPlan(int index) {
    if (index == ivarPlan || index < 0 || index >= ivarData['plans'].length) return;
    ivarPlan = index;
    persistNow();
    notifyListeners();
  }

  Routine ivarRoutine(int p, int w, int d, {List? custom, String? title, Map? logs}) {
    final day = custom == null ? ivarData['plans'][p][w][d] : [title, custom];
    final group = custom == null ? '${ivarData["catalog"][p][0]} · W${w + 1}' : 'IVAR · My workouts';
    final id = custom == null ? 'ivar-$p-$w-$d' : 'ivar-custom-$p';
    final r = Routine(id, custom == null ? 'W${w + 1} · D${d + 1} · ${day[0]}' : title!, [], group: group);
    for (final (i, row) in (day[1] as List).indexed) {
      final int orig = row[0], n = logs?['${w + 1}.$d.$i']?['swap'] ?? orig;
      final key = ivarIds[n], slot = r.freeSlot(key);
      r.exerciseIds.add(slot);
      final reps = row[2].toString(), timed = reps.endsWith(' sec');
      final range = reps.split('-');
      final int count = row[1];
      r.sets[slot] = count;
      r.plan[slot] = List.generate(
        count,
        (_) => PlannedSet(
          reps: timed ? null : int.tryParse(range.first),
          repsMax: range.length > 1 ? int.tryParse(range.last) : null,
          sec: timed ? int.tryParse(reps.split(' ').first) : null,
        ),
      );
      if (p == 0 || custom != null) {
        final rest = row.length > 7 && row[7] != ''
            ? row[7].toString()
            : n < 135
            ? ivarData['rest'][n].toString()
            : '90 sec';
        final amount = RegExp(
          r'[0-9.]+',
        ).allMatches(rest).map((m) => double.tryParse(m[0]!) ?? 0).fold<double>(0, math.max);
        r.rest[slot] = (amount * (rest.contains('sec') ? 1 : 60)).round();
      }
      if (orig < 135)
        r.alts[slot] = [
          for (final a in {orig, ...ivarData['alt'][orig] as List})
            if (a != n) ivarIds[a],
        ];
      final tag = row.length > 8 ? row[8] : '';
      if (tag == 'A1') r.chained.add(slot);
      final effort = row[6].toString();
      final note = [
        if (tag != '') tag,
        if (row[4] != '' && row[4] != '0') '${row[4]} warm-up sets',
        if (effort != '')
          effort.contains('%')
              ? (orig == n ? '$effort of 1RM' : 'Alternative load')
              : 'RPE ${row[5] == "" ? "" : "${row[5]} → "}$effort',
        if (row[3] != 0) ivarData['tech'][row[3]],
        if (reps == 'as needed') 'As needed',
      ].join(' · ');
      if (note.isNotEmpty) r.exerciseNotes[slot] = note;
    }
    return r;
  }

  Routine useIvar(Routine r) {
    final found = routineById(r.id);
    if (found != null) return found;
    routines.add(r);
    persistNow();
    notifyListeners();
    return r;
  }

  void importIvar(Map data) {
    if (ivarImported || data.isEmpty) return;
    final history = <LoggedSession>[],
        added = <Routine>[],
        foodsIn = <FoodEntry>[],
        waterIn = <WaterSip>[],
        weights = <BodyweightEntry>[];
    final custom = data['routines'] as List? ?? [];
    for (int p = 0; p < 7 + custom.length; p++) {
      final log = data[p == 0 ? 'log' : 'plan$p.log'] as Map? ?? {};
      final c = p >= 7 ? custom[p - 7] : null;
      final List weeks = c == null ? ivarData['plans'][p] : c['sessions'];
      if (c != null) added.add(ivarRoutine(p, 0, 0, custom: c['items'], title: c['name']));
      for (final (w, week) in weeks.indexed) {
        for (int d = 0; d < (c == null ? week.length : 1); d++) {
          final List items = c == null ? week[d][1] : week;
          final byDay = <String, Map<int, LoggedExercise>>{}, at = <String, DateTime>{};
          for (final (i, row) in items.indexed) {
            final l = log['${w + 1}.$d.$i'];
            if (l == null) continue;
            final index = l['swap'] ?? row[0];
            final legacyId = 'ivar$index';
            final ex = illustratedIds.containsKey(legacyId)
                ? kExercises.firstWhere((e) => e.id == legacyId)
                : exerciseById(ivarIds[index]);
            if (ex == null) continue;
            final timed = row[2].toString().endsWith(' sec');
            for (final s in (l['sets'] as List).take(row[1])) {
              if (s == null || s['done'] != true || s['at'] is! int || s['at'] <= 0) continue;
              final date = DateTime.fromMillisecondsSinceEpoch(s['at']);
              final key = '${date.year}-${date.month}-${date.day}';
              if (at[key] == null || at[key]!.isBefore(date)) at[key] = date;
              final e = (byDay[key] ??= {})[i] ??= LoggedExercise(ex.id, ex.name, ex.primary, []);
              final reps = int.tryParse('${s["reps"]}') ?? 0;
              e.sets.add(
                LoggedSet(
                  timed ? 0 : reps,
                  double.tryParse('${s["kg"]}') ?? 0,
                  sec: timed ? reps : null,
                  rpe: double.tryParse('${s["rpe"]}'),
                ),
              );
            }
          }
          final rid = c == null ? 'ivar-$p-$w-$d' : 'ivar-custom-$p';
          for (final key in byDay.keys) {
            history.add(
              LoggedSession(
                at[key]!,
                0,
                byDay[key]!.values.toList(),
                routineId: rid,
                name: c == null ? week[d][0] : c['name'],
              ),
            );
          }
        }
      }
    }
    for (final k in data.keys.where((k) => k.toString().startsWith('daily.'))) {
      final day = DateTime.utc(1970).add(Duration(days: int.parse(k.split('.')[1])));
      final when = DateTime(day.year, day.month, day.day, 12), v = data[k];
      if ((v['water'] ?? 0) > 0) waterIn.add(WaterSip(when, v['water']));
      if (v['kg'] != null)
        weights.add(BodyweightEntry(when, (v['kg'] as num).toDouble(), note: v['note'] ?? ''));
      for (final f in v['foods'] ?? []) {
        final a = (f['values'] as List).cast<num>();
        foodsIn.add(
          FoodEntry(
            id: 'ivar${foodsIn.length}',
            at: when,
            meal: Meal(f['slot'] == 'Snack' ? 'snacks' : f['slot'].toLowerCase()),
            name: f['name'],
            grams: (f['qty'] as num).toDouble(),
            liquid: f['unit'] == 'ml',
            per: Macros(
              kcal: a[0].toDouble(),
              protein: a[1].toDouble(),
              carbs: a[2].toDouble(),
              fat: a[3].toDouble(),
            ),
          ),
        );
      }
    }
    final seen = sessions.map((s) => FitState._sessionKey(s)).toSet();
    sessions.addAll(history.where((s) => seen.add(FitState._sessionKey(s))));
    sessions.sort((a, b) => a.date.compareTo(b.date));
    routines.addAll(added.where((r) => routineById(r.id) == null).toList());
    foodLog.addAll(foodsIn);
    waterLog.addAll(waterIn);
    _dropCaches();
    bodyweight.addAll(weights);
    bodyweight.sort((a, b) => a.date.compareTo(b.date));
    if (data['name'] is String) profile.name = data['name'];
    units = data['unit'] == 'lb' ? 'lb' : 'kg';
    if (data['plan'] is int && data['plan'] >= 0 && data['plan'] < 7) ivarPlan = data['plan'];
    ivarImported = true;
    persistNow();
    _refreshWidgets();
    notifyListeners();
  }
}
