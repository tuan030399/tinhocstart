import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import './account_screen.dart';

class WorkScreen extends StatefulWidget {
  const WorkScreen({super.key});

  @override
  _WorkScreenState createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text('Công Việc', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0068FF),
        automaticallyImplyLeading: false, // Hide back button
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline_rounded, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              'Chưa có công việc nào',
              style: GoogleFonts.montserrat(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement Add new job functionality
        },
        backgroundColor: const Color(0xFF0068FF),
        child: const Icon(Icons.add, color: Colors.white),
        shape: const CircleBorder(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildBottomNavItem(icon: Icons.refresh, label: 'Làm Mới', onPressed: () {}),
            _buildBottomNavItem(icon: Icons.filter_alt, label: 'Bộ Lọc', onPressed: () {}),
            const SizedBox(width: 40), // The space for the FAB
            _buildBottomNavItem(icon: Icons.bar_chart, label: 'Thống Kê', onPressed: () {}),
            _buildBottomNavItem(icon: Icons.person, label: 'Tài Khoản', onPressed: () {
               Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AccountScreen()));
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({required IconData icon, required String label, required VoidCallback onPressed}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(icon: Icon(icon), onPressed: onPressed, color: Colors.grey[700]),
        Text(label, style: GoogleFonts.montserrat(fontSize: 10, color: Colors.grey[700])),
      ],
    );
  }
}
