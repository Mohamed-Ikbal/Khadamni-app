import 'package:flutter/foundation.dart';

import '../../../../core/services/api_client.dart';
import '../../../authentication/data/session.dart';
import '../models/opportunity.dart';
import '../models/search_filters.dart';
import '../opportunity_cache.dart';

class OpportunityRepository {
  OpportunityRepository({ApiClient? api, OpportunityCache? cache})
      : _api = api ?? ApiClient.instance,
        _cache = cache ?? OpportunityCache.instance;
  static final OpportunityRepository instance = OpportunityRepository();

  final ApiClient _api;
  final OpportunityCache _cache;

  /// Bumped whenever posts change, so lists on other tabs reload.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);
  void _changed() => changes.value++;

  // ---- job seeker ----

  Future<({List<Opportunity> items, bool fromCache})> recommended() => _fetchList(
        path: '/api/opportunities/recommended',
        save: (items) => _cache.saveList(OpportunityCache.recommendedList, items),
        readCache: () => _cache.readList(OpportunityCache.recommendedList),
      );

  Future<({List<Opportunity> items, bool fromCache})> search({
    String query = '',
    String? location,
    String? type,
  }) =>
      _fetchList(
        path: '/api/opportunities',
        query: {'q': query.trim(), 'location': location ?? '', 'type': type ?? ''},
        save: _cache.saveViewed,
        // Offline: search everything stored on the phone, like the server would.
        readCache: () async => (await _cache.readAll())
            .where((o) => _matches(o, query: query, location: location, type: type))
            .toList(),
      );

  Future<({Opportunity opportunity, bool fromCache})> byId(String id) async {
    final result = await _networkOrCache<Opportunity>(
      fromNetwork: () async => Opportunity.fromJson(
        (await _api.get('/api/opportunities/${Uri.encodeComponent(id)}')) as Map<String, dynamic>,
      ),
      save: (o) => _cache.saveViewed([o]),
      readCache: () => _cache.findById(id),
    );
    return (opportunity: result.data, fromCache: result.fromCache);
  }

  Future<SearchFilters> filters() async {
    final data = (await _api.get('/api/options')) as Map<String, dynamic>;
    return SearchFilters(
      locations: List<String>.from(data['locations'] as List),
      types: List<String>.from(data['types'] as List),
    );
  }

  // ---- employer ----

  Future<({List<Opportunity> items, bool fromCache})> myPosts() => _fetchList(
        path: '/api/employer/opportunities',
        save: (items) => _cache.saveList(OpportunityCache.myPostsList, items),
        readCache: () => _cache.readList(OpportunityCache.myPostsList),
      );

  Future<Opportunity> create(OpportunityDraft draft) async {
    final data = await _api.post('/api/opportunities', draft.toJson());
    _changed();
    return Opportunity.fromJson(data as Map<String, dynamic>);
  }

  Future<Opportunity> update(String id, OpportunityDraft draft) => _put(id, draft.toJson());

  Future<Opportunity> setStatus(String id, {required bool active}) =>
      _put(id, {'status': active ? 'Active' : 'Closed'});

  Future<void> delete(String id) async {
    await _api.delete('/api/opportunities/${Uri.encodeComponent(id)}');
    _changed();
  }

  Future<Opportunity> _put(String id, Map<String, dynamic> body) async {
    final data = await _api.put('/api/opportunities/${Uri.encodeComponent(id)}', body);
    _changed();
    return Opportunity.fromJson(data as Map<String, dynamic>);
  }

  Future<({List<Opportunity> items, bool fromCache})> _fetchList({
    required String path,
    Map<String, String>? query,
    required Future<void> Function(List<Opportunity> items) save,
    required Future<List<Opportunity>> Function() readCache,
  }) async {
    final result = await _networkOrCache<List<Opportunity>>(
      fromNetwork: () async => ((await _api.get(path, query: query)) as List<dynamic>)
          .map((e) => Opportunity.fromJson(e as Map<String, dynamic>))
          .toList(),
      save: save,
      // An empty result (empty cache, or no offline search match) rethrows the network error.
      readCache: () async {
        final items = await readCache();
        return items.isEmpty ? null : items;
      },
    );
    return (items: result.data, fromCache: result.fromCache);
  }

  /// Tries the network first. Only when it fails with a network error is the cache
  /// read; any other error (like a server 500) is rethrown. Cache problems never
  /// hide the real result.
  Future<({T data, bool fromCache})> _networkOrCache<T>({
    required Future<T> Function() fromNetwork,
    required Future<void> Function(T data) save,
    required Future<T?> Function() readCache,
  }) async {
    final userId = Session.instance.currentUser?.id;
    final T data;
    try {
      data = await fromNetwork();
    } on ApiException catch (e) {
      if (!e.isNetworkError) rethrow;
      T? cached;
      try {
        cached = await readCache();
      } catch (_) {}
      if (cached == null) rethrow;
      return (data: cached, fromCache: true);
    }
    // The user logged out (or changed) while waiting: this answer must not fill the cache.
    if (Session.instance.currentUser?.id == userId) {
      try {
        await save(data);
      } catch (_) {}
    }
    return (data: data, fromCache: false);
  }

  /// Same rule as the server's search: active, exact location and type,
  /// and the text found in the title, company, description, location or skills.
  bool _matches(Opportunity o, {required String query, String? location, String? type}) {
    if (!o.isActive) return false;
    if (location != null && location.isNotEmpty && o.location != location) return false;
    if (type != null && type.isNotEmpty && o.type != type) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [o.title, o.company, o.description, o.location, ...o.skills]
        .join(' ')
        .toLowerCase()
        .contains(q);
  }
}
