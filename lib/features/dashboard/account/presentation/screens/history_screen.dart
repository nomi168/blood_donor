import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/data/models/history_model.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/history_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Past donations, threaded on one vessel.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDonor = UserController.to.userModel!.type == 'donor';
    return Scaffold(
      appBar: const AppTopBar('History'),
      body: SafeArea(
        child: GetBuilder<HistoryController>(
          init: HistoryController(),
          builder: (controller) {
            final List<BloodHistoryModel> history = controller.historyList;
            if (history.isEmpty) {
              return controller.isLoading
                  ? const SkeletonList(itemHeight: 90)
                  : EmptyView(
                      title: 'No donations yet',
                      message: isDonor
                          ? 'People you give blood to will be listed here.'
                          : 'Donors who give you blood will be listed here.');
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: history.length + 1,
              itemBuilder: (_, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                        isDonor
                            ? 'You gave blood ${history.length == 1 ? 'once' : '${history.length} times'}'
                            : 'You received blood ${history.length == 1 ? 'once' : '${history.length} times'}',
                        style: AppText.title),
                  );
                }
                final BloodHistoryModel item = history[index - 1];
                return Reveal(
                  index: index,
                  child: _HistoryRow(
                    name: isDonor ? item.takername : item.donorname,
                    email: isDonor ? item.takeremail : item.donoremail,
                    blood: isDonor ? item.takerblood : item.donorblood,
                    image: isDonor ? item.takerimage : item.donorimage,
                    isLast: index == history.length,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String name;
  final String email;
  final String blood;
  final String image;
  final bool isLast;
  const _HistoryRow(
      {required this.name,
      required this.email,
      required this.blood,
      required this.image,
      required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 50,
          child: Stack(alignment: Alignment.topCenter, children: [
            if (!isLast)
              Positioned(
                  top: 30,
                  bottom: 0,
                  child: Container(width: 8, color: AppColors.blushStrong)),
            BloodDropBadge(blood, size: 50),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: AppCard(
              tip: Alignment.topLeft,
              padding: const EdgeInsets.all(14),
              child: PersonHeader(name: name, imageUrl: image, caption: email),
            ),
          ),
        ),
      ]),
    );
  }
}
