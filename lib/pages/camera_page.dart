import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  bool _isInitialized = false;
  
  // Lecture details
  bool _showLectureForm = true;
  String? _subjectName;
  List<String> _selectedLectureNumbers = [];
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedSemester;
  String? _selectedBranch;
  String? _selectedSection;
  String? _selectedSubSection;
  String? _selectedBranchSection; // New field for CSE sections A, B, C, D
  final _subjectNameController = TextEditingController();
  final _customLectureController = TextEditingController();
  bool _showCustomLectureInput = false;
  
  // Backend data
  List<String> _availableSubjects = [];
  bool _isLoadingSubjects = false;

  // Photo capture
  List<String> _capturedPhotos = [];
  static const int _minPhotos = 5;
  static const int _maxPhotos = 10;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedTime = TimeOfDay.now();
    _fetchSubjects(); // Load subjects on init
  }
  
  Future<void> _fetchSubjects() async {
    setState(() {
      _isLoadingSubjects = true;
    });
    
    try {
      // Simulate API call - replace with actual backend call
      await Future.delayed(const Duration(milliseconds: 1500));
      
      // Mock subjects data - replace with actual API response
      final subjects = [
        'Mathematics',
        'Physics',
        'Chemistry',
        'Computer Science',
        'Data Structures and Algorithms',
        'Database Management Systems',
        'Software Engineering',
        'Operating Systems',
        'Computer Networks',
        'Machine Learning',
        'Artificial Intelligence',
        'Web Development',
        'Mobile App Development',
        'Cloud Computing',
        'Cybersecurity',
      ];
      
      if (mounted) {
        setState(() {
          _availableSubjects = subjects;
          _isLoadingSubjects = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingSubjects = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load subjects. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  void _proceedToCamera() {
    if (_subjectName == null || _subjectName!.isEmpty || 
        _selectedLectureNumbers.isEmpty ||
        _selectedDate == null || _selectedTime == null ||
        _selectedSemester == null || _selectedSemester!.isEmpty ||
        (_needsBranchSelection() && (_selectedBranch == null || _selectedBranch!.isEmpty)) ||
        (_selectedBranch == 'Computer Science Engineering' && (_selectedBranchSection == null || _selectedBranchSection!.isEmpty)) ||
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
      if (cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No cameras found on device'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _showLectureForm = true;
          });
        }
        return;
      }

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera error: Please restart the app'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _showLectureForm = true;
        });
      }
    }
  }

  @override
  void dispose() {
    // Properly dispose camera controller
    _controller?.dispose();
    _subjectNameController.dispose();
    _customLectureController.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    // Pause camera when widget is deactivated
    _controller?.pausePreview();
    super.deactivate();
  }

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera not ready. Please wait...'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    if (_capturedPhotos.length >= _maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 10 photos reached'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final XFile photo = await _controller!.takePicture();
      
      setState(() {
        _capturedPhotos.add(photo.path);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo ${_capturedPhotos.length} captured successfully!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
      
      // Auto submit after minimum photos
      if (_capturedPhotos.length >= _minPhotos) {
        _showSubmitOption();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to capture photo. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSubmitOption() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Photos Captured!'),
        content: Text('You have captured ${_capturedPhotos.length} photos. Ready to proceed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Take More'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/processing');
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _attemptSubmit() {
    if (_capturedPhotos.length >= _minPhotos) {
      context.push('/processing');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Need ${_minPhotos - _capturedPhotos.length} more photos'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _showLectureForm ? 'Lecture Details' : 'Record Attendance',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: _showLectureForm ? _buildLectureForm() : _buildCameraView(),
    );
  }

  Widget _buildLectureForm() {
    return Container(
      color: const Color(0xFFF5F5F5),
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
                    // 1. Semester Selection (at top as requested)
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

                    // 2. Section Selection (only for semesters 1-2)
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
                                      section,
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

                    // 3. Subsection Selection (Q1-Q4 or P1-P4)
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
                                  Icons.group_work,
                                  color: Color(0xFF0A192F),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Select ${_selectedSection}1 - ${_selectedSection}4',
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
                                      Icons.group_work,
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

                    // 4. Branch Selection (only for semesters 3-8)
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
                              'Artificial Intelligence and Machine Learning',
                              'CSE AI',
                              'CSE Data Science',
                              'Mechanical Engineering',
                              'Civil Engineering',
                              'ELECTRONICS & TELECOMMUNICATION',
                              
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
                                // Reset branch section when branch changes
                                if (value != 'Computer Science Engineering') {
                                  _selectedBranchSection = null;
                                }
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // 4.5. CSE Section Selection (only for Computer Science Engineering)
                    if (_selectedBranch == 'Computer Science Engineering') ...[
                      const Text(
                        'CSE Section',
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
                            value: _selectedBranchSection,
                            hint: const Row(
                              children: [
                                Icon(
                                  Icons.class_,
                                  color: Color(0xFF0A192F),
                                  size: 20,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Select CSE Section',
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
                            items: ['A', 'B', 'C', 'D'].map((section) {
                              return DropdownMenuItem<String>(
                                value: section,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.class_,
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
                                _selectedBranchSection = value;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // 5. Subject Name
                    const Text(
                      'Subject Name',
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
                      child: _isLoadingSubjects
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A192F)),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Loading subjects...',
                                    style: TextStyle(
                                      color: Color(0xFF7D8897),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _subjectName,
                                hint: const Row(
                                  children: [
                                    Icon(
                                      Icons.book,
                                      color: Color(0xFF0A192F),
                                      size: 20,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Select Subject',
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
                                items: _availableSubjects.map((subject) {
                                  return DropdownMenuItem<String>(
                                    value: subject,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.book,
                                          color: Color(0xFF0A192F),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            subject,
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
                                    _subjectName = value;
                                  });
                                },
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    // Refresh button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoadingSubjects ? null : _fetchSubjects,
                          icon: Icon(
                            Icons.refresh,
                            size: 16,
                            color: _isLoadingSubjects ? Colors.grey : const Color(0xFF0A192F),
                          ),
                          label: Text(
                            'Refresh Subjects',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isLoadingSubjects ? Colors.grey : const Color(0xFF0A192F),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // 6. Lecture Numbers (Multi-select)
                    const Text(
                      'Lecture Numbers',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B3544),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Selected lectures display
                    if (_selectedLectureNumbers.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F8FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF0A192F),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selected Lectures:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2B3544),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: _selectedLectureNumbers.map((lecture) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A192F),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'L$lecture',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _selectedLectureNumbers.remove(lecture);
                                          });
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    
                    // Lecture selection buttons
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFD9DCE3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.numbers,
                                color: Color(0xFF0A192F),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Select Lecture Numbers',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2B3544),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Quick selection buttons (1-8)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(8, (index) {
                              final lectureNum = '${index + 1}';
                              final isSelected = _selectedLectureNumbers.contains(lectureNum);
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedLectureNumbers.remove(lectureNum);
                                    } else {
                                      _selectedLectureNumbers.add(lectureNum);
                                    }
                                  });
                                },
                                child: Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? const Color(0xFF0A192F) 
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected 
                                          ? const Color(0xFF0A192F)
                                          : const Color(0xFFD9DCE3),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      lectureNum,
                                      style: TextStyle(
                                        color: isSelected 
                                            ? Colors.white 
                                            : const Color(0xFF2B3544),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),
                          
                          // Custom lecture input
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _customLectureController,
                                  decoration: InputDecoration(
                                    hintText: 'Add custom lecture number',
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF7D8897),
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF0A192F),
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF2B3544),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  final customLecture = _customLectureController.text.trim();
                                  if (customLecture.isNotEmpty && 
                                      !_selectedLectureNumbers.contains(customLecture)) {
                                    setState(() {
                                      _selectedLectureNumbers.add(customLecture);
                                      _customLectureController.clear();
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0A192F),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Add',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          // Quick select all/clear buttons
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedLectureNumbers.clear();
                                      _selectedLectureNumbers.addAll(
                                        List.generate(8, (index) => '${index + 1}')
                                      );
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF0A192F),
                                    side: const BorderSide(
                                      color: Color(0xFF0A192F),
                                      width: 1,
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: const Text(
                                    'Select All',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedLectureNumbers.clear();
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF7D8897),
                                    side: const BorderSide(
                                      color: Color(0xFF7D8897),
                                      width: 1,
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: const Text(
                                    'Clear All',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 7. Date Selection (Rest)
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
                              color: Color(0xFFFF8A65),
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

                    // 8. Time Selection (Rest)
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
                              color: Color(0xFFFF8A65),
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
                          foregroundColor: const Color(0xFFFF8A65),
                          side: const BorderSide(color: Color(0xFFFF8A65), width: 2),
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
                              _selectedLectureNumbers.isEmpty ||
                              _selectedDate == null || _selectedTime == null ||
                              _selectedSemester == null || _selectedSemester!.isEmpty ||
                              (_needsBranchSelection() && (_selectedBranch == null || _selectedBranch!.isEmpty)) ||
                              (_selectedBranch == 'Computer Science Engineering' && (_selectedBranchSection == null || _selectedBranchSection!.isEmpty)) ||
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
                          backgroundColor: const Color(0xFFFF8A65),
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
          child: _isInitialized && _controller != null && _controller!.value.isInitialized
              ? CameraPreview(_controller!)
              : Container(
                  color: Colors.black,
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Loading Camera...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),

        // Photo Counter at Top
        Positioned(
          top: 50,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_capturedPhotos.length}/$_maxPhotos Photos',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        // Simple Capture Button
        Positioned(
          bottom: 80,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              children: [
                // Capture Button
                GestureDetector(
                  onTap: _capturePhoto,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey[300]!, width: 4),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 40,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Submit Button (shows when minimum photos reached)
                if (_capturedPhotos.length >= _minPhotos)
                  ElevatedButton(
                    onPressed: _attemptSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      'Submit ${_capturedPhotos.length} Photos',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Text(
                    'Need ${_minPhotos - _capturedPhotos.length} more photos',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}