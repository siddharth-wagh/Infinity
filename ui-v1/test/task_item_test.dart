import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:advisor_360/data/models_new.dart';
import 'package:advisor_360/widgets/task_item_widget.dart';

void main() {
  group('TaskItemWidget', () {
    late TaskNew incompleteTask;
    late TaskNew completedTask;

    setUp(() {
      incompleteTask = TaskNew(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        status: TaskStatusNew.pending,
        priority: TaskPriorityNew.normal,
        time: '10:00',
        isCarriedForward: false,
      );

      completedTask = TaskNew(
        id: '2',
        title: 'Completed Task',
        description: 'Completed Description',
        status: TaskStatusNew.completed,
        priority: TaskPriorityNew.normal,
        time: '11:00',
        isCarriedForward: false,
      );
    });

    testWidgets('shows action buttons for incomplete tasks', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskItemWidget(
              task: incompleteTask,
              onTaskUpdate: (task) {},
              onTaskDelete: (id) {},
              onPriorityToggle: (task) {},
            ),
          ),
        ),
      );

      // Verify action buttons are visible for incomplete tasks
      expect(find.byIcon(Icons.access_time), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('shows only delete button for completed tasks', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskItemWidget(
              task: completedTask,
              onTaskUpdate: (task) {},
              onTaskDelete: (id) {},
              onPriorityToggle: (task) {},
            ),
          ),
        ),
      );

      // Verify most action buttons are hidden for completed tasks
      expect(find.byIcon(Icons.access_time), findsNothing);
      expect(find.byIcon(Icons.edit), findsNothing);
      
      // Verify delete button is still shown for completed tasks
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      // Verify completed indicator is shown
      expect(find.text('Completed'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('toggles task completion when checkbox is tapped', (WidgetTester tester) async {
      bool taskUpdated = false;
      TaskNew? updatedTask;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskItemWidget(
              task: incompleteTask,
              onTaskUpdate: (task) {
                taskUpdated = true;
                updatedTask = task;
              },
              onTaskDelete: (id) {},
              onPriorityToggle: (task) {},
            ),
          ),
        ),
      );

      // Tap the checkbox
      await tester.tap(find.byType(GestureDetector));
      await tester.pump();

      // Verify task was updated to completed
      expect(taskUpdated, isTrue);
      expect(updatedTask?.status, TaskStatusNew.completed);
    });

    testWidgets('shows carried forward indicator when task is carried forward', (WidgetTester tester) async {
      final carriedForwardTask = incompleteTask.copyWith(isCarriedForward: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskItemWidget(
              task: carriedForwardTask,
              onTaskUpdate: (task) {},
              onTaskDelete: (id) {},
              onPriorityToggle: (task) {},
            ),
          ),
        ),
      );

      // Verify carried forward indicator is shown
      expect(find.text('Carried Forward'), findsOneWidget);
      expect(find.byIcon(Icons.forward), findsOneWidget);
    });

    testWidgets('shows priority indicator for priority tasks', (WidgetTester tester) async {
      final priorityTask = incompleteTask.copyWith(priority: TaskPriorityNew.priority);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskItemWidget(
              task: priorityTask,
              onTaskUpdate: (task) {},
              onTaskDelete: (id) {},
              onPriorityToggle: (task) {},
            ),
          ),
        ),
      );

      // Verify priority indicator is shown
      expect(find.text('P0'), findsOneWidget);
      expect(find.byIcon(Icons.priority_high), findsOneWidget);
    });
  });
}





