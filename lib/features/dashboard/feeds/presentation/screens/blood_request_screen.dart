import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/feeds/data/models/feed_taker_model.dart';
import 'package:blood_donor/features/dashboard/feeds/presentation/controller/blood_request_controller.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The taker's own requests. Finished ones lose their colour.
class BloodRequestScreen extends StatelessWidget {
  const BloodRequestScreen({super.key});

  Future<void> _delete(BuildContext context, BloodRequestController controller,
      FeedTakerModel taker) async {
    final bool yes = await confirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete this request?',
      message: 'Donors will no longer see it. This cannot be undone.',
      confirmLabel: 'Delete request',
      cancelLabel: 'Keep it',
    );
    if (!yes) return;
    if (await controller.deleteBloodRequest(taker.takerId)) {
      AppSnack.success('Your blood request has been deleted.');
      controller.getTakerData();
    } else {
      AppSnack.error('The request could not be deleted. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BloodRequestController>(
      init: BloodRequestController(),
      builder: (controller) => RefreshIndicator(
        color: AppColors.red,
        onRefresh: controller.getTakerRefreshData,
        child: controller.isLoading
            ? const SkeletonList(itemHeight: 210)
            : controller.takerList.isEmpty
                ? const RefreshableEmpty(
                    title: 'No blood requests yet',
                    message:
                        'Choose a blood group on the home page to post your first request.',
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: controller.takerList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, index) {
                      final FeedTakerModel taker = controller.takerList[index];
                      final bool expired = taker.status == true;
                      return Reveal(
                        index: index,
                        child: RequestTicket(
                          name: taker.name ?? '',
                          image: taker.image,
                          caption: expired ? 'Expired' : 'Open request',
                          muted: expired,
                          group: taker.blood ?? '',
                          hospital: taker.hospitalName ?? '',
                          location: taker.location ?? '',
                          when: formatWhen(taker.date, taker.time),
                          note: taker.note,
                          situation: expired ? null : taker.situation,
                          actions: [
                            if (!expired)
                              AppButton('Delete request',
                                  compact: true,
                                  style: AppButtonStyle.soft,
                                  onPressed: () =>
                                      _delete(context, controller, taker)),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
