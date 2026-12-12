enum UserRole {
  jobSeeker('job_seeker', 'Job Seeker'),
  employer('employer', 'Employer');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserRole fromApi(String? value) => value == employer.apiValue ? employer : jobSeeker;
}
