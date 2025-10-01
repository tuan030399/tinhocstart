import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _channelNameController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final Color zaloBlue = const Color(0xFF0068FF);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {}); // Rebuild to show/hide FAB
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _channelNameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _showChannelDialog({DocumentSnapshot? channel}) {
    final isEditing = channel != null;
    if (isEditing) {
      _channelNameController.text = (channel.data() as Map<String, dynamic>)['name'];
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Sửa Tên Kênh' : 'Tạo Kênh Mới', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: TextField(
          controller: _channelNameController,
          decoration: const InputDecoration(hintText: "Nhập tên kênh", border: OutlineInputBorder()),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              if (_channelNameController.text.isNotEmpty) {
                if (isEditing) {
                  FirebaseFirestore.instance.collection('channels').doc(channel.id).update({'name': _channelNameController.text.trim()});
                } else {
                  FirebaseFirestore.instance.collection('channels').add({'name': _channelNameController.text.trim(), 'createdAt': Timestamp.now()});
                }
                _channelNameController.clear();
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: zaloBlue),
            child: Text(isEditing ? 'Lưu' : 'Tạo', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).then((_) => _channelNameController.clear());
  }

   void _showApproveUserDialog(DocumentSnapshot user) {
    String? selectedChannelId;
    final _formKey = GlobalKey<FormState>();

    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Duyệt & Cấu hình', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            content: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _displayNameController,
                    decoration: const InputDecoration(labelText: 'Tên Danh Bạ', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty ? 'Vui lòng nhập tên' : null,
                  ),
                  const SizedBox(height: 20),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('channels').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      var channels = snapshot.data!.docs.map((doc) {
                        return DropdownMenuItem(
                          value: doc.id,
                          child: Text((doc.data() as Map<String, dynamic>)['name']),
                        );
                      }).toList();
                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Chọn Kênh', border: OutlineInputBorder()),
                        items: channels,
                        onChanged: (value) => selectedChannelId = value,
                        validator: (value) => value == null ? 'Vui lòng chọn kênh' : null,
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final selectedChannelDoc = await FirebaseFirestore.instance.collection('channels').doc(selectedChannelId).get();
                    final selectedChannelName = (selectedChannelDoc.data() as Map<String, dynamic>)['name'];

                    FirebaseFirestore.instance.collection('users').doc(user.id).update({
                      'role': 'user',
                      'displayName': _displayNameController.text.trim(),
                      'channelId': selectedChannelId,
                      'channelName': selectedChannelName,
                      'isHidden': false,
                    });
                    _displayNameController.clear();
                    Navigator.of(context).pop();
                  }
                },
                 style: ElevatedButton.styleFrom(backgroundColor: zaloBlue),
                child: const Text('Xác Nhận', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        }).then((_) => _displayNameController.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text('Bảng Điều Khiển', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: zaloBlue,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.lightBlue[200], 
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w500),
          tabs: const [Tab(text: 'Kênh'), Tab(text: 'Nhân Viên'), Tab(text: 'Duyệt')],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginScreen()), (Route<dynamic> route) => false)),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildChannelsTab(), _buildEmployeesTab(), _buildApprovalTab()],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: () => _showChannelDialog(),
              backgroundColor: zaloBlue,
              splashColor: Colors.lightBlue,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildEmptyView(String message, IconData icon) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
  }

  // Tab Builders
  Widget _buildChannelsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('channels').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyView('Chưa có kênh nào. \nNhấn nút + để tạo kênh mới.', Icons.workspaces_outline);

        return ListView.builder(
          padding: const EdgeInsets.all(12.0), itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final channel = snapshot.data!.docs[index];
            final channelData = channel.data() as Map<String, dynamic>;
            final createdAt = (channelData['createdAt'] as Timestamp).toDate();
            final formattedDate = DateFormat('dd/MM/yyyy, HH:mm').format(createdAt);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.storefront, color: zaloBlue),
                ),
                title: Text(channelData['name'], style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 17)),
                subtitle: Text('Tạo lúc: $formattedDate', style: GoogleFonts.montserrat(color: Colors.grey[600])),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_note, color: Colors.blueGrey, size: 28),
                  onPressed: () => _showChannelDialog(channel: channel),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmployeesTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'user').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyView('Chưa có nhân viên nào.', Icons.people_outline);

        return ListView.builder(
          padding: const EdgeInsets.all(12.0), itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final user = snapshot.data!.docs[index];
            final userData = user.data() as Map<String, dynamic>;
            bool isHidden = userData['isHidden'] ?? false;
            String displayName = userData['displayName'] ?? 'Chưa có tên';
            String initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

            return Opacity(
              opacity: isHidden ? 0.6 : 1.0,
              child: Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: CircleAvatar(
                    backgroundColor: isHidden ? Colors.grey : zaloBlue,
                    child: Text(initial, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  title: Text(displayName, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 17, decoration: isHidden ? TextDecoration.lineThrough : TextDecoration.none)),
                  subtitle: Text(
                    'Kênh: ${userData['channelName'] ?? 'N/A'}\nEmail: ${userData['email'] ?? 'N/A'}'
                  ),
                   trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _displayNameController.text = userData['displayName'] ?? '';
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Đổi Tên Danh Bạ'),
                            content: TextField(controller: _displayNameController, autofocus: true, decoration: const InputDecoration(border: OutlineInputBorder())),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
                              ElevatedButton(onPressed: () {
                                  FirebaseFirestore.instance.collection('users').doc(user.id).update({'displayName': _displayNameController.text.trim()});
                                  Navigator.of(context).pop();
                                }, 
                                style: ElevatedButton.styleFrom(backgroundColor: zaloBlue),
                                child: const Text('Lưu', style: TextStyle(color: Colors.white))),
                            ],
                          )).then((_) => _displayNameController.clear());
                      } else if (value == 'toggle_hide') {
                        FirebaseFirestore.instance.collection('users').doc(user.id).update({'isHidden': !isHidden});
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(value: 'edit', child: Text('Đổi tên danh bạ')),
                      PopupMenuItem<String>(value: 'toggle_hide', child: Text(isHidden ? 'Hiện nhân viên' : 'Ẩn nhân viên')),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildApprovalTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'pending').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyView('Không có tài khoản nào chờ duyệt.', Icons.person_add_disabled_outlined);

        return ListView.builder(
          padding: const EdgeInsets.all(12.0), itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final user = snapshot.data!.docs[index];
            final userData = user.data() as Map<String, dynamic>;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.person_add_alt_1_outlined, color: Colors.amber[800]),
                ),
                title: Text(userData['email'] ?? 'N/A', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 16)),
                trailing: ElevatedButton.icon(
                  onPressed: () => _showApproveUserDialog(user),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Duyệt'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.green[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
