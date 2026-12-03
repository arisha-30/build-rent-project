import 'package:get/get.dart';

import '../model/equipment_model.dart';
import 'rental_store.dart';

class HomeController extends GetxController {
  final selectedCity = 'Karachi'.obs;
  final search = ''.obs;
  final category = 'All'.obs;
  final favoritePhotos = <String>{}.obs;
  List<Equipment> get equipment => RentalStore.instance.equipment
      .where(
        (e) =>
            (category.value == 'All' || e.category == category.value) &&
            e.name.toLowerCase().contains(search.value.toLowerCase()),
      )
      .toList();
  bool isSaved(Equipment item) => favoritePhotos.contains(item.id);
  void toggleFavorite(Equipment item) {
    if (!favoritePhotos.remove(item.id)) favoritePhotos.add(item.id);
  }
}
