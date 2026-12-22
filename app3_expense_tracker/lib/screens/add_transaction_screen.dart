import 'package:material_ui/material_ui.dart';

import '../models/money.dart';
import '../models/transaction.dart';
import '../widgets/amount_field.dart';
import '../widgets/style.dart';
import '../widgets/transaction_choices.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _title = TextEditingController();
  TransactionType _type = TransactionType.expense;
  Category? _category;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final day = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (mounted && day != null) setState(() => _date = day);
  }

  void _chooseType(TransactionType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      if (!type.categories.contains(_category)) _category = null;
    });
  }

  void _save() {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final errors = _form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && errors.first.mounted) {
          Scrollable.ensureVisible(errors.first.context, alignment: 0.35);
        }
      });
      return;
    }
    _saving = true;
    Navigator.pop(
      context,
      Transaction(
        title: _title.text,
        kobo: parseKobo(_amount.text)!,
        category: _category!,
        type: _type,
        date: _date,
      ),
    );
  }

  Widget _header() => ColoredBox(
    color: paleBlue,
    child: SafeArea(
      bottom: false,
      left: false,
      right: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(pageInset, 6, pageInset, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.arrow_back, color: navy),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'Add transaction',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AmountField(controller: _amount),
          ],
        ),
      ),
    ),
  );

  Widget _dateField() => Semantics(
    button: true,
    child: InkWell(
      key: const Key('date'),
      onTap: _pickDate,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${_date.day} ${months[_date.month - 1]} ${_date.year}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.calendar_today_outlined, color: navy),
          ],
        ),
      ),
    ),
  );

  Widget _details() {
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.fromLTRB(pageInset, 24, pageInset, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TransactionChoices<TransactionType>(
            segmented: true,
            options: TransactionType.values,
            label: (t) => t.label,
            value: _type,
            onSelect: _chooseType,
          ),
          const SizedBox(height: 24),
          const Text('Title', style: label),
          TextFormField(
            key: const Key('title'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: _type == TransactionType.income
                  ? 'e.g. Monthly allowance'
                  : 'e.g. Jollof rice',
              errorMaxLines: 3,
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: border),
              ),
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (text) =>
                text == null || text.trim().isEmpty ? 'Enter a title.' : null,
          ),
          const SizedBox(height: 22),
          CategoryField(
            key: ValueKey(_type),
            type: _type,
            initialValue: _category,
            onSelect: (category) {
              FocusScope.of(context).unfocus();
              _category = category;
            },
          ),
          const SizedBox(height: 24),
          const Text('Date', style: label),
          _dateField(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_header(), _details()],
                ),
              ),
            ),
          ),
          PrimaryAction('Save transaction', _save),
        ],
      ),
    ),
  );
}
