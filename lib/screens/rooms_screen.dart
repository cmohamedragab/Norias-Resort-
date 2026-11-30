import 'package:flutter/material.dart';
import '../data/room_data.dart';
import '../data/room_status.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  String selectedBuilding = 'A';
  String selectedFloor = 'Ground';

  final Map<String, RoomStatus> roomStatuses = {};

  RoomStatus getStatus(String roomNumber) {
    return roomStatuses[roomNumber] ?? RoomStatus.available;
  }

  List<String> get floors {
    return noriasRooms
        .where((room) => room.building == selectedBuilding)
        .map((room) => room.floor)
        .toSet()
        .toList();
  }

  List<Room> get filteredRooms {
    return noriasRooms.where((room) {
      return room.building == selectedBuilding &&
          room.floor == selectedFloor;
    }).toList();
  }

  void changeRoomStatus(Room room) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'الغرفة ${room.number}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('نوع الغرفة: ${roomTypeName(room.type)}'),
              const SizedBox(height: 20),
              const Text(
                'اختار حالة الغرفة',
                style: TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 15),
              ...RoomStatus.values.map((status) {
                return ListTile(
                  leading: Icon(status.icon, color: status.color),
                  title: Text(status.arabicName),
                  onTap: () {
                    setState(() {
                      roomStatuses[room.number] = status;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  String roomTypeName(String type) {
    switch (type) {
      case 'Single':
        return 'فردي';
      case 'Double':
        return 'دبل';
      case 'Triple':
        return 'ثلاثي';
      case 'Suite':
        return 'سويت';
      default:
        return type;
    }
  }

  String floorName(String floor) {
    switch (floor) {
      case 'Ground':
        return 'الدور الأرضي';
      case 'Second':
        return 'الدور الثاني';
      case 'Third':
        return 'الدور الثالث';
      default:
        return floor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rooms = filteredRooms;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        title: const Text('إدارة الغرف'),
        backgroundColor: const Color(0xFF087E9B),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Building selection
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: _selectionCard(
                    title: 'المبنى',
                    value: selectedBuilding,
                    items: ['A', 'B'],
                    onChanged: (value) {
                      setState(() {
                        selectedBuilding = value!;
                        selectedFloor = floors.first;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _selectionCard(
                    title: 'الدور',
                    value: selectedFloor,
                    items: floors,
                    onChanged: (value) {
                      setState(() {
                        selectedFloor = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Status summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RoomStatus.values.map((status) {
                final count = noriasRooms
                    .where((room) => getStatus(room.number) == status)
                    .length;

                return _statusSummary(
                  status.arabicName,
                  count,
                  status.color,
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // Floor title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'مبنى $selectedBuilding - ${floorName(selectedFloor)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Rooms grid
          Expanded(
            child: rooms.isEmpty
                ? const Center(
                    child: Text('لا توجد غرف في هذا الدور'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.25,
                    ),
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      final status = getStatus(room.number);

                      return InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => changeRoomStatus(room),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: status.color,
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  status.icon,
                                  color: status.color,
                                  size: 30,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  room.number,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(roomTypeName(room.type)),
                                const SizedBox(height: 4),
                                Text(
                                  status.arabicName,
                                  style: TextStyle(
                                    color: status.color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _selectionCard({
    required String title,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12)),
            DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: const SizedBox(),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusSummary(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text('$title: $count'),
        ],
      ),
    );
  }
}