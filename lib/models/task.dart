import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @override
  List<Object?> get props => [id, title];
}
