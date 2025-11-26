import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  bool _flashEnabled = false;
  bool _isInitialized = false;
  
  // Lecture details
  bool _showLectureForm = true;
  String? _subjectName;
  String? _lectureNumber;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedSemester;
  String? _selectedBranch;
  String? _selectedSection;
  String? _selectedSubSection;
  final _subjectNameController = TextEditingController();
  final _lectureNumberController = TextEditingController();

  // Photo capture
  String? _capturedPhotoPath;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedTime = TimeOfDay.now();
  }
  
  void _proceedToCamera() {
    if (_subjectName == null || _subjectName!.isEmpty || 
        _lectureNumber == null || _lectureNumber!.isEmpty ||
        _selectedDate == null || _selectedTime == null ||
        _selectedSemester == null || _selectedSemester!.isEmpty ||
        (_needsBranchSelection() && (_selectedBranch == null || _selectedBranch!.isEmpty)) ||
        (_needsSectionSelection() && (_selectedSection == null || _selectedSection!.isEmpty)) ||
        (_selectedSection != null && _selectedSubSection == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    setState(() {
      _showLectureForm = false;
    });
    _initializeCamera();
  }

  bool _needsBranchSelection() {
    if (_selectedSemester == null) return false;
    int semesterNum = int.tryParse(_selectedSemester!.split(' ')[1]) ?? 0;
    return semesterNum >= 3;
  }

  bool _needsSectionSelection() {
    if (_selectedSemester == null) return false;
    int semesterNum = int.tryParse(_selectedSemester!.split(' ')[1]) ?? 0;
    return semesterNum <= 2;
  }

  List<String> _getSubSections() {
    if (_selectedSection == null) return [];
    if (_selectedSection == 'Q') {
      return ['Q1', 'Q2', 'Q3', 'Q4'];
    } else if (_selectedSection == 'P') {
      return ['P1', 'P2', 'P3', 'P4'];
    }
    return [];
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.high, // Use high resolution for better quality
        enableAudio: false, // Disable audio since we only need photos
        imageFormatGroup: ImageFormatGroup.jpeg, // Specify JPEG format
      );

      await _controller!.initialize();
      
      // Set flash mode based on current state
      await _controller!.setFlashMode(_flashEnabled ? FlashMode.torch : FlashMode.off);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    // Properly dispose camera controller
    _controller?.dispose();
    _subjectNameController.dispose();
    _lectureNumberController.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    // Pause camera when widget is deactivated
    _controller?.pausePreview();
    super.deactivate();
  }


  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final XFile photoFile = await _controller!.takePicture();
      
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/attendance_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Copy file to permanent location
      await File(photoFile.path).copy(path);
      
      // Delete original temp file
      try {
        await File(photoFile.path).delete();
      } catch (e) {
        debugPrint('Error deleting temp file: $e');
      }
      
      setState(() {
        _capturedPhotoPath = path;
      });
      
      // Show photo captured dialog
      _showPhotoSubmitDialog();
    } catch (e) {
      debugPrint('Error capturing photo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error capturing photo: $e')),
        );
      }
    }
  }


  void _showPhotoSubmitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Photo Captured!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2B3544),
          ),
        ),
        content: const Text(
          'Your attendance photo has been captured. Ready to submit for processing?',
          style: TextStyle(color: Color(0xFF7D8897)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF7D8897))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/processing');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A192F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _attemptSubmit() {
    if (_capturedPhotoPath == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning, color: Color(0xFFFFC107)),
              SizedBox(width: 8),
              Text(
                'No Photo Captured',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B3544),
                ),
              ),
            ],
          ),
          content: const Text(
            'Please capture a photo before submitting for processing.',
            style: TextStyle(color: Color(0xFF7D8897)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: Color(0xFF0A192F))),
            ),
          ],
        ),
      );
      return;
    }
    
    context.push('/processing');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _showLectureForm ? 'Lecture Details' : 'Record Attendance',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: _showLectureForm ? _buildLectureForm() : _buildCameraView(),
    );
  }

  Widget _buildLectureForm() {
    return Container(
      color: const Color(0xFFF0F4F8),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0A192F).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 32,
                    color: Colors.white,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Set Lecture Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Enter the date and lecture number',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Lecture Details Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD9DCE3), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subject Name
                    const Text(
                      'Subject Name',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _subjectNameController,
                      decoration: InputDecoration(
                        hintText: 'Enter subject name (e.g., Mathematics)',
                        hintStyle: const TextStyle(
                          color: Color(0xFF7D8897),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.book,
                          color: Color(0xFF0A192F),
                          size: 20,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7F9FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF0A192F),
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF2B3544),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _subjectName = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    // Lecture Number
                    const Text(
                      'Lecture Number',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _lectureNumberController,
                      decoration: InputDecoration(
                        hintText: 'Enter lecture number (e.g., 1, 2, 3)',
                        hintStyle: const TextStyle(
                          color: Color(0xFF7D8897),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.numbers,
                          color: Color(0xFF0A192F),
                          size: 20,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7F9FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF0A192F),
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF2B3544),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _lectureNumber = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    // Semester Selection
                    const Text(
                      'Semester',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFD9DCE3),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSemester,
                          hint: const Row(
                            children: [
                              Icon(
                                Icons.school,
                                color: Color(0xFF0A192F),
                                size: 20,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Select Semester',
                                style: TextStyle(
                                  color: Color(0xFF7D8897),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFF7D8897),
                          ),
                          isExpanded: true,
                          items: List.generate(8, (index) => 'Semester ${index + 1}')
                              .map((semester) {
                            return DropdownMenuItem<String>(
                              value: semester,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.school,
                                    color: Color(0xFF0A192F),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    semester,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Color(0xFF2B3544),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSemester = value;
                              // Reset branch selection when semester changes
                              if (!_needsBranchSelection()) {
                                _selectedBranch = null;
                              }
                              // Reset section selection when semester changes
                              if (!_needsSectionSelection()) {
                                _selectedSection = null;
                                _selectedSubSection = null;
                              }
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section Selection (only for semesters 1-2)
                    if (_needsSectionSelection()) ...[
                      const Text(
                        'Section',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2B3544),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSection,
                            hint: const Row(
                              children: [
                                Icon(
                                  Icons.group,
                                  color: Color(0xFF0A192F),
                                  size: 20,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Select Section',
                                  style: TextStyle(
                                    color: Color(0xFF7D8897),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7D8897),
                            ),
                            isExpanded: true,
                            items: ['Q', 'P'].map((section) {
                              return DropdownMenuItem<String>(
                                value: section,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.group,
                                      color: Color(0xFF0A192F),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Section $section',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF2B3544),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedSection = value;
                                _selectedSubSection = null; // Reset subsection
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Subsection Selection (Q1-Q4 or P1-P4)
                    if (_selectedSection != null) ...[
                      const Text(
                        'Subsection',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2B3544),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSubSection,
                            hint: Row(
                              children: [
                                const Icon(
                                  Icons.category,
                                  color: Color(0xFF0A192F),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Select ${_selectedSection} Subsection',
                                  style: const TextStyle(
                                    color: Color(0xFF7D8897),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7D8897),
                            ),
                            isExpanded: true,
                            items: _getSubSections().map((subsection) {
                              return DropdownMenuItem<String>(
                                value: subsection,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.category,
                                      color: Color(0xFF0A192F),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      subsection,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF2B3544),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedSubSection = value;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Branch Selection (only for semesters 3-8)
                    if (_needsBranchSelection()) ...[
                      const Text(
                        'Branch',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2B3544),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedBranch,
                            hint: const Row(
                              children: [
                                Icon(
                                  Icons.account_tree,
                                  color: Color(0xFF0A192F),
                                  size: 20,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Select Branch',
                                  style: TextStyle(
                                    color: Color(0xFF7D8897),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7D8897),
                            ),
                            isExpanded: true,
                            items: [
                              'Computer Science Engineering',
                              'Information Technology',
                              'Electronics & Communication',
                              'Electrical Engineering',
                              'Mechanical Engineering',
                              'Civil Engineering',
                              'Chemical Engineering',
                              'Biotechnology',
                            ].map((branch) {
                              return DropdownMenuItem<String>(
                                value: branch,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.account_tree,
                                      color: Color(0xFF0A192F),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        branch,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF2B3544),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedBranch = value;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Date Selection
                    const Text(
                      'Lecture Date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: Color(0xFF0A192F),
                                  onPrimary: Colors.white,
                                  onSurface: Color(0xFF2B3544),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setState(() {
                            _selectedDate = date;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: Color(0xFFFFC107),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate != null
                                  ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                  : 'Select Date',
                              style: TextStyle(
                                fontSize: 15,
                                color: _selectedDate != null
                                    ? const Color(0xFF2B3544)
                                    : const Color(0xFF7D8897),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7D8897),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Time Selection
                    const Text(
                      'Lecture Time',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime ?? TimeOfDay.now(),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: Color(0xFF0A192F),
                                  onPrimary: Colors.white,
                                  onSurface: Color(0xFF2B3544),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (time != null) {
                          setState(() {
                            _selectedTime = time;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9DCE3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Color(0xFFFFC107),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedTime != null
                                  ? _selectedTime!.format(context)
                                  : 'Select Time',
                              style: TextStyle(
                                fontSize: 15,
                                color: _selectedTime != null
                                    ? const Color(0xFF2B3544)
                                    : const Color(0xFF7D8897),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7D8897),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Action Buttons
            Column(
              children: [
                
                // Photo Capture Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _proceedToCamera();
                        },
                        icon: const Icon(Icons.camera_alt, size: 20),
                        label: const Text('Take Pictures'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4CAF50),
                          side: const BorderSide(color: Color(0xFF4CAF50), width: 2),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (_subjectName == null || _subjectName!.isEmpty ||
                              _lectureNumber == null || _lectureNumber!.isEmpty ||
                              _selectedDate == null || _selectedTime == null ||
                              _selectedSemester == null || _selectedSemester!.isEmpty ||
                              (_needsBranchSelection() && (_selectedBranch == null || _selectedBranch!.isEmpty)) ||
                              (_needsSectionSelection() && (_selectedSection == null || _selectedSection!.isEmpty)) ||
                              (_selectedSection != null && _selectedSubSection == null)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill all required fields')),
                            );
                            return;
                          }
                          // Navigate to upload page for pictures
                          context.push('/upload?type=photo');
                        },
                        icon: const Icon(Icons.photo_library, size: 20),
                        label: const Text('Upload Pictures'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        // Full Screen Camera Preview
        Positioned.fill(
          child: _isInitialized && _controller != null
              ? CameraPreview(_controller!)
              : Container(
                  color: Colors.black,
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          size: 64,
                          color: Colors.white54,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Camera Preview',
                          style: TextStyle(
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),

        // Photo Status Indicator at Top
        Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _capturedPhotoPath != null
                        ? Icons.check_circle
                        : Icons.camera_alt,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _capturedPhotoPath != null
                        ? 'Photo Captured'
                        : 'Photo Mode',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Floating Flash Toggle (Top Right)
        Positioned(
          top: 60,
          right: 20,
          child: GestureDetector(
            onTap: () async {
              setState(() {
                _flashEnabled = !_flashEnabled;
              });
              if (_controller != null) {
                await _controller!.setFlashMode(
                  _flashEnabled ? FlashMode.torch : FlashMode.off,
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _flashEnabled
                      ? const Color(0xFFFFC107)
                      : Colors.white.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Icon(
                _flashEnabled ? Icons.flash_on : Icons.flash_off,
                color: _flashEnabled ? const Color(0xFFFFC107) : Colors.white,
                size: 28,
              ),
            ),
          ),
        ),

        // Floating Capture Button (Bottom Center)
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _capturedPhotoPath != null
                      ? 'Photo captured! Tap Submit to proceed'
                      : 'Tap to capture photo',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Capture Photo Button
                    GestureDetector(
                      onTap: _capturePhoto,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _capturedPhotoPath != null
                                ? [const Color(0xFF4CAF50), const Color(0xFF388E3C)]
                                : [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4CAF50).withOpacity(0.5),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            _capturedPhotoPath != null
                                ? Icons.check_circle
                                : Icons.camera_alt,
                                  size: 40,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                    if (_capturedPhotoPath != null) ...[
                      const SizedBox(width: 24),
                      // Submit Button
                      GestureDetector(
                        onTap: _attemptSubmit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC107),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Submit',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
