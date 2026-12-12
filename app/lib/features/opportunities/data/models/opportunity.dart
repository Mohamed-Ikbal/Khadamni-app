class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.company,
    required this.organizationType,
    required this.location,
    required this.workMode,
    required this.type,
    required this.aboutCompany,
    required this.description,
    required this.skills,
    required this.contactEmail,
    required this.employerId,
    this.status = 'Active',
    this.applicantsCount = 0,
  });

  final String id;
  final String title;
  final String company;
  final String organizationType; // Company, Startup, ...
  final String location; // e.g. "Tunis" or "Remote"
  final String workMode; // On-site, Hybrid, Remote
  final String type; // Full-time, Part-time, Freelance, Internship
  final String aboutCompany;
  final String description;
  final List<String> skills;
  final String contactEmail;
  final String employerId;
  final String status; // Active, Closed
  final int applicantsCount;

  bool get isActive => status == 'Active';

  /// "Tunis · Hybrid", or just "Remote".
  String get locationLabel =>
      (location == workMode || workMode.isEmpty) ? location : '$location · $workMode';

  String get skillsLabel => skills.join(', ');

  factory Opportunity.fromJson(Map<String, dynamic> json) => Opportunity(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        company: json['company'] as String? ?? '',
        organizationType: json['organizationType'] as String? ?? '',
        location: json['location'] as String? ?? '',
        workMode: json['workMode'] as String? ?? '',
        type: json['type'] as String? ?? '',
        aboutCompany: json['aboutCompany'] as String? ?? '',
        description: json['description'] as String? ?? '',
        skills: (json['skills'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        contactEmail: json['contactEmail'] as String? ?? '',
        employerId: json['employerId'] as String? ?? '',
        status: json['status'] as String? ?? 'Active',
        applicantsCount: (json['applicantsCount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'company': company,
        'organizationType': organizationType,
        'location': location,
        'workMode': workMode,
        'type': type,
        'aboutCompany': aboutCompany,
        'description': description,
        'skills': skills,
        'contactEmail': contactEmail,
        'employerId': employerId,
        'status': status,
        'applicantsCount': applicantsCount,
      };
}

/// Data from the "Add New Opportunity" form.
class OpportunityDraft {
  const OpportunityDraft({
    required this.title,
    required this.company,
    required this.organizationType,
    required this.type,
    required this.workMode,
    required this.location,
    required this.description,
    required this.skills,
    required this.contactEmail,
  });

  final String title;
  final String company;
  final String organizationType;
  final String type;
  final String workMode;
  final String location;
  final String description;
  final String skills; // comma or line separated
  final String contactEmail;

  Map<String, dynamic> toJson() => {
        'title': title,
        'company': company,
        'organizationType': organizationType,
        'type': type,
        'workMode': workMode,
        'location': location,
        'description': description,
        'skills': skills,
        'contactEmail': contactEmail,
      };
}
