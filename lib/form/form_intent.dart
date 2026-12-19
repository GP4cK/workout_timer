import '../workout/workout.dart';
import 'name_and_notes.dart';

/// What a Workout form is opened for, which decides what it starts from and
/// what saving does. Every Workout Type's form takes one.
sealed class WorkoutFormIntent {
  const WorkoutFormIntent();

  /// The form's title, given the Workout Type's name.
  String title(String workoutType);

  /// The parameters the form starts from.
  P initialParams<P extends WorkoutParams>(P defaults);

  /// The name and Notes the form starts from.
  NameAndNotesController initialNameAndNotes(WorkoutParams defaults);

  /// The id to save under.
  String idToSave(DateTime now);

  /// The Workout to save from what the athlete entered.
  Workout toSave({
    required WorkoutParams params,
    required NameAndNotesController details,
    required DateTime now,
  }) => Workout(
    id: idToSave(now),
    name: details.nameToSave(params.automaticName),
    hasAutomaticName: details.hasAutomaticName,
    notes: details.notesToSave,
    params: params,
  );
}

/// A new Workout, starting from the Workout Type's defaults.
class CreateWorkout extends WorkoutFormIntent {
  const CreateWorkout();

  @override
  String title(String workoutType) => workoutType;

  @override
  P initialParams<P extends WorkoutParams>(P defaults) => defaults;

  @override
  NameAndNotesController initialNameAndNotes(WorkoutParams defaults) =>
      NameAndNotesController(name: defaults.automaticName);

  @override
  String idToSave(DateTime now) => newWorkoutId(now);
}

/// A form filled from a saved Workout, whose Workout Type can't be changed.
sealed class FromSavedWorkout extends WorkoutFormIntent {
  const FromSavedWorkout(this.original);

  final Workout original;

  @override
  P initialParams<P extends WorkoutParams>(P defaults) =>
      switch (original.params) {
        final P params => params,
        _ => defaults,
      };

  @override
  NameAndNotesController initialNameAndNotes(WorkoutParams defaults) =>
      NameAndNotesController(
        name: original.name,
        hasAutomaticName: original.hasAutomaticName,
        notes: original.notes,
      );
}

/// Saving updates [original] in place.
class EditWorkout extends FromSavedWorkout {
  const EditWorkout(super.original);

  @override
  String title(String workoutType) => 'Edit $workoutType';

  @override
  String idToSave(DateTime now) => original.id;
}

/// Saving creates a new Workout and leaves [original] untouched.
class DuplicateWorkout extends FromSavedWorkout {
  const DuplicateWorkout(super.original);

  @override
  String title(String workoutType) => 'Duplicate $workoutType';

  @override
  String idToSave(DateTime now) => newWorkoutId(now);
}
