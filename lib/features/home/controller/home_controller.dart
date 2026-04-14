// import 'package:get/get.dart';

// class HomeController extends GetxController {

//   final currentIndex = 0.obs;

//   void changeTab(int index) {
//     currentIndex.value = index;
//   }
// }

import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class HomeController extends GetxController {
  final currentIndex = 0.obs;
  final previousIndex = Rxn<int>(); // Add this line

  void changeTab(int index) {
    previousIndex.value = currentIndex.value; // Add this line
    currentIndex.value = index;
  }
}
