import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/provider_model.dart';
import '../models/service_model.dart';
import '../services/provider_service.dart';
import '../services/service_catalog_service.dart';

class BusinessProvider extends ChangeNotifier {
  BusinessProvider({
    ProviderService? providerService,
    ServiceCatalogService? serviceCatalogService,
  })  : _providerService = providerService ?? ProviderService(),
        _serviceCatalogService =
            serviceCatalogService ?? ServiceCatalogService();

  final ProviderService _providerService;
  final ServiceCatalogService _serviceCatalogService;

  StreamSubscription<ProviderModel?>? _providerSub;
  StreamSubscription<List<ServiceModel>>? _servicesSub;

  String? _currentOwnerId;
  ProviderModel? _myProvider;
  List<ServiceModel> _myServices = const <ServiceModel>[];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  ProviderModel? get myProvider => _myProvider;
  List<ServiceModel> get myServices => _myServices;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void bindToUser(String? ownerId) {
    if (_currentOwnerId == ownerId) {
      return;
    }

    _currentOwnerId = ownerId;
    _providerSub?.cancel();
    _servicesSub?.cancel();
    _providerSub = null;
    _servicesSub = null;
    _myProvider = null;
    _myServices = const <ServiceModel>[];
    _errorMessage = null;

    if (ownerId == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _providerSub = _providerService.watchProviderByOwner(ownerId).listen(
      (provider) {
        _myProvider = provider;
        _isLoading = false;
        _subscribeServices(provider?.id);
        notifyListeners();
      },
      onError: (_) {
        _errorMessage = 'Failed to load business profile.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void _subscribeServices(String? providerId) {
    _servicesSub?.cancel();
    _servicesSub = null;

    if (providerId == null) {
      _myServices = const <ServiceModel>[];
      return;
    }

    _servicesSub = _serviceCatalogService
        .watchProviderServices(providerId, activeOnly: false)
        .listen(
      (services) {
        _myServices = services;
        notifyListeners();
      },
      onError: (_) {
        _errorMessage = 'Failed to load services.';
        notifyListeners();
      },
    );
  }

  Future<bool> submitApplication({
    required String businessName,
    required String industry,
    required String category,
    required String description,
    required String phone,
    required String address,
  }) async {
    final ownerId = _currentOwnerId;
    if (ownerId == null) {
      _errorMessage = 'You must be signed in to register a business.';
      notifyListeners();
      return false;
    }

    _setSubmitting(true);
    _errorMessage = null;

    try {
      await _providerService.submitProviderApplication(
        ownerId: ownerId,
        businessName: businessName,
        industry: industry,
        category: category,
        description: description,
        phone: phone,
        address: address,
      );
      return true;
    } on StateError catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Could not submit business profile. Please try again.';
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  Future<bool> toggleOpenStatus(bool isOpen) async {
    final provider = _myProvider;
    if (provider == null || !provider.isApproved) {
      return false;
    }

    _setSubmitting(true);
    _errorMessage = null;

    try {
      await _providerService.updateProviderOpenStatus(
        providerId: provider.id,
        isOpen: isOpen,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Could not update business open status.';
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  Future<bool> addService({
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
  }) async {
    final provider = _myProvider;
    if (provider == null || !provider.isApproved) {
      return false;
    }

    _setSubmitting(true);
    _errorMessage = null;

    try {
      await _serviceCatalogService.addService(
        providerId: provider.id,
        name: name,
        description: description,
        price: price,
        durationMinutes: durationMinutes,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Could not add service. Please try again.';
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  Future<bool> updateService(ServiceModel service) async {
    final provider = _myProvider;
    if (provider == null || !provider.isApproved) {
      return false;
    }

    _setSubmitting(true);
    _errorMessage = null;

    try {
      await _serviceCatalogService.updateService(
        providerId: provider.id,
        service: service,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Could not update service. Please try again.';
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  Future<bool> toggleServiceActive(ServiceModel service, bool isActive) async {
    final provider = _myProvider;
    if (provider == null || !provider.isApproved) {
      return false;
    }

    _errorMessage = null;
    try {
      await _serviceCatalogService.setServiceActive(
        providerId: provider.id,
        serviceId: service.id,
        isActive: isActive,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Could not update service availability.';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _providerSub?.cancel();
    _servicesSub?.cancel();
    super.dispose();
  }
}
