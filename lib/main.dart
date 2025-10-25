// README
// File: lib/main.dart
// Flutter app: Simple Library Management (for assignment)
// How to use:
// 1) Create a Flutter project in Android Studio (Flutter SDK installed).
// 2) Replace lib/main.dart with this file.
// 3) Run `flutter pub get` (no extra packages required) and run on an Android emulator or device.
// Features implemented:
// - Create and view list of books
// - Create and view list of students
// - Select a student, toggle books to borrow/return
// - "Thay đổi" to change student selection (opens dialog)
// - "Thêm" button to save selected borrow choices to the student
// - Bottom navigation: Quản lý, DS Sách, Sinh viên

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Book {
  int id;
  String name;
  String author;
  int year;

  Book({required this.id, required this.name, this.author = 'Unknown', this.year = 0});
}

class Student {
  int id;
  String name;
  List<int> borrowedBookIds;

  Student({required this.id, required this.name, List<int>? borrowedBookIds}) : borrowedBookIds = borrowedBookIds ?? [];
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Book> books = [];
  List<Student> students = [];

  int selectedStudentId = 0;
  Map<int, bool> tempSelectedBooks = {}; // bookId -> selected temporarily in UI

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _initDummyData();
  }

  void _initDummyData() {
    books = [
      Book(id: 1, name: 'Sách 01', author: 'Tác giả A', year: 2010),
      Book(id: 2, name: 'Sách 02', author: 'Tác giả B', year: 2012),
      Book(id: 3, name: 'Sách 03', author: 'Tác giả C', year: 2020),
    ];

    students = [
      Student(id: 1, name: 'Nguyen Van A', borrowedBookIds: [1]),
      Student(id: 2, name: 'Tran Thi B'),
    ];

    selectedStudentId = students.first.id;
    _syncTempSelection();
  }

  void _syncTempSelection() {
    tempSelectedBooks = {for (var b in books) b.id: false};
    final s = students.firstWhere((st) => st.id == selectedStudentId, orElse: () => students[0]);
    for (var id in s.borrowedBookIds) {
      tempSelectedBooks[id] = true;
    }
    setState(() {});
  }

  Student get _selectedStudent => students.firstWhere((s) => s.id == selectedStudentId);

  void _toggleTempBook(int bookId, bool? value) {
    setState(() {
      tempSelectedBooks[bookId] = value ?? false;
    });
  }

  void _applyBorrowChanges() {
    final selectedIds = tempSelectedBooks.entries.where((e) => e.value).map((e) => e.key).toList();
    setState(() {
      _selectedStudent.borrowedBookIds = selectedIds;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật danh sách mượn cho sinh viên')));
  }

  void _openChangeStudentDialog() async {
    final id = await showDialog<int>(
      context: context,
      builder: (ctx) {
        int localSelected = selectedStudentId;
        return AlertDialog(
          title: const Text('Chọn sinh viên'),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: students
                      .map((s) => RadioListTile<int>(
                    value: s.id,
                    groupValue: localSelected,
                    title: Text(s.name),
                    onChanged: (v) => setStateDialog(() => localSelected = v ?? localSelected),
                  ))
                      .toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, localSelected), child: const Text('Chọn')),
          ],
        );
      },
    );

    if (id != null) {
      setState(() {
        selectedStudentId = id;
        _syncTempSelection();
      });
    }
  }

  void _addNewBookDialog() async {
    final nameCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm sách mới'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tên sách')),
              TextField(controller: authorCtrl, decoration: const InputDecoration(labelText: 'Tác giả')),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Năm'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final id = books.isEmpty ? 1 : books.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;
              setState(() {
                books.add(Book(id: id, name: nameCtrl.text.isEmpty ? 'Sách $id' : nameCtrl.text, author: authorCtrl.text, year: int.tryParse(yearCtrl.text) ?? 0));
                tempSelectedBooks[id] = false;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _addNewStudentDialog() async {
    final nameCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm sinh viên mới'),
        content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Họ và tên')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final id = students.isEmpty ? 1 : students.map((s) => s.id).reduce((a, b) => a > b ? a : b) + 1;
              setState(() {
                students.add(Student(id: id, name: nameCtrl.text.isEmpty ? 'Sinh viên $id' : nameCtrl.text));
              });
              Navigator.pop(ctx);
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  Widget _buildManageTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hệ thống\nQuản lý Thư viện', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Sinh viên',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  hintText: _selectedStudent.name,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _openChangeStudentDialog, child: const Text('Thay đổi')),
          ]),

          const SizedBox(height: 16),
          const Text('Danh sách sách', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),

          // List of books inside a gray rounded container to resemble screenshot
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
              child: ListView.builder(
                itemCount: books.length,
                itemBuilder: (ctx, idx) {
                  final b = books[idx];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: ListTile(
                      leading: Checkbox(value: tempSelectedBooks[b.id] ?? false, onChanged: (v) => _toggleTempBook(b.id, v)),
                      title: Text(b.name),
                      subtitle: Text('${b.author} • ${b.year}'),
                      trailing: _selectedStudent.borrowedBookIds.contains(b.id) ? const Icon(Icons.check_circle, color: Colors.green) : null,
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),
          Center(
            child: ElevatedButton(
              onPressed: _applyBorrowChanges,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.0, vertical: 12.0),
                child: Text('Thêm', style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: books.length,
              itemBuilder: (ctx, idx) {
                final b = books[idx];
                return Card(
                  child: ListTile(
                    title: Text(b.name),
                    subtitle: Text('${b.author} • ${b.year}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          books.removeAt(idx);
                          tempSelectedBooks.remove(b.id);
                          for (var s in students) {
                            s.borrowedBookIds.remove(b.id);
                          }
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          ElevatedButton.icon(onPressed: _addNewBookDialog, icon: const Icon(Icons.add), label: const Text('Thêm sách'))
        ],
      ),
    );
  }

  Widget _buildStudentsTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: students.length,
              itemBuilder: (ctx, idx) {
                final s = students[idx];
                return Card(
                  child: ListTile(
                    title: Text(s.name),
                    subtitle: Text('Đã mượn: ${s.borrowedBookIds.map((id) => books.firstWhere((b) => b.id == id, orElse: () => Book(id: 0, name: 'Unknown')).name).join(', ')}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          setState(() {
                            selectedStudentId = s.id;
                            _syncTempSelection();
                            _currentIndex = 0; // go to Manage tab
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          setState(() {
                            if (students[idx].id == selectedStudentId) {
                              // select another student if deleting current
                              final nextId = students.length > 1 ? students.firstWhere((st) => st.id != students[idx].id).id : 0;
                              selectedStudentId = nextId;
                            }
                            students.removeAt(idx);
                            if (students.isEmpty) {
                              // create a default student
                              students.add(Student(id: 1, name: 'Default'));
                              selectedStudentId = students[0].id;
                            }
                            _syncTempSelection();
                          });
                        },
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
          ElevatedButton.icon(onPressed: _addNewStudentDialog, icon: const Icon(Icons.person_add), label: const Text('Thêm sinh viên'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildManageTab(), _buildBooksTab(), _buildStudentsTab()];

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Thư viện')),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Quản lý'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'DS Sách'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Sinh viên'),
        ],
      ),
    );
  }
}
