import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_config.dart';

class WarehouseApi {
  WarehouseApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(baseUrl ?? AppConfig.apiBaseUrl);

  final http.Client _client;
  final String _baseUrl;
  String? _token;
  SharedPreferences? _prefs;

  List<Map<String, dynamic>> _productsCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _categoriesCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _unitsCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _ordersCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _inventoryStockCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _importTicketsCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _exportTicketsCache = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _accountsCache = <Map<String, dynamic>>[];
  Map<String, dynamic> _profileCache = <String, dynamic>{};
  Map<String, dynamic> _settingsCache = <String, dynamic>{};

  static const String _storageKeyProducts = 'warehouse.cache.products';
  static const String _storageKeyCategories = 'warehouse.cache.categories';
  static const String _storageKeyUnits = 'warehouse.cache.units';
  static const String _storageKeyOrders = 'warehouse.cache.orders';
  static const String _storageKeyInventoryStock =
      'warehouse.cache.inventory.stock';
  static const String _storageKeyImportTickets =
      'warehouse.cache.inventory.imports';
  static const String _storageKeyExportTickets =
      'warehouse.cache.inventory.exports';
  static const String _storageKeyAccounts = 'warehouse.cache.accounts';
  static const String _storageKeyProfile = 'warehouse.cache.profile';
  static const String _storageKeySettings = 'warehouse.cache.settings';

  static const Duration _defaultRequestTimeout = Duration(seconds: 10);
  static const Duration _inventoryRequestTimeout = Duration(milliseconds: 500);

  static String _normalizeBaseUrl(String input) {
    final value = input.trim();
    if (value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }

  Uri _buildUri(String path, [Map<String, String>? query]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers({bool includeAuth = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (includeAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  dynamic _extractData(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      if (payload.containsKey('data')) {
        return payload['data'];
      }
      if (payload.containsKey('items')) {
        return payload['items'];
      }
      if (payload.containsKey('result')) {
        return payload['result'];
      }
    }
    return payload;
  }

  static int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    if (value is String) {
      return int.tryParse(value) ?? defaultValue;
    }
    return defaultValue;
  }

  static bool _toBool(dynamic value, {bool defaultValue = false}) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }
    return defaultValue;
  }

  static String _toStringValue(dynamic value, {String defaultValue = ''}) {
    if (value == null) {
      return defaultValue;
    }
    return value.toString();
  }

  static String _normalizeUsername(dynamic value) {
    return _toStringValue(value).trim().toLowerCase();
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool includeAuth = true,
    Duration timeout = _defaultRequestTimeout,
  }) async {
    final uri = _buildUri(path, query);
    final payload = body == null ? null : jsonEncode(body);

    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: _headers(includeAuth: includeAuth))
              .timeout(timeout);
          break;
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: _headers(includeAuth: includeAuth),
                body: payload,
              )
              .timeout(timeout);
          break;
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: _headers(includeAuth: includeAuth),
                body: payload,
              )
              .timeout(timeout);
          break;
        case 'PATCH':
          response = await _client
              .patch(
                uri,
                headers: _headers(includeAuth: includeAuth),
                body: payload,
              )
              .timeout(timeout);
          break;
        case 'DELETE':
          response = await _client
              .delete(
                uri,
                headers: _headers(includeAuth: includeAuth),
                body: payload,
              )
              .timeout(timeout);
          break;
        default:
          throw UnsupportedError('Unsupported method: $method');
      }
    } catch (error) {
      throw Exception('API request failed for $method $uri: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'API request failed for $method $uri with status ${response.statusCode}',
      );
    }

    if (response.body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(response.body);
    return _extractData(decoded);
  }

  List<Map<String, dynamic>> _toMapList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  List<Map<String, dynamic>> _cloneMapList(List<Map<String, dynamic>> source) {
    return source
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    return <String, dynamic>{};
  }

  Future<SharedPreferences?> _ensurePrefs() async {
    if (_prefs != null) {
      return _prefs;
    }

    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (error) {
      _logFallback('shared_preferences', error);
    }

    return _prefs;
  }

  Future<List<Map<String, dynamic>>> _readStoredList(String key) async {
    final prefs = await _ensurePrefs();
    if (prefs == null) {
      return <Map<String, dynamic>>[];
    }

    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return <Map<String, dynamic>>[];
    }

    try {
      return _toMapList(jsonDecode(raw));
    } catch (error) {
      _logFallback('storage:$key', error);
      return <Map<String, dynamic>>[];
    }
  }

  Future<Map<String, dynamic>> _readStoredMap(String key) async {
    final prefs = await _ensurePrefs();
    if (prefs == null) {
      return <String, dynamic>{};
    }

    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      return _toMap(jsonDecode(raw));
    } catch (error) {
      _logFallback('storage:$key', error);
      return <String, dynamic>{};
    }
  }

  void _persistList(String key, List<Map<String, dynamic>> value) {
    final snapshot = _cloneMapList(value);
    _ensurePrefs().then((prefs) {
      if (prefs == null) {
        return;
      }
      prefs.setString(key, jsonEncode(snapshot));
    });
  }

  void _persistMap(String key, Map<String, dynamic> value) {
    final snapshot = Map<String, dynamic>.from(value);
    _ensurePrefs().then((prefs) {
      if (prefs == null) {
        return;
      }
      prefs.setString(key, jsonEncode(snapshot));
    });
  }

  Map<String, dynamic> _mergeMaps(
    Map<String, dynamic> base,
    Map<String, dynamic> incoming,
  ) {
    final merged = Map<String, dynamic>.from(base);

    incoming.forEach((key, value) {
      final current = merged[key];
      if (current is Map && value is Map) {
        merged[key] = _mergeMaps(
          current.cast<String, dynamic>(),
          value.cast<String, dynamic>(),
        );
      } else {
        merged[key] = value;
      }
    });

    return merged;
  }

  Map<String, dynamic> _sanitizeProfile(Map<String, dynamic> source) {
    return <String, dynamic>{
      'name': _toStringValue(source['name'], defaultValue: 'Admin User'),
      'role': _toStringValue(source['role'], defaultValue: 'Quản trị viên'),
      'email': _toStringValue(
        source['email'],
        defaultValue: 'admin@example.com',
      ),
      'phone': _toStringValue(source['phone'], defaultValue: '0901234567'),
      'address': _toStringValue(
        source['address'],
        defaultValue: '123 Đường ABC, Quận 1, TP.HCM',
      ),
    };
  }

  String _deriveUsernameFromProfile(Map<String, dynamic> profile) {
    final email = _toStringValue(profile['email']).trim().toLowerCase();
    if (email.contains('@')) {
      final emailPrefix = email.split('@').first;
      if (emailPrefix.length >= 3) {
        return emailPrefix;
      }
    }

    final normalizedName = _toStringValue(
      profile['name'],
    ).toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (normalizedName.length >= 3) {
      return normalizedName;
    }

    return 'admin';
  }

  Future<Map<String, dynamic>> _resolveExistingProfile() async {
    if (_profileCache.isEmpty) {
      _profileCache = Map<String, dynamic>.from(
        await _readStoredMap(_storageKeyProfile),
      );
    }

    if (_profileCache.isEmpty) {
      _profileCache = _sanitizeProfile(<String, dynamic>{});
      _persistMap(_storageKeyProfile, _profileCache);
    }

    return _sanitizeProfile(_profileCache);
  }

  Future<List<Map<String, dynamic>>> _loadLocalAccounts() async {
    if (_accountsCache.isEmpty) {
      _accountsCache = _cloneMapList(
        await _readStoredList(_storageKeyAccounts),
      );
    }

    if (_accountsCache.isEmpty) {
      final profile = await _resolveExistingProfile();
      final seedUsername = _deriveUsernameFromProfile(profile);
      _accountsCache = <Map<String, dynamic>>[
        <String, dynamic>{
          'username': _normalizeUsername(seedUsername),
          'password': '123456',
          'profile': profile,
          'source': 'seed',
          'createdAt': DateTime.now().toIso8601String(),
        },
      ];
      _persistList(_storageKeyAccounts, _accountsCache);
    }

    return _cloneMapList(_accountsCache);
  }

  Future<bool> _tryLocalLogin(String username, String password) async {
    final normalizedUsername = _normalizeUsername(username);
    if (normalizedUsername.isEmpty) {
      return false;
    }

    final accounts = await _loadLocalAccounts();
    Map<String, dynamic>? matchedAccount;

    for (final account in accounts) {
      final currentUsername = _normalizeUsername(account['username']);
      if (currentUsername == normalizedUsername) {
        matchedAccount = account;
        break;
      }
    }

    if (matchedAccount == null) {
      return false;
    }

    final storedPassword = _toStringValue(matchedAccount['password']);
    if (storedPassword != password) {
      return false;
    }

    final accountProfile = _sanitizeProfile(_toMap(matchedAccount['profile']));
    _profileCache = _mergeMaps(_profileCache, accountProfile);
    _persistMap(_storageKeyProfile, _profileCache);
    _token = 'local:$normalizedUsername';
    return true;
  }

  Future<void> ensureLocalAccountSeeded() async {
    await _loadLocalAccounts();
  }

  void _logFallback(String feature, Object error) {
    debugPrint('WarehouseApi fallback for $feature: $error');
  }

  Future<List<Map<String, dynamic>>> fetchList(
    String path, {
    Map<String, String>? query,
    List<Map<String, dynamic>> fallback = const <Map<String, dynamic>>[],
    Duration timeout = _defaultRequestTimeout,
  }) async {
    try {
      final data = await _request('GET', path, query: query, timeout: timeout);
      final list = _toMapList(data);
      if (list.isNotEmpty) {
        return list;
      }
      if (data is Map<String, dynamic> && data.containsKey('list')) {
        return _toMapList(data['list']);
      }
      return fallback;
    } catch (error) {
      _logFallback(path, error);
      return fallback;
    }
  }

  Future<Map<String, dynamic>> fetchMap(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic> fallback = const <String, dynamic>{},
  }) async {
    try {
      final data = await _request('GET', path, query: query);
      final map = _toMap(data);
      if (map.isEmpty) {
        return fallback;
      }
      return map;
    } catch (error) {
      _logFallback(path, error);
      return fallback;
    }
  }

  Future<bool> postAction(
    String path, {
    Map<String, dynamic> body = const <String, dynamic>{},
    bool includeAuth = true,
  }) async {
    try {
      await _request('POST', path, body: body, includeAuth: includeAuth);
      return true;
    } catch (error) {
      _logFallback(path, error);
      return false;
    }
  }

  Future<bool> putAction(
    String path, {
    Map<String, dynamic> body = const <String, dynamic>{},
  }) async {
    try {
      await _request('PUT', path, body: body);
      return true;
    } catch (error) {
      _logFallback(path, error);
      return false;
    }
  }

  Future<bool> patchAction(
    String path, {
    Map<String, dynamic> body = const <String, dynamic>{},
  }) async {
    try {
      await _request('PATCH', path, body: body);
      return true;
    } catch (error) {
      _logFallback(path, error);
      return false;
    }
  }

  Future<bool> deleteAction(String path) async {
    try {
      await _request('DELETE', path);
      return true;
    } catch (error) {
      _logFallback(path, error);
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      final data = await _request(
        'POST',
        '/auth/login',
        body: <String, dynamic>{'username': username, 'password': password},
        includeAuth: false,
      );

      final map = _toMap(data);
      final token = _toStringValue(
        map['token'] ?? map['access_token'] ?? map['accessToken'],
      );
      if (token.isNotEmpty) {
        _token = token;
      }

      final isSuccess = _toBool(map['success'], defaultValue: true);
      return isSuccess;
    } catch (error) {
      _logFallback('/auth/login', error);
      return _tryLocalLogin(username, password);
    }
  }

  Future<Map<String, dynamic>> fetchDashboardSummary() {
    return fetchMap('/dashboard/summary');
  }

  Future<List<Map<String, dynamic>>> fetchDashboardRevenue(String period) {
    return fetchList(
      '/dashboard/revenue',
      query: <String, String>{'period': period},
    );
  }

  Future<List<Map<String, dynamic>>> fetchDashboardLowStock() {
    return fetchList('/dashboard/low-stock');
  }

  Future<List<Map<String, dynamic>>> fetchDashboardRecentOrders() {
    return fetchList('/dashboard/recent-orders');
  }

  Future<List<Map<String, dynamic>>> fetchDashboardActivities() {
    return fetchList('/dashboard/activities');
  }

  Future<List<Map<String, dynamic>>> fetchProducts() async {
    if (_productsCache.isEmpty) {
      _productsCache = _cloneMapList(
        await _readStoredList(_storageKeyProducts),
      );
    }

    final list = await fetchList(
      '/products',
      fallback: _cloneMapList(_productsCache),
    );

    if (list.isNotEmpty) {
      _productsCache = _cloneMapList(list);
      _persistList(_storageKeyProducts, _productsCache);
    }

    return _cloneMapList(list);
  }

  Future<bool> createProduct(Map<String, dynamic> payload) {
    return postAction('/products', body: payload);
  }

  Future<bool> updateProduct(int id, Map<String, dynamic> payload) {
    return putAction('/products/$id', body: payload);
  }

  Future<bool> deleteProduct(int id) {
    return deleteAction('/products/$id');
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    if (_categoriesCache.isEmpty) {
      _categoriesCache = _cloneMapList(
        await _readStoredList(_storageKeyCategories),
      );
    }

    final list = await fetchList(
      '/categories',
      fallback: _cloneMapList(_categoriesCache),
    );

    if (list.isNotEmpty) {
      _categoriesCache = _cloneMapList(list);
      _persistList(_storageKeyCategories, _categoriesCache);
    }

    return _cloneMapList(list);
  }

  Future<List<Map<String, dynamic>>> fetchUnits() async {
    if (_unitsCache.isEmpty) {
      _unitsCache = _cloneMapList(await _readStoredList(_storageKeyUnits));
    }

    final list = await fetchList(
      '/units',
      fallback: _cloneMapList(_unitsCache),
    );

    if (list.isNotEmpty) {
      _unitsCache = _cloneMapList(list);
      _persistList(_storageKeyUnits, _unitsCache);
    }

    return _cloneMapList(list);
  }

  void setProductsCache(List<Map<String, dynamic>> products) {
    _productsCache = _cloneMapList(products);
    _persistList(_storageKeyProducts, _productsCache);
  }

  void setCategoriesCache(List<Map<String, dynamic>> categories) {
    _categoriesCache = _cloneMapList(categories);
    _persistList(_storageKeyCategories, _categoriesCache);
  }

  void setUnitsCache(List<Map<String, dynamic>> units) {
    _unitsCache = _cloneMapList(units);
    _persistList(_storageKeyUnits, _unitsCache);
  }

  void setOrdersCache(List<Map<String, dynamic>> orders) {
    _ordersCache = _cloneMapList(orders);
    _persistList(_storageKeyOrders, _ordersCache);
  }

  void setInventoryStockCache(List<Map<String, dynamic>> items) {
    _inventoryStockCache = _cloneMapList(items);
    _persistList(_storageKeyInventoryStock, _inventoryStockCache);
  }

  void setImportTicketsCache(List<Map<String, dynamic>> tickets) {
    _importTicketsCache = _cloneMapList(tickets);
    _persistList(_storageKeyImportTickets, _importTicketsCache);
  }

  void setExportTicketsCache(List<Map<String, dynamic>> tickets) {
    _exportTicketsCache = _cloneMapList(tickets);
    _persistList(_storageKeyExportTickets, _exportTicketsCache);
  }

  List<Map<String, dynamic>> getCachedProducts() {
    return _cloneMapList(_productsCache);
  }

  List<Map<String, dynamic>> getCachedCategories() {
    return _cloneMapList(_categoriesCache);
  }

  List<Map<String, dynamic>> getCachedUnits() {
    return _cloneMapList(_unitsCache);
  }

  List<Map<String, dynamic>> getCachedOrders() {
    return _cloneMapList(_ordersCache);
  }

  List<Map<String, dynamic>> getCachedInventoryStock() {
    return _cloneMapList(_inventoryStockCache);
  }

  List<Map<String, dynamic>> getCachedImportTickets() {
    return _cloneMapList(_importTicketsCache);
  }

  List<Map<String, dynamic>> getCachedExportTickets() {
    return _cloneMapList(_exportTicketsCache);
  }

  Future<List<Map<String, dynamic>>> fetchOrders() async {
    if (_ordersCache.isEmpty) {
      _ordersCache = _cloneMapList(await _readStoredList(_storageKeyOrders));
    }

    final list = await fetchList(
      '/orders',
      fallback: _cloneMapList(_ordersCache),
    );
    if (list.isNotEmpty) {
      _ordersCache = _cloneMapList(list);
      _persistList(_storageKeyOrders, _ordersCache);
    }

    return _cloneMapList(list);
  }

  Future<bool> createOrder(Map<String, dynamic> payload) {
    return postAction('/orders', body: payload);
  }

  Future<bool> updateOrderStatus(String code, String status) {
    return patchAction(
      '/orders/$code/status',
      body: <String, dynamic>{'status': status},
    );
  }

  Future<List<Map<String, dynamic>>> fetchInventoryStock() async {
    if (_inventoryStockCache.isEmpty) {
      _inventoryStockCache = _cloneMapList(
        await _readStoredList(_storageKeyInventoryStock),
      );
    }

    final list = await fetchList(
      '/inventory/stock',
      timeout: _inventoryRequestTimeout,
      fallback: _cloneMapList(_inventoryStockCache),
    );

    if (list.isNotEmpty) {
      _inventoryStockCache = _cloneMapList(list);
      _persistList(_storageKeyInventoryStock, _inventoryStockCache);
    }

    return _cloneMapList(list);
  }

  Future<List<Map<String, dynamic>>> fetchImportTickets() async {
    if (_importTicketsCache.isEmpty) {
      _importTicketsCache = _cloneMapList(
        await _readStoredList(_storageKeyImportTickets),
      );
    }

    final list = await fetchList(
      '/inventory/imports',
      timeout: _inventoryRequestTimeout,
      fallback: _cloneMapList(_importTicketsCache),
    );

    if (list.isNotEmpty) {
      _importTicketsCache = _cloneMapList(list);
      _persistList(_storageKeyImportTickets, _importTicketsCache);
    }

    return _cloneMapList(list);
  }

  Future<List<Map<String, dynamic>>> fetchExportTickets() async {
    if (_exportTicketsCache.isEmpty) {
      _exportTicketsCache = _cloneMapList(
        await _readStoredList(_storageKeyExportTickets),
      );
    }

    final list = await fetchList(
      '/inventory/exports',
      timeout: _inventoryRequestTimeout,
      fallback: _cloneMapList(_exportTicketsCache),
    );

    if (list.isNotEmpty) {
      _exportTicketsCache = _cloneMapList(list);
      _persistList(_storageKeyExportTickets, _exportTicketsCache);
    }

    return _cloneMapList(list);
  }

  Future<List<Map<String, dynamic>>> fetchShipments() {
    return fetchList('/shipping');
  }

  Future<List<Map<String, dynamic>>> fetchStaff() {
    return fetchList('/staff');
  }

  Future<List<Map<String, dynamic>>> fetchNotifications() {
    return fetchList('/notifications');
  }

  Future<bool> markNotificationRead(int id) {
    return patchAction('/notifications/$id/read');
  }

  Future<bool> markAllNotificationsRead() {
    return postAction('/notifications/mark-all-read');
  }

  Future<bool> clearNotifications() {
    return deleteAction('/notifications');
  }

  Future<bool> deleteNotification(int id) {
    return deleteAction('/notifications/$id');
  }

  Future<Map<String, dynamic>> fetchProfile() async {
    if (_profileCache.isEmpty) {
      _profileCache = Map<String, dynamic>.from(
        await _readStoredMap(_storageKeyProfile),
      );
    }

    final map = await fetchMap(
      '/profile',
      fallback: Map<String, dynamic>.from(_profileCache),
    );

    final merged = _mergeMaps(_profileCache, map);
    _profileCache = Map<String, dynamic>.from(merged);
    if (_profileCache.isNotEmpty) {
      _persistMap(_storageKeyProfile, _profileCache);
    }

    return Map<String, dynamic>.from(_profileCache);
  }

  Future<bool> updateProfile(Map<String, dynamic> payload) async {
    final normalizedPayload = _toMap(payload);
    final remoteOk = await putAction('/profile', body: normalizedPayload);

    if (normalizedPayload.isNotEmpty) {
      _profileCache = _mergeMaps(_profileCache, normalizedPayload);
      _persistMap(_storageKeyProfile, _profileCache);
      return true;
    }

    return remoteOk;
  }

  Future<Map<String, dynamic>> fetchProfileStats() {
    return fetchMap('/profile/stats');
  }

  Future<Map<String, dynamic>> fetchSettings() async {
    if (_settingsCache.isEmpty) {
      _settingsCache = Map<String, dynamic>.from(
        await _readStoredMap(_storageKeySettings),
      );
    }

    final map = await fetchMap(
      '/settings',
      fallback: Map<String, dynamic>.from(_settingsCache),
    );

    final merged = _mergeMaps(_settingsCache, map);
    _settingsCache = Map<String, dynamic>.from(merged);
    if (_settingsCache.isNotEmpty) {
      _persistMap(_storageKeySettings, _settingsCache);
    }

    return Map<String, dynamic>.from(_settingsCache);
  }

  Future<bool> updateSettings(Map<String, dynamic> payload) async {
    final normalizedPayload = _toMap(payload);
    final remoteOk = await putAction('/settings', body: normalizedPayload);

    final localPayload = Map<String, dynamic>.from(normalizedPayload)
      ..remove('security');

    if (localPayload.isNotEmpty) {
      _settingsCache = _mergeMaps(_settingsCache, localPayload);
      _persistMap(_storageKeySettings, _settingsCache);
      return true;
    }

    return remoteOk;
  }

  Future<List<Map<String, dynamic>>> fetchRevenueReport(String period) {
    return fetchList(
      '/reports/revenue',
      query: <String, String>{'period': period},
    );
  }

  Future<List<Map<String, dynamic>>> fetchInventoryReport(String period) {
    return fetchList(
      '/reports/inventory',
      query: <String, String>{'period': period},
    );
  }

  Future<List<Map<String, dynamic>>> fetchOrdersReport(String period) {
    return fetchList(
      '/reports/orders',
      query: <String, String>{'period': period},
    );
  }

  Future<List<Map<String, dynamic>>> fetchInOutReport(String period) {
    return fetchList(
      '/reports/inout',
      query: <String, String>{'period': period},
    );
  }

  int toInt(dynamic value, {int defaultValue = 0}) {
    return _toInt(value, defaultValue: defaultValue);
  }

  String toStr(dynamic value, {String defaultValue = ''}) {
    return _toStringValue(value, defaultValue: defaultValue);
  }

  bool toBool(dynamic value, {bool defaultValue = false}) {
    return _toBool(value, defaultValue: defaultValue);
  }
}
