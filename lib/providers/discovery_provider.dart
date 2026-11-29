import 'package:material_ui/material_ui.dart';

import '../models/provider_model.dart';
import '../models/service_model.dart';
import '../services/provider_service.dart';
import '../services/service_catalog_service.dart';

class DiscoveryProvider extends ChangeNotifier {
  DiscoveryProvider({
    ProviderService? providerService,
    ServiceCatalogService? serviceCatalogService,
  })  : _providerService = providerService ?? ProviderService(),
        _serviceCatalogService =
            serviceCatalogService ?? ServiceCatalogService();

  final ProviderService _providerService;
  final ServiceCatalogService _serviceCatalogService;

  Stream<List<ProviderModel>> watchApprovedProviders({
    String? industry,
    String? category,
  }) {
    return _providerService.watchApprovedProviders(
      industry: industry,
      category: category,
    );
  }

  Stream<List<ServiceModel>> watchActiveServices(String providerId) {
    return _serviceCatalogService.watchProviderServices(
      providerId,
      activeOnly: true,
    );
  }
}
