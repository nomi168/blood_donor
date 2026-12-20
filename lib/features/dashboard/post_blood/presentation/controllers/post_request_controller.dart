import 'package:blood_donor/common/ui/feedback.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/domain/repository_post_request.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/core/utils/map_route.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/donor_spots.dart';
import 'package:blood_donor/features/dashboard/widgets/app_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class PostRequestController extends GetxController {
  final String bloodgroup;
  PostRequestController(
      {required this.bloodgroup, RepositoryPostRequest? postRequest})
      : _postRequest = postRequest ?? RepositoryPostRequest();
  static PostRequestController get to => Get.find();
  final RepositoryPostRequest _postRequest;
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  TextEditingController hospital = TextEditingController();
  TextEditingController location = TextEditingController();
  TextEditingController note = TextEditingController();
  TextEditingController blood = TextEditingController();
  TextEditingController unit = TextEditingController();

  List<String> bloodType = ['Blood', 'Platelets', 'Exchange Blood'];
  List<String> bloodGroups = ['A+', 'B+', 'O+', 'AB+', 'A-', 'B-', 'O-', 'AB-'];
  List<String> patientCase = ['normal', 'critical'];
  List<Map<String, dynamic>> imageList = [];

  String selectedBlood = '';

  bool isToggled = false;
  bool isTerm = false;
  String selectedValue = 'normal';
  bool isEmergencyHelp = false;
  bool isLoading = false;
  File? selectedImage;
  List<UserModel> userList = [];
  List<UserLocationModel> userLocationList = [];
  List<UserLocationModel> filteredList = [];

  @override
  void onInit() {
    if (bloodgroup.isNotEmpty) {
      blood.text = bloodgroup;
    }
    super.onInit();
    location.addListener(_addressChanged);
    _findArea();
    loadDonors();
  }

  @override
  void onClose() {
    _typing?.cancel();
    location.removeListener(_addressChanged);
    super.onClose();
  }

  // ---- the map: donors of every blood group, from the first step on

  static const int radiusInKm = 5;
  List<DonorSpot> spots = [];
  bool isFindingDonors = false;
  LatLng? hospitalPlace;

  /// Where the patient lives, until the hospital is known.
  LatLng? area;
  String? mapProblem;
  bool _donorsFailed = false;
  Timer? _typing;
  String _address = '';
  Future<void>? _loading;
  List<UserModel> _donors = [];

  /// Red ones have the chosen blood group and are close to the hospital.
  List<DonorPlace> get donorPlaces => [
        for (final DonorSpot spot in spots)
          (
            place: spot.place,
            group: spot.group,
            near: (blood.text.isEmpty || spot.group == blood.text) &&
                _isClose(spot)
          )
      ];

  bool _isClose(DonorSpot spot) =>
      hospitalPlace == null ||
      kmBetween(hospitalPlace!, spot.place) <= radiusInKm;

  /// What the map shows, in words.
  String get donorsInWords {
    if (spots.isEmpty) {
      return isFindingDonors
          ? 'Looking for donors'
          : 'No donors on the map yet';
    }
    final String group = blood.text;
    final int all = spots.where(_isClose).length;
    final int same =
        spots.where((it) => it.group == group && _isClose(it)).length;
    return '$all ${all == 1 ? 'donor' : 'donors'}'
        '${hospitalPlace == null ? '' : ' within $radiusInKm km'}'
        '${group.isEmpty ? '' : ', $same with $group'}';
  }

  Future<void> _findArea() async {
    if (!Get.isRegistered<UserController>()) return;
    try {
      area = await findPlace(UserController.to.userModel?.location ?? '');
      if (!isClosed) update();
    } catch (e) {
      logError('The area is not known: ${e.runtimeType}');
    }
  }

  void _addressChanged() {
    final String text = location.text.trim();
    if (text == _address) return;
    _address = text;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 900), _findHospital);
  }

  Future<void> _findHospital() async {
    final String text = _address;
    LatLng? place;
    String? problem;
    try {
      place = await findPlace(text);
      if (place == null && text.isNotEmpty) {
        problem = 'This address is not on the map.';
      }
    } catch (e) {
      problem = 'The address could not be looked up. Check your internet.';
    }
    // Something else was typed in the meantime
    if (isClosed || text != _address) return;
    hospitalPlace = place;
    mapProblem = problem;
    update();
  }

  void retryMap() {
    mapProblem = null;
    update();
    if (_donorsFailed) loadDonors();
    if (_address.isNotEmpty && hospitalPlace == null) _findHospital();
  }

  /// All donors with their addresses. Asked once, and again after an error.
  Future<void> loadDonors() => _loading ??= _loadDonors();

  Future<void> _loadDonors() async {
    isFindingDonors = true;
    _donorsFailed = false;
    update();
    try {
      final (users, places) = await (
        _postRequest.getUserData(''),
        _postRequest.getDonorLocations()
      ).wait;
      _donors = users;
      userLocationList = places;
    } catch (e) {
      logError('Donors could not be loaded: $e');
      _loading = null;
      _donorsFailed = true;
      isFindingDonors = false;
      if (isClosed) return;
      mapProblem = 'Donors could not be loaded. Check your internet.';
      update();
      return;
    }
    _showDonors();
  }

  Future<void> _showDonors() async {
    spots = [];
    // The chosen blood group first
    final List<DonorAddress> all = _addresses((_) => true)
      ..sort((a, b) =>
          (a.group == blood.text ? 0 : 1) - (b.group == blood.text ? 0 : 1));
    await findSpots(all, (found) {
      spots = [...spots, ...found];
      update();
    }, isStopped: () => isClosed);
    isFindingDonors = false;
    if (!isClosed) update();
  }

  List<DonorAddress> _addresses(bool Function(UserModel) test) {
    final Map<String, UserModel> donors = {
      for (final UserModel donor in _donors) donor.id: donor
    };
    return [
      for (final UserLocationModel it in userLocationList)
        if (donors[it.userId] case final UserModel donor when test(donor))
          (address: it.userLcoation, group: donor.bloodgroup)
    ];
  }

  List<DonorAddress> get otherDonors =>
      _addresses((donor) => donor.bloodgroup != blood.text.trim());

  /// The donors who will be asked: those with the chosen blood group.
  Future<void> prepareDonors() async {
    showLoader('please wait...');
    await loadDonors();
    await EasyLoading.dismiss();
    if (_donorsFailed) {
      AppSnack.error('Donors could not be loaded. Check your internet.');
    }
    userList = _donors
        .where((donor) => donor.bloodgroup == blood.text.trim())
        .toList();
    final Map<String, UserModel> asked = {
      for (final UserModel donor in userList) donor.id: donor
    };
    filteredList =
        userLocationList.where((it) => asked.containsKey(it.userId)).toList();
    imageList = [
      for (final it in filteredList)
        {'user_id': it.userId, 'image': asked[it.userId]!.image}
    ];
  }

  Future<void> getCurrentAddress() async {
    try {
      isLoading = true;
      update();

      // Request permission if not granted
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          AppSnack.error("Location permission denied.");

          isLoading = false;
          update();

          return;
        }
      }

      String locations = "";
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      const apiKey = "AIzaSyC0t7rU7N_NM5EJDsRAVpVYZrYWmUWwmPY";
      final url =
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=$apiKey";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        locations = data['results'][0]['formatted_address'];
      }
      if (locations.isNotEmpty) {
        location.text = locations;
      } else {
        AppSnack.error("Your address could not be found. Please type it.");
      }
    } catch (e) {
      AppSnack.error(
          "Your location could not be found. Turn it on, or type the address.");
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != selectedDate) {
      selectedDate = picked;
      update();
    }
  }

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null && picked != selectedTime) {
      selectedTime = picked;
      update();
    }
  }

  Future<void> pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      selectedImage = File(pickedFile.path);
      update();
    }
  }
}
