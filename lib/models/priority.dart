import 'package:hive/hive.dart';

part 'priority.g.dart';

@HiveType(typeId: 2)
enum Priority {
  @HiveField(0)
  high,
  
  @HiveField(1)
  medium,
  
  @HiveField(2)
  low,
}

extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high:
        return 'High';
      case Priority.medium:
        return 'Medium';
      case Priority.low:
        return 'Low';
    }
  }

  int get sortOrder {
    switch (this) {
      case Priority.high:
        return 0;
      case Priority.medium:
        return 1;
      case Priority.low:
        return 2;
    }
  }
}
