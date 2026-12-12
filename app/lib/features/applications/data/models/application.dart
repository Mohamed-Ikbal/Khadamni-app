import '../../../profile/data/models/user_profile.dart';

class JobApplication {
  const JobApplication({
    required this.id,
    required this.opportunityId,
    required this.fullName,
    required this.email,
    required this.coverMessage,
    required this.cvFileName,
    required this.status,
    this.cvUrl,
    this.applicantSkills = '',
    this.applicantAvatarUrl,
  });

  final String id;
  final String opportunityId;
  final String fullName;
  final String email;
  final String coverMessage;
  final String cvFileName;
  final String? cvUrl;
  final String status; // Pending, Reviewed, Accepted, Rejected
  final String applicantSkills; // only on the employer's Applicants list
  final String? applicantAvatarUrl;

  String get initials => initialsOf(fullName);

  JobApplication copyWith({String? status}) => JobApplication(
        id: id,
        opportunityId: opportunityId,
        fullName: fullName,
        email: email,
        coverMessage: coverMessage,
        cvFileName: cvFileName,
        cvUrl: cvUrl,
        status: status ?? this.status,
        applicantSkills: applicantSkills,
        applicantAvatarUrl: applicantAvatarUrl,
      );

  factory JobApplication.fromJson(Map<String, dynamic> json) => JobApplication(
        id: json['id'] as String,
        opportunityId: json['opportunityId'] as String,
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        coverMessage: json['coverMessage'] as String? ?? '',
        cvFileName: json['cvFileName'] as String? ?? '',
        cvUrl: json['cvUrl'] as String?,
        status: json['status'] as String? ?? 'Pending',
        applicantSkills: json['applicantSkills'] as String? ?? '',
        applicantAvatarUrl: json['applicantAvatarUrl'] as String?,
      );
}
