import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/in_memory_pawmate_store.dart';

void main() => runApp(PawMateApp(repository: InMemoryPawMateStore()));
