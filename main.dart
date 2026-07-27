import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ===========================================================================
// DATA MODELS
// ===========================================================================

class Task {
  final String id;
  final String title;
  final String description;
  final String priority;
  final bool isCompleted;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    this.isCompleted = false,
    required this.createdAt,
  });

  Task copyWith({bool? isCompleted}) => Task(
        id: id,
        title: title,
        description: description,
        priority: priority,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'priority': priority,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        priority: json['priority'],
        isCompleted: json['isCompleted'] ?? false,
        createdAt: DateTime.parse(json['createdAt']),
      );

  static String encode(List<Task> t) =>
      jsonEncode(t.map((e) => e.toJson()).toList());
  static List<Task> decode(String s) =>
      (jsonDecode(s) as List).map((e) => Task.fromJson(e)).toList();
}

class Profile {
  final String name;
  final String email;
  final String bio;
  const Profile({this.name = '', this.email = '', this.bio = ''});

  Profile copyWith({String? name, String? email, String? bio}) => Profile(
        name: name ?? this.name,
        email: email ?? this.email,
        bio: bio ?? this.bio,
      );

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'bio': bio};
  factory Profile.fromJson(Map<String, dynamic> j) =>
      Profile(name: j['name'] ?? '', email: j['email'] ?? '', bio: j['bio'] ?? '');
  String encode() => jsonEncode(toJson());
  static Profile decode(String s) => Profile.fromJson(jsonDecode(s));
}

// ===========================================================================
// APP ENTRY POINT & THEME STATE
// ===========================================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('dark') ?? false;
  runApp(App(isDark: isDark));
}

class App extends StatefulWidget {
  final bool isDark;
  const App({super.key, required this.isDark});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
  }

  void _toggleTheme() async {
    setState(() => _isDark = !_isDark);
    await (await SharedPreferences.getInstance()).setBool('dark', _isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: MainScreen(onToggleTheme: _toggleTheme),
    );
  }
}

// ===========================================================================
// THEME DEFINITIONS
// ===========================================================================

const _primaryL = Color(0xFF0D9373);
const _bgL = Color(0xFFF5F0EB);
const _surfaceL = Color(0xFFFFFFFF);
const _textL = Color(0xFF2D3436);
const _subtleL = Color(0xFF636E72);
const _borderL = Color(0xFFE0E0E0);
const _borderL2 = Color(0xFFBDBDBD);

const _primaryD = Color(0xFF4ECDC4);
const _bgD = Color(0xFF1A1A2E);
const _surfaceD = Color(0xFF16213E);
const _textD = Color(0xFFEAEAEA);
const _subtleD = Color(0xFFA0A0B0);
const _borderD = Color(0xFF616161);

// Extracted shapes to prevent "non-const constructor" errors
final _cardBorderRadius = BorderRadius.circular(16);
final _buttonBorderRadius = BorderRadius.circular(12);
final _inputBorderRadius = BorderRadius.circular(12);
final _cardShape = RoundedRectangleBorder(borderRadius: _cardBorderRadius);
final _buttonShape = RoundedRectangleBorder(borderRadius: _buttonBorderRadius);

final _lightInputBorder = OutlineInputBorder(
    borderRadius: _inputBorderRadius,
    borderSide: const BorderSide(color: _borderL));
final _lightInputFocusBorder = OutlineInputBorder(
    borderRadius: _inputBorderRadius,
    borderSide: const BorderSide(color: _primaryL, width: 2));

final _darkInputBorder = OutlineInputBorder(
    borderRadius: _inputBorderRadius,
    borderSide: const BorderSide(color: _borderD));
final _darkInputFocusBorder = OutlineInputBorder(
    borderRadius: _inputBorderRadius,
    borderSide: const BorderSide(color: _primaryD, width: 2));

final _lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: _bgL,
  colorScheme: const ColorScheme.light(
      primary: _primaryL,
      onPrimary: Colors.white,
      surface: _surfaceL,
      onSurface: _textL,
      error: Color(0xFFE74C3C)),
  appBarTheme: const AppBarTheme(
      backgroundColor: _surfaceL, foregroundColor: _textL, elevation: 0),
  // FIXED: Changed CardTheme to CardThemeData
  cardTheme: CardThemeData(
      color: _surfaceL,
      elevation: 2,
      shape: _cardShape,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
  elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
          backgroundColor: _primaryL,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: _buttonShape)),
  inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surfaceL,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _lightInputBorder,
      enabledBorder: _lightInputBorder,
      focusedBorder: _lightInputFocusBorder,
      errorBorder: OutlineInputBorder(
          borderRadius: _inputBorderRadius,
          borderSide: const BorderSide(color: Color(0xFFE74C3C)))),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: _surfaceL,
      selectedItemColor: _primaryL,
      unselectedItemColor: _subtleL,
      type: BottomNavigationBarType.fixed,
      elevation: 8),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _primaryL,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)))),
  textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w700, color: _textL),
      headlineMedium: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w600, color: _textL),
      titleLarge: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w600, color: _textL),
      titleMedium: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w500, color: _textL),
      bodyLarge: TextStyle(fontSize: 15, color: _textL, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: _subtleL, height: 1.5)),
);

final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: _bgD,
  colorScheme: const ColorScheme.dark(
      primary: _primaryD,
      onPrimary: Colors.black,
      surface: _surfaceD,
      onSurface: _textD,
      error: Color(0xFFFF6B6B)),
  appBarTheme: const AppBarTheme(
      backgroundColor: _surfaceD, foregroundColor: _textD, elevation: 0),
  // FIXED: Changed CardTheme to CardThemeData
  cardTheme: CardThemeData(
      color: _surfaceD,
      elevation: 2,
      shape: _cardShape,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
  elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
          backgroundColor: _primaryD,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: _buttonShape)),
  inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surfaceD,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _darkInputBorder,
      enabledBorder: _darkInputBorder,
      focusedBorder: _darkInputFocusBorder),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: _surfaceD,
      selectedItemColor: _primaryD,
      unselectedItemColor: _subtleD,
      type: BottomNavigationBarType.fixed,
      elevation: 8),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _primaryD,
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)))),
  textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w700, color: _textD),
      headlineMedium: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w600, color: _textD),
      titleLarge: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w600, color: _textD),
      titleMedium: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w500, color: _textD),
      bodyLarge: TextStyle(fontSize: 15, color: _textD, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: _subtleD, height: 1.5)),
);

// ===========================================================================
// MAIN SCREEN (Navigation & State Management Hub)
// ===========================================================================

class MainScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const MainScreen({super.key, required this.onToggleTheme});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 0;
  List<Task> _tasks = [];
  Profile _profile = const Profile();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final t = p.getString('tasks');
    if (t != null) setState(() => _tasks = Task.decode(t));
    final pr = p.getString('profile');
    if (pr != null) setState(() => _profile = Profile.decode(pr));
  }

  Future<void> _saveTasks() async =>
      (await SharedPreferences.getInstance()).setString('tasks', Task.encode(_tasks));
  Future<void> _saveProfile() async =>
      (await SharedPreferences.getInstance()).setString('profile', _profile.encode());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(
              tasks: _tasks,
              profile: _profile,
              onViewAll: () => setState(() => _tab = 1)),
          TasksScreen(
              tasks: _tasks,
              onToggle: (id) {
                setState(() => _tasks = _tasks
                    .map((t) =>
                        t.id == id ? t.copyWith(isCompleted: !t.isCompleted) : t)
                    .toList());
                _saveTasks();
              },
              onDelete: (id) {
                setState(() => _tasks = _tasks.where((t) => t.id != id).toList());
                _saveTasks();
              }),
          ProfileScreen(
              profile: _profile,
              onUpdate: (p) {
                setState(() => _profile = p);
                _saveProfile();
              },
              onToggleTheme: widget.onToggleTheme,
              total: _tasks.length,
              done: _tasks.where((t) => t.isCompleted).length),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.check_circle_outline),
              activeIcon: Icon(Icons.check_circle),
              label: 'Tasks'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddTaskScreen()));
                if (result is Task) {
                  setState(() => _tasks.insert(0, result));
                  _saveTasks();
                }
              },
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }
}

// ===========================================================================
// HOME SCREEN (Dashboard UI)
// ===========================================================================

class HomeScreen extends StatelessWidget {
  final List<Task> tasks;
  final Profile profile;
  final VoidCallback onViewAll;
  const HomeScreen(
      {super.key,
      required this.tasks,
      required this.profile,
      required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.of(context).size.width > 600;
    final total = tasks.length;
    final done = tasks.where((t) => t.isCompleted).length;
    final pending = total - done;
    final high =
        tasks.where((t) => t.priority == 'high' && !t.isCompleted).length;
    final recent = tasks.where((t) => !t.isCompleted).take(3).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: wide ? MediaQuery.of(context).size.width * 0.12 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    profile.name.isEmpty
                        ? 'Welcome back'
                        : 'Welcome, ${profile.name}',
                    style: theme.textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text('Here is your task overview',
                    style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: wide ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: wide ? 2.8 : 1.7,
              children: [
                _statCard(context, 'Total Tasks', '$total', Icons.list_alt,
                    theme.colorScheme.primary),
                _statCard(context, 'Completed', '$done', Icons.check_circle,
                    const Color(0xFF27AE60)),
                _statCard(context, 'Pending', '$pending', Icons.pending,
                    const Color(0xFFF39C12)),
                _statCard(context, 'High Priority', '$high',
                    Icons.priority_high, const Color(0xFFE74C3C)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Tasks', style: theme.textTheme.titleLarge),
                if (recent.isNotEmpty)
                  TextButton(
                      onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: _cardBorderRadius),
                child: Column(
                  children: [
                    Icon(Icons.task_alt,
                        size: 48,
                        color: theme.colorScheme.primary.withOpacity(0.5)),
                    const SizedBox(height: 12),
                    Text('No pending tasks',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Tap + on the Tasks tab to add one',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          else
            ...recent.map((t) => _taskCard(context, t, () {}, () {}, false)),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value,
      IconData icon, Color color) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 12),
            Text(value,
                style: theme.textTheme.headlineMedium?.copyWith(fontSize: 24)),
            const SizedBox(height: 2),
            Text(label,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// TASKS SCREEN (List UI & Filtering)
// ===========================================================================

class TasksScreen extends StatefulWidget {
  final List<Task> tasks;
  final void Function(String) onToggle;
  final void Function(String) onDelete;
  const TasksScreen(
      {super.key,
      required this.tasks,
      required this.onToggle,
      required this.onDelete});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _filter = 'all';

  List<Task> get _filtered => _filter == 'pending'
      ? widget.tasks.where((t) => !t.isCompleted).toList()
      : _filter == 'completed'
          ? widget.tasks.where((t) => t.isCompleted).toList()
          : widget.tasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = _filtered;

    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Tasks', style: theme.textTheme.headlineMedium),
              Text('${widget.tasks.length} total',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _chip('All', 'all', theme),
              const SizedBox(width: 8),
              _chip('Pending', 'pending', theme),
              const SizedBox(width: 8),
              _chip('Completed', 'completed', theme),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 64,
                            color: theme.colorScheme.primary.withOpacity(0.4)),
                        const SizedBox(height: 16),
                        Text(
                            _filter == 'all'
                                ? 'No tasks yet'
                                : 'Nothing here',
                            style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text('Tap + to create a task',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _taskCard(context, list[i],
                      () => widget.onToggle(list[i].id), () => widget.onDelete(list[i].id), true),
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, String val, ThemeData theme) {
    final sel = _filter == val;
    return ChoiceChip(
      label: Text(label),
      selected: sel,
      onSelected: (_) => setState(() => _filter = val),
      selectedColor: theme.colorScheme.primary.withOpacity(0.15),
      labelStyle: TextStyle(
          color: sel
              ? theme.colorScheme.primary
              : theme.textTheme.bodyMedium?.color,
          fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
          fontSize: 13),
      side: BorderSide(
          color: sel ? theme.colorScheme.primary : const Color(0xFFE0E0E0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

// ===========================================================================
// ADD TASK SCREEN (Form & Validation)
// ===========================================================================

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _form = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  String _priority = 'medium';

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
          title: const Text('New Task'),
          leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleC,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 50,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Title is required';
                      if (v.trim().length < 3) return 'Min 3 characters';
                      return null;
                    },
                    decoration: const InputDecoration(
                        labelText: 'Task Title',
                        hintText: 'What needs to be done?',
                        prefixIcon: Icon(Icons.title_outlined)),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descC,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    maxLength: 200,
                    decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                        hintText: 'Add details...',
                        prefixIcon: Icon(Icons.notes_outlined),
                        alignLabelWithHint: true),
                  ),
                  const SizedBox(height: 20),
                  Text('Priority', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                          child: _prioBtn('Low', 'low', const Color(0xFF27AE60))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _prioBtn('Medium', 'medium', const Color(0xFFF39C12))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _prioBtn('High', 'high', const Color(0xFFE74C3C))),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      if (!_form.currentState!.validate()) return;
                      Navigator.pop(
                        context,
                        Task(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            title: _titleC.text.trim(),
                            description: _descC.text.trim(),
                            priority: _priority,
                            createdAt: DateTime.now()),
                      );
                    },
                    child: const Text('Create Task'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _prioBtn(String label, String val, Color color) {
    final sel = _priority == val;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => setState(() => _priority = val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: sel ? color.withOpacity(0.12) : Colors.transparent,
            borderRadius: _buttonBorderRadius,
            border: Border.all(
                color: sel ? color : const Color(0xFFE0E0E0),
                width: sel ? 2 : 1)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                sel
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: sel ? color : theme.textTheme.bodyMedium?.color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                    color: sel ? color : theme.textTheme.bodyMedium?.color,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// PROFILE SCREEN (Display & Bottom Sheet Form)
// ===========================================================================

class ProfileScreen extends StatelessWidget {
  final Profile profile;
  final ValueChanged<Profile> onUpdate;
  final VoidCallback onToggleTheme;
  final int total;
  final int done;
  const ProfileScreen(
      {super.key,
      required this.profile,
      required this.onUpdate,
      required this.onToggleTheme,
      required this.total,
      required this.done});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 24),
          CircleAvatar(
              radius: 52,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
              child:
                  Icon(Icons.person, size: 48, color: theme.colorScheme.primary)),
          const SizedBox(height: 16),
          Text(profile.name.isEmpty ? 'No name set' : profile.name,
              style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(profile.email.isEmpty ? 'No email set' : profile.email,
              style: theme.textTheme.bodyMedium),
          if (profile.bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(profile.bio,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center)),
          ],
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _miniStat(context, 'Tasks', '$total'),
                Container(width: 1, height: 40, color: const Color(0xFFE0E0E0)),
                _miniStat(context, 'Done', '$done'),
                Container(width: 1, height: 40, color: const Color(0xFFE0E0E0)),
                _miniStat(
                    context,
                    'Rate',
                    total == 0
                        ? '0%'
                        : '${((done / total) * 100).round()}%'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _editSheet(context),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: _buttonShape,
                    side: BorderSide(color: theme.colorScheme.primary),
                    foregroundColor: theme.colorScheme.primary),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Toggle dark/light appearance'),
                    secondary: Icon(
                        isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: theme.colorScheme.primary),
                    value: isDark,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (_) => onToggleTheme(),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.info_outline,
                        color: theme.colorScheme.primary),
                    title: const Text('About'),
                    subtitle: const Text('TaskFlow v1.0 — ASL Week 1'),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _miniStat(BuildContext c, String l, String v) => Expanded(
        child: Column(
          children: [
            Text(v,
                style:
                    Theme.of(c).textTheme.headlineMedium?.copyWith(fontSize: 22)),
            const SizedBox(height: 2),
            Text(l,
                style: Theme.of(c).textTheme.bodyMedium?.copyWith(fontSize: 12)),
          ],
        ),
      );

  void _editSheet(BuildContext context) {
    final nC = TextEditingController(text: profile.name);
    final eC = TextEditingController(text: profile.email);
    final bC = TextEditingController(text: profile.bio);
    final fk = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Form(
          key: fk,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text('Edit Profile',
                  style: Theme.of(ctx).textTheme.headlineMedium),
              const SizedBox(height: 20),
              TextFormField(
                controller: nC,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Name required';
                  if (v.trim().length < 2) return 'Min 2 characters';
                  return null;
                },
                decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person_outlined)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: eC,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email required';
                  if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(v.trim())) return 'Invalid email';
                  return null;
                },
                decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                  controller: bC,
                  maxLines: 2,
                  maxLength: 150,
                  decoration: const InputDecoration(
                      labelText: 'Bio (optional)',
                      prefixIcon: Icon(Icons.article_outlined),
                      alignLabelWithHint: true)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (!fk.currentState!.validate()) return;
                  onUpdate(profile.copyWith(
                      name: nC.text.trim(),
                      email: eC.text.trim(),
                      bio: bC.text.trim()));
                  Navigator.pop(ctx);
                },
                child: const Text('Save Changes'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// SHARED REUSABLE WIDGET
// ===========================================================================

Widget _taskCard(BuildContext context, Task task, VoidCallback onToggle,
    VoidCallback onDelete, bool showDelete) {
  final theme = Theme.of(context);
  final pc = task.priority == 'high'
      ? theme.colorScheme.error
      : task.priority == 'medium'
          ? const Color(0xFFF39C12)
          : const Color(0xFF27AE60);
  final pl = task.priority == 'high'
      ? 'High'
      : task.priority == 'medium'
          ? 'Medium'
          : 'Low';
  final date =
      '${task.createdAt.day.toString().padLeft(2, '0')}/${task.createdAt.month.toString().padLeft(2, '0')}/${task.createdAt.year}';

  return AnimatedScale(
    scale: task.isCompleted ? 0.97 : 1.0,
    duration: const Duration(milliseconds: 200),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 26,
                height: 26,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.isCompleted
                      ? theme.colorScheme.primary
                      : Colors.transparent,
                  border: Border.all(
                      color: task.isCompleted
                          ? theme.colorScheme.primary
                          : const Color(0xFFBDBDBD),
                      width: 2),
                ),
                child: task.isCompleted
                    ? Icon(Icons.check,
                        size: 14, color: theme.colorScheme.onPrimary)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.isCompleted
                              ? theme.textTheme.bodyMedium?.color
                              : null)),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(task.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: pc.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(pl,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: pc)),
                      ),
                      const SizedBox(width: 10),
                      Text(date,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            if (showDelete)
              IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: theme.colorScheme.error,
                  onPressed: onDelete),
          ],
        ),
      ),
    ),
  );
}