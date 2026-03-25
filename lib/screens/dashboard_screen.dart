import 'dart:math';

import 'package:flutter/material.dart';
import 'package:panda_budget_tracker/models/budget_entry.dart';
import 'package:panda_budget_tracker/services/storage_service.dart';
import 'package:panda_budget_tracker/widgets/entry_tile.dart';
import 'package:panda_budget_tracker/widgets/metric_card.dart';
import 'package:panda_budget_tracker/widgets/panda_logo.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.username});

  final String username;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<BudgetEntry> _entries;
  late double _monthlyBudget;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _entries = StorageService.instance.getEntries();
    _monthlyBudget = StorageService.instance.getMonthlyBudget();
    setState(() {});
  }

  double get income => _entries.where((e) => e.type == 'income').fold(0, (s, e) => s + e.amount);
  double get expenses => _entries.where((e) => e.type == 'expense').fold(0, (s, e) => s + e.amount);
  double get balance => income - expenses;
  double get remaining => _monthlyBudget - expenses;

  Future<void> _deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await StorageService.instance.saveEntries(_entries);
    _load();
  }

  Future<void> _showAddEntrySheet() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String type = 'expense';
    String category = 'Food';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF090909),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(child: PandaLogo(size: 72, showWordmark: false)),
                    const SizedBox(height: 12),
                    const Text('Add entry', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Amount'),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) return Colors.white;
                          return const Color(0xFF111111);
                        }),
                        foregroundColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) return Colors.black;
                          return Colors.white;
                        }),
                      ),
                      segments: const [
                        ButtonSegment(value: 'expense', label: Text('Expense')),
                        ButtonSegment(value: 'income', label: Text('Income')),
                      ],
                      selected: {type},
                      onSelectionChanged: (selection) {
                        modalSetState(() => type = selection.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      dropdownColor: const Color(0xFF111111),
                      initialValue: category,
                      items: const ['Food', 'Bills', 'Transport', 'Shopping', 'Salary', 'Freelance', 'Health', 'Other']
                          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) modalSetState(() => category = value);
                      },
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final amount = double.tryParse(amountController.text.trim());
                          final title = titleController.text.trim();
                          if (title.isEmpty || amount == null) return;

                          final entry = BudgetEntry(
                            id: DateTime.now().microsecondsSinceEpoch.toString(),
                            title: title,
                            amount: amount,
                            type: type,
                            category: category,
                            date: DateTime.now(),
                          );
                          _entries.insert(0, entry);
                          await StorageService.instance.saveEntries(_entries);
                          if (context.mounted) Navigator.pop(context);
                          _load();
                        },
                        child: const Text('Save locally'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topCategory = _entries.where((e) => e.type == 'expense').fold<Map<String, double>>({}, (map, entry) {
      map.update(entry.category, (value) => value + entry.amount, ifAbsent: () => entry.amount);
      return map;
    });

    String categoryLeader = '—';
    if (topCategory.isNotEmpty) {
      final winner = topCategory.entries.reduce((a, b) => a.value > b.value ? a : b);
      categoryLeader = winner.key;
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEntrySheet,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Row(
                children: [
                  const PandaLogo(size: 52, showWordmark: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, ${widget.username}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const Text('Track everything offline.', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Net balance', style: TextStyle(color: Colors.black54)),
                    const SizedBox(height: 8),
                    Text(
                      '₱${balance.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.black, fontSize: 34, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: (_monthlyBudget <= 0) ? 0 : min(expenses / _monthlyBudget, 1),
                        backgroundColor: Colors.black12,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Monthly budget: ₱${_monthlyBudget.toStringAsFixed(0)} • Remaining: ₱${remaining.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  MetricCard(label: 'Income', value: '₱${income.toStringAsFixed(2)}'),
                  MetricCard(label: 'Expenses', value: '₱${expenses.toStringAsFixed(2)}'),
                  MetricCard(label: 'Top expense', value: categoryLeader, subtle: true),
                  MetricCard(label: 'Entries', value: '${_entries.length}', subtle: true),
                ],
              ),
              const SizedBox(height: 22),
              const Text('Recent activity', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (_entries.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Text('No entries yet. Add your first expense or income.'),
                )
              else
                ..._entries.map(
                  (entry) => EntryTile(
                    entry: entry,
                    onDelete: () => _deleteEntry(entry.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
