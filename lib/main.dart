import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Exam Task',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color(0xFFB487F0)),
        useMaterial3: true,
      ),
      home: const ExamListScreen(),
    );
  }
}

// --- ЭКРАН 1: Экзаменационная задача (список, поле ввода, ADD / EDIT / DELETE / CLEAR) ---
class ExamListScreen extends StatefulWidget {
  const ExamListScreen({super.key});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _items = [];
  int? _selectedIndex;

  // ADD: добавляет содержимое поля ввода с пометкой " (new)"
  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _items.add('$text (new)');
      _controller.clear();
      _selectedIndex = null;
    });
  }

  // EDIT: добавляет содержимое поля ввода с пометкой " (edited)" в список
  void _editItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _items.add('$text (edited)');
      _controller.clear();
      _selectedIndex = null;
    });
  }

  // DELETE: удаляет выбранный ранее элемент из списка
  void _deleteItem() {
    if (_selectedIndex == null || _selectedIndex! >= _items.length) return;

    setState(() {
      _items.removeAt(_selectedIndex!);
      _controller.clear();
      _selectedIndex = null;
    });
  }

  // CLEAR: полностью очищает список
  void _clearList() {
    setState(() {
      _items.clear();
      _controller.clear();
      _selectedIndex = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Список (Exam Task)'),
        actions: [
          // Кнопка перехода на второй экран через Navigator.push
          IconButton(
            tooltip: 'Открыть FutureBuilder',
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SummaryScreen(itemsSnapshot: List.from(_items)),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Введите текст',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // Кнопки ADD, EDIT, DELETE, CLEAR
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(onPressed: _addItem, child: const Text('ADD')),
                ElevatedButton(onPressed: _editItem, child: const Text('EDIT')),
                ElevatedButton(
                  onPressed: _deleteItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade100,
                    foregroundColor: Colors.red.shade900,
                  ),
                  child: const Text('DELETE'),
                ),
                OutlinedButton(onPressed: _clearList, child: const Text('CLEAR')),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            // Список элементов
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Список пуст'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedIndex;
                        return Card(
                          color: isSelected ? Colors.deepPurple.shade50 : null,
                          child: ListTile(
                            title: Text(_items[index]),
                            selected: isSelected,
                            onTap: () {
                              // При щелчке элемент отображается в поле ввода
                              setState(() {
                                _selectedIndex = index;
                                _controller.text = _items[index];
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ЭКРАН 2: демонстрация FutureBuilder и Navigator.pop ---
class SummaryScreen extends StatefulWidget {
  final List<String> itemsSnapshot;

  const SummaryScreen({super.key, required this.itemsSnapshot});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late Future<List<String>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _loadSummary();
  }

  Future<List<String>> _loadSummary() async {
    await Future.delayed(const Duration(seconds: 2));
    return widget.itemsSnapshot;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Сводка (FutureBuilder)'),
      ),
      body: FutureBuilder<List<String>>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Загрузка данных...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }

          final loadedItems = snapshot.data ?? [];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Всего элементов в списке: ${loadedItems.length}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: loadedItems.length,
                    itemBuilder: (context, index) => ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(loadedItems[index]),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Назад'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
