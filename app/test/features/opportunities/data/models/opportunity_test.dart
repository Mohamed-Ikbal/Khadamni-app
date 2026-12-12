import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';

void main() {
  test('toJson round-trips every field', () {
    const original = Opportunity(
      id: 'o1',
      title: 'Flutter Developer',
      company: 'North Studio',
      organizationType: 'Startup',
      location: 'Tunis',
      workMode: 'Hybrid',
      type: 'Full-time',
      aboutCompany: 'A small design studio.',
      description: 'Build the mobile app.',
      skills: ['Dart', 'Flutter'],
      contactEmail: 'hr@northstudio.com',
      employerId: 'u2',
      status: 'Closed',
      applicantsCount: 3,
    );

    final copy = Opportunity.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.title, original.title);
    expect(copy.company, original.company);
    expect(copy.organizationType, original.organizationType);
    expect(copy.location, original.location);
    expect(copy.workMode, original.workMode);
    expect(copy.type, original.type);
    expect(copy.aboutCompany, original.aboutCompany);
    expect(copy.description, original.description);
    expect(copy.skills, original.skills);
    expect(copy.contactEmail, original.contactEmail);
    expect(copy.employerId, original.employerId);
    expect(copy.status, original.status);
    expect(copy.applicantsCount, original.applicantsCount);
  });
}
