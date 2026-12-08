/// Short, sortable, collision-resistant local ids (e.g. `task-lx3k9a1b`).
String newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
