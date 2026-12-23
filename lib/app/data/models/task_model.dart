class TaskModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final String imageUrl;
  final double reward;
  final String status;
  final DateTime? deadline;
  final int views;
  final String? submissionStatus;
  final String? submittedStatus;
  final DateTime? submittedAt;
  final bool isSubmitted;  // Flag to indicate if task has been submitted
  
  // Status fields from submission (4 different parts)
  final String? colourStatus;
  final String? structureStatus;
  final String? mediumStatus;
  final String? communicationStatus;
  final String? overallStatus;
  
  // Submission images (base64 data URLs)
  final String? frontImageUrl;
  final String? leftImageUrl;
  final String? rightImageUrl;
  final String? closeImageUrl;
  
  // Billboard location coordinates
  final String? latitude;
  final String? longitude;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.reward,
    this.status = 'pending',
    this.deadline,
    this.views = 0,
    this.submissionStatus,
    this.submittedStatus,
    this.submittedAt,
    this.isSubmitted = false,
    this.colourStatus,
    this.structureStatus,
    this.mediumStatus,
    this.communicationStatus,
    this.overallStatus,
    this.frontImageUrl,
    this.leftImageUrl,
    this.rightImageUrl,
    this.closeImageUrl,
    this.latitude,
    this.longitude,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse date from string or DateTime
    DateTime? parseDate(dynamic dateValue) {
      if (dateValue == null) return null;
      if (dateValue is DateTime) return dateValue;
      if (dateValue is String) {
        try {
          return DateTime.parse(dateValue);
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    
    // Extract submission data if available
    final submission = json['submission'] as Map<String, dynamic>?;
    // Extract billboard data if available
    final billboard = json['billboard'] as Map<String, dynamic>?;

    return TaskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      imageUrl: json['image_url'] ?? '',
      reward: (json['reward'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      deadline: parseDate(json['deadline']),
      views: json['views'] ?? 0,
      submissionStatus: json['submission_status'] ?? json['submitted_status'] ?? json['payment_status'] ?? submission?['approval_status'],
      submittedStatus: json['submitted_status'] ?? json['submission_status'] ?? json['payment_status'] ?? submission?['approval_status'],
      submittedAt: parseDate(json['submitted_at']) ?? parseDate(submission?['submitted_at']),
      isSubmitted: (json['is_submitted'] ?? false) ||
          (submission != null &&
              submission['submitted_at'] != null &&
              submission['approval_status'] != 'rejected'),
      // Status fields from submission
      colourStatus: submission?['colour_status'],
      structureStatus: submission?['structure_status'],
      mediumStatus: submission?['medium_status'],
      communicationStatus: submission?['communication_status'],
      overallStatus: submission?['overall_status'],
      // Submission images
      frontImageUrl: submission?['front_image_url'],
      leftImageUrl: submission?['left_image_url'],
      rightImageUrl: submission?['right_image_url'],
      closeImageUrl: submission?['close_image_url'],
      // Billboard coordinates
      latitude: billboard?['latitude'],
      longitude: billboard?['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'image_url': imageUrl,
      'reward': reward,
      'status': status,
      'deadline': deadline?.toIso8601String(),
      'views': views,
      'submission_status': submissionStatus,
      'submitted_status': submittedStatus,
      'submitted_at': submittedAt?.toIso8601String(),
    };
  }

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted' && !isSubmitted;  // Accepted but not yet submitted
  bool get isSubmittedTask => status == 'submitted' || isSubmitted;  // Task has been submitted
  bool get isRejected => status == 'rejected';
}


