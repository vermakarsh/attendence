import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isDarkMode = false;
  String _userName = 'Eleanor Vance';
  String _userEmail = 'eleanor.vance@school.edu';
  String? _profileImagePath;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'Eleanor Vance';
      _userEmail = prefs.getString('user_email') ?? 'eleanor.vance@school.edu';
      _profileImagePath = prefs.getString('profile_image_path');
      _isDarkMode = prefs.getBool('is_dark_mode') ?? false;
    });
    
    // Update controllers with loaded data
    _nameController.text = _userName;
    _emailController.text = _userEmail;
  }
  
  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _userName);
    await prefs.setString('user_email', _userEmail);
    if (_profileImagePath != null) {
      await prefs.setString('profile_image_path', _profileImagePath!);
    } else {
      await prefs.remove('profile_image_path');
    }
    await prefs.setBool('is_dark_mode', _isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark || _isDarkMode;
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    
    // Improved responsive values for body content
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;
    final isDesktop = screenWidth >= 900;
    final horizontalPadding = isDesktop ? 64.0 : (isTablet ? 48.0 : 24.0);
    final verticalPadding = isDesktop ? 64.0 : (isTablet ? 48.0 : 32.0);
    final maxWidth = isDesktop ? 700.0 : (isTablet ? 600.0 : double.infinity);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFF0A192F),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 24,
            color: Colors.white,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: Container(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding, 
                vertical: verticalPadding,
              ),
              child: Column(
                children: [
                  // Profile Avatar and Info
                  Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: isDesktop ? 150 : (isTablet ? 140 : 120),
                            height: isDesktop ? 150 : (isTablet ? 140 : 120),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFE8D5B7),
                              borderRadius: BorderRadius.circular(isDesktop ? 75 : (isTablet ? 70 : 60)),
                              border: isDark ? Border.all(color: const Color(0xFF404040), width: 2) : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(isDesktop ? 75 : (isTablet ? 70 : 60)),
                              child: _profileImagePath != null
                                  ? Image.network(
                                      _profileImagePath!,
                                      width: isDesktop ? 150 : (isTablet ? 140 : 120),
                                      height: isDesktop ? 150 : (isTablet ? 140 : 120),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return _buildDefaultAvatar(isDark, isDesktop, isTablet);
                                      },
                                    )
                                  : Image.asset(
                                      'assets/teacher_avatar.png',
                                      width: isDesktop ? 150 : (isTablet ? 140 : 120),
                                      height: isDesktop ? 150 : (isTablet ? 140 : 120),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return _buildDefaultAvatar(isDark, isDesktop, isTablet);
                                      },
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showImagePickerDialog,
                              child: Container(
                                width: isDesktop ? 45 : (isTablet ? 40 : 35),
                                height: isDesktop ? 45 : (isTablet ? 40 : 35),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A192F),
                                  borderRadius: BorderRadius.circular(isDesktop ? 22.5 : (isTablet ? 20 : 17.5)),
                                  border: Border.all(color: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5), width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: isDesktop ? 22 : (isTablet ? 20 : 18),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isDesktop ? 40 : (isTablet ? 32 : 24)),
                      Text(
                        _userName,
                        style: TextStyle(
                          fontSize: isDesktop ? 36 : (isTablet ? 32 : 28),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: isDesktop ? 16 : (isTablet ? 12 : 8)),
                      Text(
                        _userEmail,
                        style: TextStyle(
                          fontSize: isDesktop ? 20 : (isTablet ? 18 : 16),
                          color: isDark ? const Color(0xFFBBBBBB) : const Color(0xFF666666),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  SizedBox(height: isDesktop ? 80 : (isTablet ? 64 : 48)),

                  // Menu Items
                  Column(
                    children: [
                      _ProfileMenuItem(
                        icon: Icons.person_outline,
                        iconColor: const Color(0xFF0A192F),
                        iconBgColor: isDark ? const Color(0xFF1E2A3A) : const Color(0xFFE8EDF3),
                        title: 'Edit Profile',
                        onTap: () => _showEditProfileDialog(context),
                        isDark: isDark,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                      ),
                      SizedBox(height: isDesktop ? 24 : (isTablet ? 20 : 16)),
                      _ProfileMenuItem(
                        icon: Icons.lock_outline,
                        iconColor: const Color(0xFF0A192F),
                        iconBgColor: isDark ? const Color(0xFF1E2A3A) : const Color(0xFFE8EDF3),
                        title: 'Change Password',
                        onTap: () => _showChangePasswordDialog(context),
                        isDark: isDark,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                      ),
                      SizedBox(height: isDesktop ? 24 : (isTablet ? 20 : 16)),
                      _ProfileMenuItem(
                        icon: Icons.settings_outlined,
                        iconColor: const Color(0xFF0A192F),
                        iconBgColor: isDark ? const Color(0xFF1E2A3A) : const Color(0xFFE8EDF3),
                        title: 'Settings',
                        onTap: () => _showSettingsDialog(context),
                        isDark: isDark,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                      ),
                      SizedBox(height: isDesktop ? 48 : (isTablet ? 40 : 32)),
                      _ProfileMenuItem(
                        icon: Icons.logout,
                        iconColor: const Color(0xFFFF5252),
                        iconBgColor: isDark ? const Color(0xFF2D1616) : const Color(0xFFFFEBEE),
                        title: 'Logout',
                        onTap: () => _showLogoutDialog(context),
                        isDark: isDark,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar(bool isDark, bool isDesktop, bool isTablet) {
    return Container(
      width: isDesktop ? 150 : (isTablet ? 140 : 120),
      height: isDesktop ? 150 : (isTablet ? 140 : 120),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFE8D5B7),
        borderRadius: BorderRadius.circular(isDesktop ? 75 : (isTablet ? 70 : 60)),
      ),
      child: Icon(
        Icons.person,
        size: isDesktop ? 80 : (isTablet ? 70 : 60),
        color: isDark ? const Color(0xFF888888) : const Color(0xFF8B7355),
      ),
    );
  }
  
  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Update Profile Picture',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF0A192F)),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _updateProfilePicture('camera');
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF0A192F)),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _updateProfilePicture('gallery');
              },
            ),
            if (_profileImagePath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Color(0xFFFF5252)),
                title: const Text('Remove Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    _profileImagePath = null;
                  });
                  
                  // Save to storage
                  await _saveProfileData();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile picture removed and saved!'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  
  void _updateProfilePicture(String source) async {
    // Simulate image selection - in real app, you would use image_picker package
    String newImagePath;
    if (source == 'camera') {
      newImagePath = 'https://randomuser.me/api/portraits/women/45.jpg';
    } else {
      newImagePath = 'https://randomuser.me/api/portraits/women/67.jpg';
    }
    
    setState(() {
      _profileImagePath = newImagePath;
    });
    
    // Save to storage
    await _saveProfileData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile picture updated and saved!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    // Reset controllers to current values
    _nameController.text = _userName;
    _emailController.text = _userEmail;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              controller: _emailController,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = _nameController.text.trim();
              final newEmail = _emailController.text.trim();
              
              if (newName.isEmpty || newEmail.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Name and email cannot be empty!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              
              setState(() {
                _userName = newName;
                _userEmail = newEmail;
              });
              
              // Save to storage
              await _saveProfileData();
              
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated and saved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A192F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Password',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password changed successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A192F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Change',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.notifications_outlined),
              title: Text('Notifications'),
              trailing: Switch(value: true, onChanged: null),
            ),
            ListTile(
              leading: Icon(Icons.dark_mode_outlined),
              title: Text('Dark Mode'),
              trailing: Switch(value: false, onChanged: null),
            ),
            ListTile(
              leading: Icon(Icons.language_outlined),
              title: Text('Language'),
              trailing: Text('English'),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A192F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Done',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5252),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final VoidCallback onTap;
  final bool isDark;
  final bool isDesktop;
  final bool isTablet;

  const _ProfileMenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.onTap,
    required this.isDark,
    required this.isDesktop,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = isDesktop ? 56.0 : (isTablet ? 52.0 : 48.0);
    final borderRadius = isDesktop ? 20.0 : (isTablet ? 18.0 : 16.0);
    final horizontalPadding = isDesktop ? 28.0 : (isTablet ? 24.0 : 20.0);
    final verticalPadding = isDesktop ? 16.0 : (isTablet ? 12.0 : 8.0);
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, 
          vertical: verticalPadding,
        ),
        leading: Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(isDesktop ? 16 : (isTablet ? 14 : 12)),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: isDesktop ? 28 : (isTablet ? 26 : 24),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: isDesktop ? 20 : (isTablet ? 19 : 18),
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
          size: isDesktop ? 28 : (isTablet ? 26 : 24),
        ),
        onTap: onTap,
      ),
    );
  }
}