import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class slotitem {
  String label;
  bool isbreak;
  bool isavailable;

  slotitem({
    required this.label,
    this.isbreak = false,
    this.isavailable = true,
  });
}

class addschedule extends StatefulWidget {
  const addschedule({super.key});

  @override
  State<addschedule> createState() => addschedulestate();
}

class addschedulestate extends State<addschedule> {
  DateTime? selecteddate;
  String selectedstarttime = '10:00 AM';
  String selectedendtime = '09:00 PM';
  String selectedbreaktime = '01:00 PM - 02:00 PM';
  final TextEditingController feecontroller = TextEditingController(text: '500');

  final List<String> timeslots = [
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
    '07:00 PM',
    '08:00 PM',
    '09:00 PM',
    '10:00 PM',
  ];

  final List<String> breakoptions = [
    'None',
    '01:00 PM - 02:00 PM',
    '02:00 PM - 03:00 PM',
  ];

  List<slotitem> slots = [];

  @override
  void initState() {
    super.initState();
    generateslots();
  }

  @override
  void dispose() {
    feecontroller.dispose();
    super.dispose();
  }

  int parsetominutes(String timestr) {
    DateFormat format = DateFormat('hh:mm a');
    DateTime dt = format.parse(timestr);
    return dt.hour * 60 + dt.minute;
  }

  String formattimeminutes(int totalminutes) {
    int hour = (totalminutes ~/ 60) % 24;
    int minute = totalminutes % 60;
    String period = hour >= 12 ? 'PM' : 'AM';
    int formattedhour = hour % 12;
    if (formattedhour == 0) formattedhour = 12;
    return '${formattedhour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  void generateslots() {
    int startminutes = parsetominutes(selectedstarttime);
    int endminutes = parsetominutes(selectedendtime);

    int breakstart = -1;
    int breakend = -1;

    if (selectedbreaktime == '01:00 PM - 02:00 PM') {
      breakstart = 13 * 60;
      breakend = 14 * 60;
    } else if (selectedbreaktime == '02:00 PM - 03:00 PM') {
      breakstart = 14 * 60;
      breakend = 15 * 60;
    }

    List<slotitem> newslots = [];

    if (startminutes < endminutes) {
      int current = startminutes;
      while (current + 30 <= endminutes) {
        String slotlabel = '${formattimeminutes(current)} - ${formattimeminutes(current + 30)}';
        bool isbreak = (breakstart != -1 && current >= breakstart && current < breakend);

        newslots.add(
          slotitem(
            label: slotlabel,
            isbreak: isbreak,
            isavailable: !isbreak,
          ),
        );
        current += 30;
      }
    }

    setState(() {
      slots = newslots;
    });
  }

  void pickdate() async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selecteddate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selecteddate = picked;
      });
    }
  }

  void showslotpopup(int index) {
    slotitem item = slots[index];
    bool tempavailable = item.isavailable;
    bool tempbreak = item.isbreak;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setmodalstate) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configure Slot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.lightBlue[400],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    activeColor: Colors.blue,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available for booking'),
                    value: tempavailable,
                    onChanged: (val) {
                      setmodalstate(() {
                        tempavailable = val;
                        if (!tempavailable) {
                          tempbreak = false;
                        }
                      });
                    },
                  ),
                  SwitchListTile(
                    activeColor: Colors.orange,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as Break Time'),
                    value: tempbreak,
                    onChanged: tempavailable
                        ? (val) {
                      setmodalstate(() {
                        tempbreak = val;
                      });
                    }
                    : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          item.isavailable = tempavailable;
                          item.isbreak = tempavailable ? tempbreak : false;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Save Slot'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration dropdowninputdecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.lightBlue[100]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.lightBlue[100]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.lightBlue[400]!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String datetext = selecteddate == null
        ? 'Select date'
        : DateFormat('dd MMM yyyy').format(selecteddate!);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          'Add Schedule',
          style: TextStyle(
            color: Colors.black,
            fontSize: 25,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Date',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: pickdate,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.lightBlue[100]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      datetext,
                      style: const TextStyle(fontSize: 15, color: Colors.blue),
                    ),
                    const Icon(Icons.calendar_today_outlined, color: Colors.blue, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Start Time',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedstarttime,
                        decoration: dropdowninputdecoration(),
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
                        items: timeslots.map((time) {
                          return DropdownMenuItem<String>(
                            value: time,
                            child: Text(time, style: const TextStyle(fontSize: 14, color: Colors.blue)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              selectedstarttime = val;
                            });
                            generateslots();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'End Time',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedendtime,
                        decoration: dropdowninputdecoration(),
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
                        items: timeslots.map((time) {
                          return DropdownMenuItem<String>(
                            value: time,
                            child: Text(time, style: const TextStyle(fontSize: 14, color: Colors.blue)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              selectedendtime = val;
                            });
                            generateslots();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Break Time (Optional)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedbreaktime,
              decoration: dropdowninputdecoration(),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
              items: breakoptions.map((option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option, style: const TextStyle(fontSize: 14, color: Colors.blue)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    selectedbreaktime = val;
                  });
                  generateslots();
                }
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Consultation Fee (₹)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: feecontroller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.lightBlue[100]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.lightBlue[100]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.lightBlue[400]!),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Schedule Slots',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                TextButton.icon(
                  onPressed: generateslots,
                  icon: const Icon(Icons.refresh, size: 16, color: Colors.blue),
                  label: const Text('Reset Slots', style: TextStyle(color: Colors.blue, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(slots.length, (index) {
                slotitem item = slots[index];
                Color chipbgcolor = Colors.white;
                Color chipbordercolor = Colors.lightBlue[100]!;
                Color textcolor = Colors.blue;

                if (!item.isavailable) {
                  chipbgcolor = Colors.grey.shade200;
                  chipbordercolor = Colors.grey.shade300;
                  textcolor = Colors.grey;
                } else if (item.isbreak) {
                  chipbgcolor = const Color(0xFFFFF3E0);
                  chipbordercolor = Colors.orange.shade300;
                  textcolor = Colors.deepOrange;
                }

                return InkWell(
                  onTap: () {
                    showslotpopup(index);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: chipbgcolor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: chipbordercolor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.isbreak ? Icons.free_breakfast : Icons.schedule,
                          size: 14,
                          color: textcolor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textcolor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue[400],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Schedule Saved Successfully!'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                },
                child: const Text(
                  'Save Schedule',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}