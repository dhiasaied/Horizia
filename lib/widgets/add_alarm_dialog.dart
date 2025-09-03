import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/alarm.dart';

class AddAlarmDialog extends StatefulWidget {
  final Alarm? alarm;

  const AddAlarmDialog({super.key, this.alarm});

  @override
  State<AddAlarmDialog> createState() => _AddAlarmDialogState();
}

class _AddAlarmDialogState extends State<AddAlarmDialog> {
  late TimeOfDay _selectedTime;
  late List<bool> _weekdays;
  late String _selectedSound;
  late bool _vibration;
  late int _snoozeMinutes;
  late String _label;
  late TextEditingController _labelController;

  final List<String> _sounds = [
    'default',
    'gentle',
    'upbeat',
    'nature',
    'classic',
    'digital',
  ];

  final List<int> _snoozeOptions = [0, 5, 10, 15, 30];

  @override
  void initState() {
    super.initState();
    
    if (widget.alarm != null) {
      _selectedTime = widget.alarm!.time;
      _weekdays = List.from(widget.alarm!.weekdays);
      _selectedSound = widget.alarm!.sound;
      _vibration = widget.alarm!.vibration;
      _snoozeMinutes = widget.alarm!.snoozeMinutes;
      _label = widget.alarm!.label;
    } else {
      _selectedTime = TimeOfDay.now();
      _weekdays = [false, false, false, false, false, false, false];
      _selectedSound = 'default';
      _vibration = true;
      _snoozeMinutes = 5;
      _label = '';
    }
    
    _labelController = TextEditingController(text: _label);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
                         // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.alarm_add,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.alarm != null ? 'Edit Alarm' : 'New Alarm',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
                         // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Time selector
                    _buildTimeSelector(),
                    const SizedBox(height: 24),
                    
                    // Weekdays
                    _buildWeekdaysSelector(),
                    const SizedBox(height: 24),
                    
                    // Label
                    _buildLabelField(),
                    const SizedBox(height: 24),
                    
                    // Options
                    _buildOptionsSection(),
                  ],
                ),
              ),
            ),
            
                         // Action buttons
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveAlarm,
                      child: Text(widget.alarm != null ? 'Edit' : 'Create'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _selectTime,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekdaysSelector() {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repeat',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: weekdays.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            final isSelected = _weekdays[index];
            
            return Expanded(
              child: GestureDetector(
                onTap: () => _toggleWeekday(index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        day[0],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected 
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        day,
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected 
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLabelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Label (optional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _labelController,
          decoration: InputDecoration(
                         hintText: 'Ex: Wake up, Meditation, Break...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            prefixIcon: const Icon(Icons.label),
          ),
          onChanged: (value) => _label = value,
        ),
      ],
    );
  }

  Widget _buildOptionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Options',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Vibration
        SwitchListTile(
          title: const Text('Vibration'),
                     subtitle: const Text('Vibrate when triggered'),
          value: _vibration,
          onChanged: (value) => setState(() => _vibration = value),
          secondary: const Icon(Icons.vibration),
        ),
        
                 // Sound
        ListTile(
                     title: const Text('Sound'),
          subtitle: Text(_selectedSound),
          leading: const Icon(Icons.music_note),
          trailing: const Icon(Icons.arrow_drop_down),
          onTap: _showSoundSelector,
        ),
        
        // Snooze
        ListTile(
          title: const Text('Snooze'),
                      subtitle: Text(_snoozeMinutes == 0 ? 'Disabled' : '${_snoozeMinutes} minutes'),
          leading: const Icon(Icons.snooze),
          trailing: const Icon(Icons.arrow_drop_down),
          onTap: _showSnoozeSelector,
        ),
      ],
    );
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  void _toggleWeekday(int index) {
    setState(() {
      _weekdays[index] = !_weekdays[index];
    });
  }

  void _showSoundSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _buildSelector(
                 'Choose a sound',
        _sounds,
        _sounds.indexOf(_selectedSound),
        (index) => setState(() => _selectedSound = _sounds[index]),
      ),
    );
  }

  void _showSnoozeSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _buildSelector(
                  'Snooze delay',
        _snoozeOptions.map((minutes) => 
            minutes == 0 ? 'Disabled' : '$minutes minutes').toList(),
        _snoozeOptions.indexOf(_snoozeMinutes),
        (index) => setState(() => _snoozeMinutes = _snoozeOptions[index]),
      ),
    );
  }

  Widget _buildSelector(String title, List<String> options, int selectedIndex, Function(int) onSelect) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ...options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            return ListTile(
              title: Text(option),
              trailing: selectedIndex == index 
                  ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () {
                onSelect(index);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  void _saveAlarm() {
    final alarm = Alarm(
      id: widget.alarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      time: _selectedTime,
      weekdays: _weekdays,
      sound: _selectedSound,
      vibration: _vibration,
      isEnabled: widget.alarm?.isEnabled ?? true,
      snoozeMinutes: _snoozeMinutes,
      label: _labelController.text.trim(),
      lastTriggered: widget.alarm?.lastTriggered,
    );
    
    Navigator.pop(context, alarm);
  }
}
