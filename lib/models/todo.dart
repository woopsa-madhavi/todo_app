import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Todo {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isDone;

  /// Optional grouping like 'Home', 'Work', 'School'
  @HiveField(3)
  final String? group;

  /// Optional description shown under the title
  @HiveField(4)
  final String? description;

  /// ARGB background color for the card (stored as int)
  @HiveField(5)
  final int? bgColor;

  const Todo({
    required this.id,
    required this.title,
    this.isDone = false,
    this.group,
    this.description,
    this.bgColor,
  });

  Todo copyWith({
    String? id,
    String? title,
    bool? isDone,
    String? group,
    String? description,
    int? bgColor,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      group: group ?? this.group,
      description: description ?? this.description,
      bgColor: bgColor ?? this.bgColor,
    );
  }
}

class TodoAdapter extends TypeAdapter<Todo> {
  @override
  final int typeId = 1;

  @override
  Todo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Todo(
      id: fields[0] as String,
      title: fields[1] as String,
      isDone: fields[2] as bool,
      group: fields.containsKey(3) ? fields[3] as String? : null,
      description: fields.containsKey(4) ? fields[4] as String? : null,
      bgColor: fields.containsKey(5) ? fields[5] as int? : null,
    );
  }

  @override
  void write(BinaryWriter writer, Todo obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.isDone)
      ..writeByte(3)
      ..write(obj.group)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.bgColor);
  }
}
