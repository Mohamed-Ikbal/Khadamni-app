/// Fixed choices shared by the app and the backend.
class AppOptions {
  AppOptions._();

  static const List<String> jobTypes = ['Full-time', 'Part-time', 'Freelance', 'Internship'];
  static const List<String> workModes = ['On-site', 'Hybrid', 'Remote'];
  static const List<String> organizationTypes = [
    'Company',
    'Startup',
    'Small business',
    'Non-profit',
    'Individual',
  ];
  static const List<String> applicationStatuses = ['Pending', 'Reviewed', 'Accepted', 'Rejected'];
}
