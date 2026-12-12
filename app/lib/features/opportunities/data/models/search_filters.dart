import '../../../../core/constants/app_options.dart';

/// Locations and job types offered by the search filters.
class SearchFilters {
  const SearchFilters({this.locations = const [], this.types = AppOptions.jobTypes});
  final List<String> locations;
  final List<String> types;
}
