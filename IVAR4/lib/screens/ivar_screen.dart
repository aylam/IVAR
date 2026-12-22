import 'assistant.dart';
import '../models/workout.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../catalog/ivar.dart';
import '../state/fit_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/exercise_media.dart';

class PlanHeader extends StatelessWidget {
  const PlanHeader({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: fit,
    builder: (context, _) {
      final r = nextIvar();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IvarTile(routine: r),
          const SizedBox(height: 14),
          FocusCard(routine: r),
          const SizedBox(height: 14),
          RecoveryMap(),
          const SizedBox(height: 14),
        ],
      );
    },
  );
}

class IvarTile extends StatelessWidget {
  final Routine? routine;
  const IvarTile({super.key, this.routine});
  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final p = fit.ivarPlan, r = routine ?? nextIvar();
    final clip =
        fit.routineSlots(r).map((s) => ivarClips[s.ex.id]).whereType<String>().firstOrNull ??
        ivarClips[ivarIds[0]];
    return Material(
      color: gc.bgRaised,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: gc.bg,
          builder: (_) => const IvarPlans(),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image(
                gaplessPlayback: true,
                image: ExactAssetImage('ivar/$clip.jpg'),
                fit: BoxFit.cover,
                alignment: const Alignment(0, -.25),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black26, Colors.black87],
                  ),
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 188),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'IVAR   /   TRAINING PLANS',
                          style: AppTheme.f(
                            12,
                            color: Colors.white,
                            weight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const Icon(Icons.expand_more, color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 44),
                  Text(
                    ivarData['catalog'][p][0],
                    style: AppTheme.f(31, color: Colors.white, weight: FontWeight.w800),
                  ),
                  Text(
                    '${ivarData["plans"][p].length} weeks   ·   ${ivarData["plans"][p][0].length} days per week     /     Change plan',
                    style: AppTheme.f(13, color: Colors.white, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IvarPlans extends StatefulWidget {
  const IvarPlans({super.key});
  @override
  State<IvarPlans> createState() => _IvarPlansState();
}

class _IvarPlansState extends State<IvarPlans> {
  int p = fit.ivarPlan, w = 0;
  Map? legacy;
  String? message;
  Set<String> get done => fit.completedRoutineIds;
  @override
  void initState() {
    super.initState();
    w = nextWeek();
    if (!fit.ivarImported) readLegacy();
  }

  int nextWeek() {
    final completed = done;
    final List weeks = ivarData['plans'][p];
    for (int i = 0; i < weeks.length; i++) {
      for (int j = 0; j < weeks[i].length; j++) {
        if (!completed.contains('ivar-$p-$i-$j')) return i;
      }
    }
    return weeks.length - 1;
  }

  Future<void> readLegacy() async {
    try {
      final file = File('${(await getApplicationSupportDirectory()).path}/legacy-ivar.json');
      if (!await file.exists()) return;
      final data = jsonDecode(await file.readAsString()) as Map;
      if (mounted && data.isNotEmpty) setState(() => legacy = data);
    } catch (_) {
      if (mounted) setState(() => message = 'Could not read the previous IVAR data.');
    }
  }

  void migrate() {
    final before = fit.sessions.length, meals = fit.foodLog.length;
    try {
      fit.importIvar(legacy!);
      setState(() {
        legacy = null;
        p = fit.ivarPlan;
        w = nextWeek();
        message =
            'Imported ${fit.sessions.length - before} workouts and ${fit.foodLog.length - meals} meals. Custom workouts are in Routines.';
      });
    } catch (e) {
      setState(() => message = 'Could not complete the import. Original IVAR data is retained.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    final cat = ivarData['catalog'][p], weeks = ivarData['plans'][p] as List, days = weeks[w] as List;
    final completed = done;
    final style = AppTheme.f(15, color: gc.text, weight: FontWeight.w700);
    return FractionallySizedBox(
      heightFactor: .92,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'IVAR plans',
                    style: AppTheme.f(26, color: gc.text, weight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: gc.text),
                ),
              ],
            ),
            if (legacy != null) ...[
              Text(
                'Previous IVAR data found. Bring in dated checked sets, custom routines, meals, water, weight and units once. Old entries without dates stay in the original storage.',
                style: AppTheme.f(13, color: gc.textSecondary),
              ),
              FilledButton(onPressed: migrate, child: const Text('Import my IVAR data')),
            ],
            if (message != null) Text(message!, style: style),
            DropdownButton<int>(
              value: p,
              isExpanded: true,
              dropdownColor: gc.bgRaised,
              style: style,
              items: [
                for (int i = 0; i < 7; i++)
                  DropdownMenuItem(value: i, child: Text(ivarData['catalog'][i][0])),
              ],
              onChanged: (n) {
                if (n != null)
                  setState(() {
                    p = n;
                    fit.selectIvarPlan(n);
                    w = nextWeek();
                  });
              },
            ),
            Text(cat[1], style: AppTheme.f(14, color: gc.textSecondary)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (int i = 0; i < weeks.length; i++)
                  ChoiceChip(
                    label: Text('W${i + 1}'),
                    selected: i == w,
                    selectedColor: gc.emberSoft,
                    backgroundColor: gc.bgRaised,
                    labelStyle: style,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => w = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < days.length; i++) dayCard(i, completed),
            ExpansionTile(
              key: const PageStorageKey<String>('ivar-warmups'),
              title: Text('Warm-up videos', style: style),
              children: [
                for (final id in ivarData['warm'])
                  ListTile(
                    title: Text(fit.exerciseById(id)!.name, style: style),
                    trailing: Icon(Icons.play_circle_outline, color: gc.ember),
                    onTap: () {
                      Navigator.pop(context);
                      fit.openExercise(id);
                    },
                  ),
              ],
            ),

          ],
        ),
      ),
    );
  }

  Widget dayCard(int i, Set<String> completed) {
    final gc = context.gc;
    final draft = fit.ivarRoutine(p, w, i), r = fit.routineById(draft.id) ?? draft;
    final slots = fit.routineSlots(r);
    final style = AppTheme.f(15, color: gc.text, weight: FontWeight.w700);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: gc.bgRaised, borderRadius: BorderRadius.circular(20)),
      child: ExpansionTile(
        key: PageStorageKey<String>(r.id),
        title: Text(r.name, style: style),
        subtitle: Text(
          '${slots.length} exercises · ${completed.contains(r.id) ? "Completed" : "Day ${i + 1}"}',
          style: AppTheme.f(13, color: gc.textSecondary),
        ),
        children: [
          for (final s in slots)
            ListTile(
              leading: SizedBox(width: 52, child: ExerciseMedia(ex: s.ex, height: 50, radius: 12)),
              title: Text(s.ex.name, style: style),
              subtitle: Text(
                [
                  '${fit.routineSets(r, s.slot)} sets',
                  if (r.plan[s.slot]?.firstOrNull?.repsLabel case final label?) '$label reps',
                  if (r.plan[s.slot]?.firstOrNull?.sec case final secs?) '$secs sec',
                  if (r.rest[s.slot] case final rest?) '$rest s rest',
                  if (r.exerciseNotes[s.slot] case final note?) note,
                ].join(' · '),
                style: AppTheme.f(12, color: gc.textSecondary),
              ),
              onTap: () {
                Navigator.pop(context);
                fit.openExercise(s.ex.id);
              },
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    fit.openRoutine(fit.useIvar(r).id);
                  },
                  child: const Text('Save & edit'),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: gc.ember, foregroundColor: gc.onEmber),
                  onPressed: () {
                    Navigator.pop(context);
                    if (fit.sessionParked) {
                      fit.resumeSession();
                    } else {
                      fit.startRoutine(fit.useIvar(r));
                    }
                  },
                  child: Text(fit.sessionParked ? 'Resume workout' : 'Start workout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

