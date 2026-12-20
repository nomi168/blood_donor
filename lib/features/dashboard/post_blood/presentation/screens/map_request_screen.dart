import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/data/models/user_location_model.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/map_request_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/donor_spots.dart';
import 'package:blood_donor/features/dashboard/widgets/map_page.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shows which donors are close before the request goes out.
class MapRequestScreen extends StatelessWidget {
  final Map<String, dynamic> payload;
  final List<UserModel> userList;
  final List<UserLocationModel> userLocationList;
  final List<Map<String, dynamic>> imageList;
  final List<DonorAddress> otherDonors;
  const MapRequestScreen(
      {super.key,
      required this.payload,
      required this.userList,
      required this.userLocationList,
      this.otherDonors = const [],
      required this.imageList});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MapRequestController>(
      init: MapRequestController(
          payload: payload,
          userList: userList,
          locationList: userLocationList,
          imageList: imageList,
          otherDonors: otherDonors),
      builder: (request) {
        final int found = request.nearbyDonors.length;
        return MapPage(
          mapShare: .46,
          map: AppMap(
            hospital: request.hospital,
            donors: request.donorPlaces,
            radiusInKm: request.radiusInKm.toDouble(),
            problem: request.mapProblem,
            onRetry: request.donorOnMap,
          ),
          footer: AppButton(
            request.isSearching
                ? 'Looking for donors'
                : found > 0
                    ? 'Post and tell donors'
                    : 'Post request',
            onPressed: request.isSearching
                ? null
                : () => request
                    .sendNotificationsToNearbyDonors(request.nearbyDonors),
          ),
          children: [
            const SizedBox(height: 6),
            Row(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: RippleRings(
                  spread: 14,
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: AppColors.red, borderRadius: dropRadius(32)),
                    child: request.isSearching
                        ? const Icon(Icons.search_rounded,
                            color: AppColors.white, size: 28)
                        : TweenAnimationBuilder<double>(
                            tween: Tween(end: found.toDouble()),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (_, value, __) => Text('${value.round()}',
                                style: AppText.title
                                    .copyWith(color: AppColors.white)),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        request.isSearching
                            ? 'Looking around the hospital'
                            : found == 0
                                ? 'No donors close by'
                                : found == 1
                                    ? 'Donor close by'
                                    : 'Donors close by',
                        style: AppText.heading),
                    const SizedBox(height: 4),
                    Text(
                        found == 0 && !request.isSearching
                            ? 'Nobody with ${payload['blood']} within ${request.radiusInKm} km. You can search further.'
                            : 'With blood group ${payload['blood']}, within ${request.radiusInKm} km of the hospital.',
                        style: AppText.caption),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 28),
            RequestTicket(
              name: payload['name'] ?? '',
              image: payload['image'],
              caption: payload['blood_type'],
              group: payload['blood'] ?? '',
              hospital: payload['hospitalname'] ?? '',
              location: payload['location'] ?? '',
              when: formatWhen(payload['date'], payload['time']),
              situation: payload['situation'],
            ),
          ],
        );
      },
    );
  }
}
