// lib/screens/date_plan_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DatePlanScreen extends StatefulWidget {
  const DatePlanScreen({super.key});
  @override
  State<DatePlanScreen> createState() => _DatePlanScreenState();
}

class _DatePlanScreenState extends State<DatePlanScreen> {
  List _plans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    try {
      final data = await ApiService.getPlans();
      setState(() { _plans = data; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _addPlan() async {
    final titleCtrl = TextEditingController();
    DateTime? startDate;
    DateTime? endDate;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: EdgeInsets.only(
              left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('新增约会计划', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: titleCtrl,
              decoration: _inputDeco('约会标题（如：周末去海边）'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(startDate == null ? '开始日期' : _fmt(startDate!)),
                onPressed: () async {
                  final d = await showDatePicker(context: ctx,
                    initialDate: DateTime.now(), firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (d != null) setBS(() => startDate = d);
                },
              )),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(endDate == null ? '结束日期' : _fmt(endDate!)),
                onPressed: () async {
                  final d = await showDatePicker(context: ctx,
                    initialDate: startDate ?? DateTime.now(),
                    firstDate: startDate ?? DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (d != null) setBS(() => endDate = d);
                },
              )),
            ]),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || startDate == null) return;
                await ApiService.createPlan(
                    titleCtrl.text.trim(), _fmt(startDate!), endDate != null ? _fmt(endDate!) : '');
                if (ctx.mounted) Navigator.pop(ctx);
                _loadPlans();
              },
              child: const Text('添加'),
            )),
          ]),
        ),
      ),
    );
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('约会计划 📅', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFFFF5F7),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF6B8A),
        onPressed: _addPlan,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B8A)))
          : _plans.isEmpty
              ? _emptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _plans.length,
                  itemBuilder: (_, i) => _PlanCard(
                    plan: _plans[i],
                    onDelete: () async {
                      await ApiService.deletePlan(_plans[i]['_id']);
                      _loadPlans();
                    },
                  ),
                ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('📭', style: TextStyle(fontSize: 48)),
      const SizedBox(height: 12),
      Text('还没有约会计划\n点击 + 添加第一个', textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[500], fontSize: 15)),
    ]),
  );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true, fillColor: Colors.grey[100],
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );
}

class _PlanCard extends StatefulWidget {
  final Map plan;
  final VoidCallback onDelete;
  const _PlanCard({required this.plan, required this.onDelete});
  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  List _tasks = [];
  bool _expanded = false;
  bool _loadingTasks = false;
  final _taskCtrl = TextEditingController();

  Future<void> _loadTasks() async {
    setState(() => _loadingTasks = true);
    try {
      final data = await ApiService.getTasks(widget.plan['_id']);
      setState(() { _tasks = data; _loadingTasks = false; });
    } catch (_) { setState(() => _loadingTasks = false); }
  }

  Future<void> _addTask() async {
    if (_taskCtrl.text.trim().isEmpty) return;
    await ApiService.createTask(widget.plan['_id'], _taskCtrl.text.trim(), '');
    _taskCtrl.clear();
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Column(children: [
        ListTile(
          title: Text(widget.plan['title'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${widget.plan['startDate']}${widget.plan['endDate']?.isNotEmpty == true ? ' ~ ${widget.plan['endDate']}' : ''}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              icon: Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.grey),
              onPressed: () {
                setState(() => _expanded = !_expanded);
                if (_expanded) _loadTasks();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: widget.onDelete,
            ),
          ]),
        ),
        if (_expanded) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                Expanded(child: TextField(
                  controller: _taskCtrl,
                  decoration: InputDecoration(
                    hintText: '添加任务...',
                    filled: true, fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _addTask(),
                )),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _addTask,
                  icon: const Icon(Icons.send, color: Color(0xFFFF6B8A)),
                ),
              ]),
              const SizedBox(height: 8),
              if (_loadingTasks)
                const CircularProgressIndicator(color: Color(0xFFFF6B8A))
              else
                ..._tasks.map((t) => CheckboxListTile(
                  value: t['done'] ?? false,
                  title: Text(t['text'] ?? '',
                      style: TextStyle(
                        decoration: (t['done'] ?? false) ? TextDecoration.lineThrough : null,
                        color: (t['done'] ?? false) ? Colors.grey : null,
                      )),
                  subtitle: (t['done'] ?? false) && (t['doneBy'] ?? '').isNotEmpty
                      ? Text('${t['doneBy']} 完成', style: const TextStyle(fontSize: 12))
                      : null,
                  activeColor: const Color(0xFFFF6B8A),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  secondary: IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                    onPressed: () async {
                      await ApiService.deleteTask(t['_id']);
                      _loadTasks();
                    },
                  ),
                  onChanged: (_) async {
                    await ApiService.toggleTask(t['_id']);
                    _loadTasks();
                  },
                )),
            ]),
          ),
        ],
      ]),
    );
  }
}
