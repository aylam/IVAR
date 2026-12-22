import 'package:flutter/material.dart';
import '../state/fit_state.dart';
import '../models/live_session.dart';
import '../models/workout.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/body_map.dart';
import '../catalog/ivar.dart';

Routine nextIvar() {
  final p = fit.ivarPlan;
  final completed = fit.completedRoutineIds;
  final List weeks = ivarData['plans'][p];
  for (final (w, week) in weeks.indexed) {
    for (int d = 0; d < week.length; d++) {
      final id = 'ivar-$p-$w-$d';
      if (!completed.contains(id)) return fit.routineById(id) ?? fit.ivarRoutine(p, w, d);
    }
  }
  return fit.routineById('ivar-$p-0-0') ?? fit.ivarRoutine(p, 0, 0);
}

class FocusCard extends StatelessWidget {
  final Routine? routine;
  const FocusCard({super.key, this.routine});
  @override
  Widget build(BuildContext context) {
    final gc = context.gc, r = routine ?? nextIvar();
    final muscles = fit.routineSlots(r).map((s) => s.ex.primary).toSet();
    final completed = fit.completedRoutineIds.contains(r.id);
    final parked = fit.sessionParked;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            completed ? 'PLAN COMPLETE' : 'TODAY’S FOCUS   /   ${ivarData["catalog"][fit.ivarPlan][0]}',
            style: AppTheme.f(11, color: gc.ember, weight: FontWeight.w800, letterSpacing: 1.25),
          ),
          const SizedBox(height: 6),
          Text(
            completed ? 'All weeks logged' : r.name,
            style: AppTheme.f(22, color: gc.text, weight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            completed
                ? 'Choose another plan or repeat a workout from the plan above.'
                : muscles.map((s) => s[0].toUpperCase() + s.substring(1)).join(' · '),
            style: AppTheme.f(13, color: gc.textSecondary),
          ),
          if (!completed || parked) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: gc.ember,
                foregroundColor: gc.onEmber,
                minimumSize: const Size(0, 48),
              ),
              onPressed: () {
                if (parked) {
                  fit.resumeSession();
                } else {
                  fit.startRoutine(fit.useIvar(r));
                }
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(parked ? 'Resume current workout' : 'Start workout'),
            ),
          ],
          if (parked) dropButton(context),
        ],
      ),
    );
  }
}

Widget dropButton(BuildContext context) => TextButton(
  onPressed: () async {
    final active = fit.session;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Drop workout?'),
        content: const Text(
          'Discard this unfinished session and stop its timers? Your saved workouts and plan will stay.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep workout')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Drop workout')),
        ],
      ),
    );
    if (yes == true && active != null && identical(active, fit.session) && !active.complete)
      fit.discardSession();
  },
  child: Text('Drop workout', style: TextStyle(color: context.gc.danger)),
);

String setText(int reps, double kg, int? sec) => sec != null && sec > 0
    ? '${sec}s'
    : kg > 0
    ? '${fit.weightLabel(kg)} × $reps'
    : '$reps reps';

String adviceFor(SessionExercise ex, List<LoggedSet> prev) {
  final session = fit.session!;
  final r = fit.routineById(session.routineId ?? '');
  final slot = ex.routineSlot;
  final plan = r?.plan[slot]?.where((s) => s.kind != SetKind.warmup).toList();
  final note = r?.exerciseNotes[slot] ?? '';
  final count = ex.sets.where((s) => s.counts).length;
  final target = plan?.firstOrNull;
  final low = target?.reps, high = target?.repsMax ?? low;
  final base = '$count × ${target?.repsLabel ?? (target?.sec == null ? "working sets" : "${target!.sec}s")}';
  if (note.contains('%'))
    return ex.swappedFrom != null
        ? 'Use the alternative’s own history. The original percentage does not apply.'
        : '$base · $note';
  if (prev.isEmpty) return '$base · Log a baseline today.';
  if (session.deload || fit.modeOf(ex.id).isNotEmpty || low == null || high == null || count < 1)
    return 'Follow today’s programmed sets and effort.';
  final last = fit.lastWorkingSession(ex.id);
  if (last == null || DateTime.now().difference(last.date).inDays >= 28)
    return '$base · Recheck your baseline after the break.';
  final kg = prev.first.weight;
  if (prev.length != count ||
      prev.any((x) => x.weight != kg || x.reps <= 0) ||
      plan!.any((x) => x.reps != low || x.repsMax != target?.repsMax))
    return '$base · Set count or loading changed. Follow today’s range.';
  final previous = fit.routineById(last.routineId ?? '');
  final oldSlot = previous?.slotsOf(ex.id).elementAtOrNull(fit.nthInSession(ex));
  final old = previous?.plan[oldSlot]?.firstOrNull;
  if (old == null ||
      old.reps != low ||
      old.repsMax != target?.repsMax ||
      (previous?.exerciseNotes[oldSlot] ?? '') != note)
    return '$base · Use your last lift as a reference.';
  if (fit.nextTargetLabel(ex.id) case final label?) return 'Your progression rule · $label';
  final load = kg > 0 ? fit.weightLabel(kg) : 'Bodyweight';
  if (prev.any((s) => s.reps < low || (s.rpe ?? 0) >= 9.5))
    return '$base · Repeat or lower the load to meet the planned effort.';
  if (prev.every((s) => s.reps >= high)) {
    if (kg <= 0 || fit.isAssisted(ex.id) || ex.swappedFrom != null)
      return '$base · Keep the movement controlled.';
    final step = fit.fromDisplayWeight(fit.weightStep);
    return '${fit.weightLabel(kg + step)} × $low · Only increase if all sets met the planned effort.';
  }
  final next = prev.map((s) => s.reps).toList();
  final min = next.reduce((a, b) => a < b ? a : b);
  next[next.indexOf(min)]++;
  return '$load · Aim for ${next.join(" / ")} reps.';
}

Widget coachPanel(BuildContext context, SessionExercise ex) {
  final prev = fit.lastSetsFor(ex.id, fit.nthInSession(ex)).where((e) => e.counts).toList();
  final gc = context.gc;
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: gc.emberSoft, borderRadius: BorderRadius.circular(16)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SMART PROGRESSION',
          style: AppTheme.f(11, color: gc.ember, weight: FontWeight.w800, letterSpacing: 1.1),
        ),
        const SizedBox(height: 5),
        Text(
          prev.isEmpty
              ? 'No previous working sets'
              : 'Last time · ${prev.map((s) => setText(s.reps, s.weight, s.sec)).join("   /   ")}',
          style: AppTheme.f(13, color: gc.textSecondary),
        ),
        const SizedBox(height: 5),
        Text(
          'Today · ${adviceFor(ex, prev)}',
          style: AppTheme.f(15, color: gc.text, weight: FontWeight.w700),
        ),
      ],
    ),
  );
}

Widget liftSummary(BuildContext context) {
  final gc = context.gc;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Workout summary',
        style: AppTheme.f(21, color: gc.text, weight: FontWeight.w800),
      ),
      for (final e in fit.session!.exercises)
        if (e.sets.any((s) => s.done && s.counts))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: AppTheme.f(15, color: gc.text, weight: FontWeight.w700),
                ),
                Text(
                  e.sets
                      .where((s) => s.done && s.counts)
                      .map((s) => setText(s.reps, s.weight, s.sec))
                      .join('   /   '),
                  style: AppTheme.f(13, color: gc.textSecondary),
                ),
              ],
            ),
          ),
      const SizedBox(height: 14),
    ],
  );
}

class RecoveryMap extends StatelessWidget {
  const RecoveryMap({super.key});
  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: gc.bgRaised),
      child: ExpansionTile(
        key: const PageStorageKey<String>('ivar-recovery-expanded'),
        title: Text(
          'Muscle recovery map',
          style: AppTheme.f(17, weight: FontWeight.w800, color: gc.text),
        ),
        subtitle: Text('Last trained · 7-day working sets', style: AppTheme.f(12, color: gc.textSecondary)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        children: [_RecoveryDetails()],
      ),
    );
  }
}

class _RecoveryDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final hours = <String, int>{}, counts = <String, int>{};
    final now = DateTime.now();
    for (final s in fit.sessions.reversed) {
      final h = now.difference(s.date).inHours;
      if (h < 0) continue;
      for (final e in s.exercises) {
        final n = e.workingSetCount;
        if (n == 0) continue;
        hours.putIfAbsent(e.primary, () => h);
        if (h < 168) counts.update(e.primary, (x) => x + n, ifAbsent: () => n);
      }
    }
    final keys = hours.keys.toList()..sort((a, b) => hours[a]!.compareTo(hours[b]!));
    return Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 310),
              child: BodyMap(
                selected: const {},
                sets: {
                  for (final k in keys)
                    if (hours[k]! < 168) k: 1.0,
                },
                done: {
                  for (final k in keys)
                    k: hours[k]! < 24
                        ? 1.0
                        : hours[k]! < 48
                        ? 0.65
                        : hours[k]! < 72
                        ? 0.35
                        : 0.1,
                },
                onToggle: (id) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$id · ${hours[id] == null ? "No sessions" : "${hours[id]}h ago"}')),
                ),
              ),
            ),
          ),
          Text(
            'Stronger color means more recent work. Training history alone cannot measure recovery.',
            style: AppTheme.f(12, color: gc.textSecondary),
          ),
          if (keys.isEmpty) const Text('Complete a workout to populate the map.'),
          for (final k in keys)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      k.toUpperCase(),
                      style: AppTheme.f(12, color: gc.text, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${counts[k] ?? 0} sets · ${hours[k]}h ago',
                    style: AppTheme.f(13, color: gc.textSecondary),
                  ),
                ],
              ),
            ),
        ],
    );
  }
}


