import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/dashboard/account/data/models/voucher_model.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/voucher_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class VoucherScreen extends StatelessWidget {
  const VoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Vouchers'),
      body: SafeArea(
        child: GetBuilder<VoucherController>(
          init: VoucherController(),
          builder: (controller) => controller.voucherList.isEmpty
              ? controller.isLoading
                  ? const SkeletonList(itemHeight: 190)
                  : const EmptyView(
                      title: 'No vouchers yet',
                      message:
                          'After you donate blood, a thank-you voucher will appear here.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: controller.voucherList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, index) => Reveal(
                      index: index,
                      child:
                          _VoucherTicket(voucher: controller.voucherList[index])),
                ),
        ),
      ),
    );
  }
}

class _VoucherTicket extends StatelessWidget {
  final VoucherModel voucher;
  const _VoucherTicket({required this.voucher});

  @override
  Widget build(BuildContext context) {
    final DateFormat day = DateFormat('d MMM yyyy');
    final bool over = voucher.endDate.isBefore(DateTime.now());
    return BloodTicket(
      group: voucher.blood,
      tabCaption: over ? 'ended' : 'thank you',
      muted: over,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(voucher.title, style: AppText.heading),
          if (voucher.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(voucher.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption),
          ],
          const SizedBox(height: 8),
          InfoLine(Icons.person_outline_rounded, voucher.name,
              color: AppColors.ink),
          InfoLine(Icons.phone_outlined, voucher.number),
          InfoLine(Icons.event_outlined,
              '${day.format(voucher.startDate)} to ${day.format(voucher.endDate)}'),
          if (voucher.designPath.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppButton('Open voucher',
                compact: true,
                style: over ? AppButtonStyle.soft : AppButtonStyle.filled,
                onPressed: () => openPage(
                    context,
                    Scaffold(
                      appBar: AppTopBar(voucher.designName.isEmpty
                          ? voucher.title
                          : voucher.designName),
                      body: SfPdfViewer.network(voucher.designPath),
                    ))),
          ],
        ],
      ),
    );
  }
}
