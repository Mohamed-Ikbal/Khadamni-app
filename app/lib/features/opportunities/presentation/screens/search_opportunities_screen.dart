import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/opportunity_repository.dart';
import '../../logic/search_cubit.dart';
import '../widgets/opportunity_card.dart';

/// 06. Search Opportunities: keyword + location + type filters.
class SearchOpportunitiesScreen extends StatelessWidget {
  const SearchOpportunitiesScreen({super.key, this.searchFocus});

  final FocusNode? searchFocus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(OpportunityRepository.instance)
        ..loadFilters()
        ..search(''),
      child: SearchOpportunitiesView(searchFocus: searchFocus),
    );
  }
}

class SearchOpportunitiesView extends StatefulWidget {
  const SearchOpportunitiesView({super.key, this.searchFocus});

  final FocusNode? searchFocus;

  @override
  State<SearchOpportunitiesView> createState() => _SearchOpportunitiesViewState();
}

class _SearchOpportunitiesViewState extends State<SearchOpportunitiesView> {
  final _query = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() {
    _debounce?.cancel();
    return context.read<SearchCubit>().search(_query.text);
  }

  void _selectLocation(String? location) {
    _debounce?.cancel();
    context.read<SearchCubit>().selectLocation(location, _query.text);
  }

  void _selectType(String? type) {
    _debounce?.cancel();
    context.read<SearchCubit>().selectType(type, _query.text);
  }

  void _clearFilters() {
    _debounce?.cancel();
    _query.clear();
    context.read<SearchCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: RefreshIndicator(
          onRefresh: _search,
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              final hasFilters =
                  _query.text.isNotEmpty || state.location != null || state.type != null;
              return ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Text(t.searchOpportunitiesTitle, style: AppTextStyles.h1),
                  const SizedBox(height: 18),
                  AppSearchField(
                    controller: _query,
                    focusNode: widget.searchFocus,
                    onChanged: _onQueryChanged,
                    onSubmitted: (_) => _search(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _FilterDropdown(
                          allLabel: t.allLocations,
                          value: state.location,
                          options: state.filters.locations,
                          onChanged: _selectLocation,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterDropdown(
                          allLabel: t.allTypes,
                          value: state.type,
                          options: state.filters.types,
                          onChanged: _selectType,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (state.fromCache) ...[const OfflineBanner(), const SizedBox(height: 14)],
                  if (state.loading)
                    const LoadingView()
                  else if (state.error != null)
                    ErrorView(message: state.error!, onRetry: _search)
                  else if (state.results.isEmpty)
                    Column(
                      children: [
                        EmptyView(title: t.noMatchesFound, message: t.noMatchesMessage),
                        if (hasFilters)
                          TextButton(onPressed: _clearFilters, child: Text(t.clearFilters)),
                      ],
                    )
                  else
                    for (final o in state.results) ...[
                      OpportunityCard(
                        opportunity: o,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.opportunityDetails, arguments: o.id),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.allLabel,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String allLabel;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    // Keep the current value selectable even if the options haven't loaded yet.
    final items = {...options, if (value != null) value!}.toList();
    return DropdownButtonFormField<String?>(
      value: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textPrimary),
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      borderRadius: BorderRadius.circular(12),
      dropdownColor: AppColors.surface,
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: [
        DropdownMenuItem<String?>(value: null, child: Text(allLabel)),
        for (final o in items)
          DropdownMenuItem<String?>(value: o, child: Text(o, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: onChanged,
    );
  }
}
