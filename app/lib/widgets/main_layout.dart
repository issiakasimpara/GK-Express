import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';
import '../models/parcel.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';
import '../services/notification_service.dart';
import '../widgets/in_app_notification.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  List<Parcel> _parcels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadParcels();
    _initializeSocket();
  }

  void _initializeSocket() {
    // Connect to Socket.IO
    SocketService.connect();
    
    // Listen for new parcels
    SocketService.onNewParcel((data) async {
      print('📬 New parcel notification received: $data');
      
      // Show in-app notification
      if (mounted) {
        InAppNotification.show(
          context,
          title: '📦 Nouveau Colis Reçu !',
          message: 'De ${data['originOfficeId'] ?? 'Inconnu'} → ${data['destination'] ?? ''}\nExpéditeur: ${data['senderName'] ?? 'Inconnu'}',
          icon: Icons.local_shipping_rounded,
          color: const Color(0xFF10B981),
        );
      }
      
      // Also try system notification (may not work on Windows)
      try {
        await NotificationService.showNewParcelNotification(
          parcelId: data['parcelId'] ?? '',
          senderName: data['senderName'] ?? 'Inconnu',
          originOffice: data['originOfficeId'] ?? '',
          destination: data['destination'] ?? '',
        );
      } catch (e) {
        print('System notification failed: $e');
      }
      
      // Reload parcels to show the new one
      _loadParcels();
    });
  }

  @override
  void dispose() {
    SocketService.disconnect();
    super.dispose();
  }

  Future<void> _loadParcels() async {
    setState(() => _isLoading = true);
    final parcels = await ApiService.fetchParcels();
    setState(() {
      _parcels = parcels;
      _isLoading = false;
    });
  }

  void _addParcel(Parcel parcel) {
    setState(() {
      _parcels.insert(0, parcel);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(parcels: _parcels, isLoading: _isLoading),
      HomeScreen(
        parcels: _parcels,
        isLoading: _isLoading,
        onParcelAdded: _addParcel,
        onRefresh: _loadParcels,
      ),
      const Center(child: Text('Messages (Bientôt)', style: TextStyle(fontSize: 18, color: Colors.grey))),
      const Center(child: Text('Utilisateurs (Bientôt)', style: TextStyle(fontSize: 18, color: Colors.grey))),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              selectedIconTheme: const IconThemeData(
                color: Color(0xFF0066CC),
                size: 28,
              ),
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFF0066CC),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedIconTheme: IconThemeData(
                color: Colors.grey.shade600,
                size: 24,
              ),
              unselectedLabelTextStyle: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0066CC), Color(0xFF0052A3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0066CC).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_shipping_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'GK Express',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: Text('Tableau de bord'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded),
                  label: Text('Colis'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(Icons.chat_bubble_rounded),
                  label: Text('Messages'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: Text('Utilisateurs'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text('Paramètres'),
                ),
              ],
              trailing: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.person_rounded, color: Colors.grey.shade700, size: 24),
                          const SizedBox(height: 4),
                          Text(
                            AuthService.currentUser?.fullName.split(' ').first ?? 'User',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            AuthService.currentUser?.role == 'boss' ? 'Boss' : 'Agent',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    IconButton(
                      onPressed: () async {
                        await AuthService.logout();
                        if (context.mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                          );
                        }
                      },
                      icon: Icon(Icons.logout_rounded, color: Colors.red.shade400),
                      tooltip: 'Déconnexion',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: screens[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
