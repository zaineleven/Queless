import 'package:material_ui/material_ui.dart';

class Industry {
  const Industry({
    required this.id,
    required this.name,
    required this.icon,
    required this.categories,
  });

  final String id;
  final String name;
  final IconData icon;
  final List<String> categories;
}

class Industries {
  Industries._();

  static const List<Industry> all = <Industry>[
    Industry(
      id: 'healthcare',
      name: 'Healthcare',
      icon: Icons.medical_services_outlined,
      categories: <String>[
        'General Physician',
        'Dentist',
        'Dermatologist',
      ],
    ),
    Industry(
      id: 'beauty_grooming',
      name: 'Beauty & Grooming',
      icon: Icons.content_cut_outlined,
      categories: <String>[
        'Barber',
        'Hair Salon',
        'Spa',
      ],
    ),
    Industry(
      id: 'automotive',
      name: 'Automotive',
      icon: Icons.directions_car_outlined,
      categories: <String>[
        'Car Repair',
        'Bike Repair',
        'Car Wash',
      ],
    ),
  ];

  static Industry? findByName(String name) {
    for (final industry in all) {
      if (industry.name == name) {
        return industry;
      }
    }
    return null;
  }

  static List<String> categoriesFor(String industryName) {
    return findByName(industryName)?.categories ?? const <String>[];
  }
}
