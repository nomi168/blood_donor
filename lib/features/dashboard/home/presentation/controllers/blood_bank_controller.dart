
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/dashboard/home/data/models/blood_bank_model.dart';
import 'package:blood_donor/features/dashboard/home/domain/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';

class BloodBankController extends GetxController {
  final HomeRepository _homeRepository = HomeRepository();
  TextEditingController searchController = TextEditingController();
  List<BloodBank> bloodBankList = [];
  List<BloodBank>? filterList;
  bool isLoading = false;
  String? selectedGroup;

  @override
  void onInit() {
    getBloodBanksList();
    super.onInit();
  }

  final List<String> bloodGroups = [
    "A+",
    "B+",
    "O+",
    "AB+",
    "A-",
    "B-",
    "O-",
    "AB-"
  ];

  Future<void> getBloodBanksList() async {
    bloodBankList.clear();
    isLoading = true;
    bloodBankList = await getBloodBanks();
    isLoading = false;
    update();
  }

  void filterUsers(String? query) {
    if (query == null || query.isEmpty) {
      filterList = List.from(bloodBankList);
    } else {
      final lowerQuery = query.toLowerCase();
      filterList = bloodBankList.where((user) {
        return user.name.toLowerCase().contains(lowerQuery);
      }).toList();
    }
    update();
  }

  Future<List<BloodBank>> getBloodBanks() async {
    try {
      return await _homeRepository.getBloodBanks();
    } catch (e) {
      Helper.handleError(e, 'Error while getting blood bank data!');
      return [];
    }
  }
}

/// The way from the user to one blood bank.
class BloodBankRouteController extends GetxController with WayOnMap {
  final BloodBank bank;
  BloodBankRouteController({required this.bank});

  @override
  void onInit() {
    super.onInit();
    loadMap();
  }

  Future<void> loadMap({bool openSettings = false}) =>
      loadWay(bank.address, openSettings: openSettings);
}
