import 'package:build_rent_proj/model/equipment_model.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final selectedCity = 'Karachi'.obs;
  final isFavorite = false.obs;
  final excavators = const [
    Equipment('380 Excavator', 'excavator', 15000, '2.5 ' ),
    Equipment('Hitachi Excavator', 'hitachi', 14000, '3.1 ' ),
    Equipment('Komatsu PC210', 'komatsu', 16000, '2.5 ' ),
  ];

  Equipment get komatsu => excavators.last;
  final mixer = const Equipment('Concrete Mixer', 'mixer', 3000, '');

  // Both equipment screens render this list.
  List<Equipment> get equipment => [...excavators, mixer];

  final favoritePhotos = <String>{}.obs;

  bool isSaved(Equipment item) {
    if (item.photo == mixer.photo) {
      return isFavorite.value;
    }
    return favoritePhotos.contains(item.photo);
  }

  void toggleFavorite(Equipment item) {
    if (item.photo == mixer.photo) {
      isFavorite.toggle();
    } else if (favoritePhotos.contains(item.photo)) {
      favoritePhotos.remove(item.photo);
    } else {
      favoritePhotos.add(item.photo);
    }
  }
}
