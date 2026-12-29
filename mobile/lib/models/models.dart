class WardSummary {
  final int id;
  final String code;
  final String name;
  final String localBodyName;
  final String district;
  final double plasticLimit3mKg;
  final double monthlyFeeAmount;
  final String? supportPhone;
  final String? supportEmail;
  final String? officeHours;
  final String? officeAddress;

  const WardSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.localBodyName,
    required this.district,
    required this.plasticLimit3mKg,
    required this.monthlyFeeAmount,
    this.supportPhone,
    this.supportEmail,
    this.officeHours,
    this.officeAddress,
  });

  factory WardSummary.fromJson(Map<String, dynamic> json) => WardSummary(
        id: (json['id'] as num).toInt(),
        code: json['code'] ?? '',
        name: json['name'] ?? '',
        localBodyName: json['localBodyName'] ?? '',
        district: json['district'] ?? '',
        plasticLimit3mKg: _toDouble(json['plasticLimit3mKg']),
        monthlyFeeAmount: _toDouble(json['monthlyFeeAmount']),
        supportPhone: json['supportPhone'],
        supportEmail: json['supportEmail'],
        officeHours: json['officeHours'],
        officeAddress: json['officeAddress'],
      );
}

class WorkerSummary {
  final int id;
  final String workerCode;
  final String displayName;
  final String? phone;

  const WorkerSummary({
    required this.id,
    required this.workerCode,
    required this.displayName,
    this.phone,
  });

  factory WorkerSummary.fromJson(Map<String, dynamic> json) => WorkerSummary(
        id: (json['id'] as num).toInt(),
        workerCode: json['workerCode'] ?? '',
        displayName: json['displayName'] ?? '',
        phone: json['phone'],
      );
}

class NextPickup {
  final int scheduleId;
  final DateTime scheduledDate;
  final String timeSlot;
  final String availabilityStatus;
  final String? householdNote;
  final WorkerSummary? worker;

  const NextPickup({
    required this.scheduleId,
    required this.scheduledDate,
    required this.timeSlot,
    required this.availabilityStatus,
    this.householdNote,
    this.worker,
  });

  factory NextPickup.fromJson(Map<String, dynamic> json) => NextPickup(
        scheduleId: (json['scheduleId'] as num).toInt(),
        scheduledDate: DateTime.parse(json['scheduledDate']),
        timeSlot: json['timeSlot'] ?? '',
        availabilityStatus: json['availabilityStatus'] ?? 'PENDING',
        householdNote: json['householdNote'],
        worker: json['worker'] != null ? WorkerSummary.fromJson(json['worker']) : null,
      );
}

class PlasticAlert {
  final bool aboveLimit;
  final double currentMonthKg;
  final double total3MonthKg;
  final double wardLimitKg;
  final String messageEn;
  final String messageMl;

  const PlasticAlert({
    required this.aboveLimit,
    required this.currentMonthKg,
    required this.total3MonthKg,
    required this.wardLimitKg,
    required this.messageEn,
    required this.messageMl,
  });

  factory PlasticAlert.fromJson(Map<String, dynamic> json) => PlasticAlert(
        aboveLimit: json['aboveLimit'] == true,
        currentMonthKg: _toDouble(json['currentMonthKg']),
        total3MonthKg: _toDouble(json['total3MonthKg']),
        wardLimitKg: _toDouble(json['wardLimitKg']),
        messageEn: json['messageEn'] ?? '',
        messageMl: json['messageMl'] ?? '',
      );
}

class EcoImpact {
  final double totalWeightKg;
  final double totalPlasticKg;
  final int totalBottles;
  final int totalCovers;
  final int totalPickups;
  final double estimatedCo2SavedKg;

  const EcoImpact({
    required this.totalWeightKg,
    required this.totalPlasticKg,
    required this.totalBottles,
    required this.totalCovers,
    required this.totalPickups,
    required this.estimatedCo2SavedKg,
  });

  factory EcoImpact.fromJson(Map<String, dynamic> json) => EcoImpact(
        totalWeightKg: _toDouble(json['totalWeightKg']),
        totalPlasticKg: _toDouble(json['totalPlasticKg']),
        totalBottles: (json['totalBottles'] as num?)?.toInt() ?? 0,
        totalCovers: (json['totalCovers'] as num?)?.toInt() ?? 0,
        totalPickups: (json['totalPickups'] as num?)?.toInt() ?? 0,
        estimatedCo2SavedKg: _toDouble(json['estimatedCo2SavedKg']),
      );
}

class DashboardData {
  final String fullName;
  final String initials;
  final bool verified;
  final String houseNumber;
  final String locality;
  final String wardName;
  final String localBodyName;
  final String district;
  final String preferredLanguage;
  final int tokenBalance;
  final double rupeeValue;
  final int tokensPerRupee;
  final int unreadNotificationCount;
  final PlasticAlert plasticAlert;
  final NextPickup? nextPickup;
  final EcoImpact ecoImpact;

  const DashboardData({
    required this.fullName,
    required this.initials,
    required this.verified,
    required this.houseNumber,
    required this.locality,
    required this.wardName,
    required this.localBodyName,
    required this.district,
    required this.preferredLanguage,
    required this.tokenBalance,
    required this.rupeeValue,
    required this.tokensPerRupee,
    required this.unreadNotificationCount,
    required this.plasticAlert,
    this.nextPickup,
    required this.ecoImpact,
  });

  String get addressLine => 'House $houseNumber • $locality, $wardName';

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        fullName: json['fullName'] ?? '',
        initials: json['initials'] ?? 'HH',
        verified: json['verified'] == true,
        houseNumber: json['houseNumber'] ?? '',
        locality: json['locality'] ?? '',
        wardName: json['wardName'] ?? '',
        localBodyName: json['localBodyName'] ?? '',
        district: json['district'] ?? '',
        preferredLanguage: json['preferredLanguage'] ?? 'en',
        tokenBalance: (json['tokenBalance'] as num?)?.toInt() ?? 0,
        rupeeValue: _toDouble(json['rupeeValue']),
        tokensPerRupee: (json['tokensPerRupee'] as num?)?.toInt() ?? 10,
        unreadNotificationCount: (json['unreadNotificationCount'] as num?)?.toInt() ?? 0,
        plasticAlert: PlasticAlert.fromJson(json['plasticAlert'] ?? {}),
        nextPickup: json['nextPickup'] != null ? NextPickup.fromJson(json['nextPickup']) : null,
        ecoImpact: EcoImpact.fromJson(json['ecoImpact'] ?? {}),
      );
}

class RescheduleSlots {
  final List<DateTime> dates;
  final List<String> timeSlots;

  const RescheduleSlots({required this.dates, required this.timeSlots});

  factory RescheduleSlots.fromJson(Map<String, dynamic> json) => RescheduleSlots(
        dates: (json['dates'] as List? ?? []).map((d) => DateTime.parse(d.toString())).toList(),
        timeSlots: (json['timeSlots'] as List? ?? []).map((s) => s.toString()).toList(),
      );
}

class MonthlyPlasticBar {
  final String monthKey;
  final String monthLabel;
  final double kg;
  final String statusLevel;

  const MonthlyPlasticBar({
    required this.monthKey,
    required this.monthLabel,
    required this.kg,
    required this.statusLevel,
  });

  factory MonthlyPlasticBar.fromJson(Map<String, dynamic> json) => MonthlyPlasticBar(
        monthKey: json['monthKey'] ?? '',
        monthLabel: json['monthLabel'] ?? '',
        kg: _toDouble(json['kg']),
        statusLevel: json['statusLevel'] ?? 'OK',
      );
}

class PickupRecord {
  final int id;
  final DateTime pickupDate;
  final String summaryText;
  final double weightKg;
  final double plasticWeightKg;
  final int bottleCount;
  final int coverCount;
  final String verificationSource;
  final String? photoUrl;
  final int tokensAwarded;
  final String status;
  final String? reviewNote;

  const PickupRecord({
    required this.id,
    required this.pickupDate,
    required this.summaryText,
    required this.weightKg,
    required this.plasticWeightKg,
    required this.bottleCount,
    required this.coverCount,
    required this.verificationSource,
    this.photoUrl,
    required this.tokensAwarded,
    required this.status,
    this.reviewNote,
  });

  factory PickupRecord.fromJson(Map<String, dynamic> json) => PickupRecord(
        id: (json['id'] as num).toInt(),
        pickupDate: DateTime.parse(json['pickupDate']),
        summaryText: json['summaryText'] ?? '',
        weightKg: _toDouble(json['weightKg']),
        plasticWeightKg: _toDouble(json['plasticWeightKg']),
        bottleCount: (json['bottleCount'] as num?)?.toInt() ?? 0,
        coverCount: (json['coverCount'] as num?)?.toInt() ?? 0,
        verificationSource: json['verificationSource'] ?? 'MANUAL_COUNT',
        photoUrl: json['photoUrl'],
        tokensAwarded: (json['tokensAwarded'] as num?)?.toInt() ?? 0,
        status: json['status'] ?? 'PENDING_REVIEW',
        reviewNote: json['reviewNote'],
      );
}

class HistoryData {
  final String houseNumber;
  final String locality;
  final String wardName;
  final double plasticLimit3mKg;
  final bool aboveLimit;
  final List<MonthlyPlasticBar> monthlyUsage;
  final List<PickupRecord> pastPickups;

  const HistoryData({
    required this.houseNumber,
    required this.locality,
    required this.wardName,
    required this.plasticLimit3mKg,
    required this.aboveLimit,
    required this.monthlyUsage,
    required this.pastPickups,
  });

  String get addressLine => 'House $houseNumber • $locality, $wardName';

  factory HistoryData.fromJson(Map<String, dynamic> json) => HistoryData(
        houseNumber: json['houseNumber'] ?? '',
        locality: json['locality'] ?? '',
        wardName: json['wardName'] ?? '',
        plasticLimit3mKg: _toDouble(json['plasticLimit3mKg']),
        aboveLimit: json['aboveLimit'] == true,
        monthlyUsage: (json['monthlyUsage'] as List? ?? [])
            .map((e) => MonthlyPlasticBar.fromJson(e))
            .toList(),
        pastPickups: (json['pastPickups'] as List? ?? [])
            .map((e) => PickupRecord.fromJson(e))
            .toList(),
      );
}

class RewardPartner {
  final int id;
  final String code;
  final String name;
  final String? nameMl;
  final String subtitle;
  final String? subtitleMl;
  final String iconKey;
  final String category;
  final int minTokens;
  final int maxTokens;
  final int voucherValidityDays;

  const RewardPartner({
    required this.id,
    required this.code,
    required this.name,
    this.nameMl,
    required this.subtitle,
    this.subtitleMl,
    required this.iconKey,
    required this.category,
    required this.minTokens,
    required this.maxTokens,
    required this.voucherValidityDays,
  });

  String localizedName(String lang) => (lang == 'ml' && nameMl != null && nameMl!.isNotEmpty) ? nameMl! : name;
  String localizedSubtitle(String lang) =>
      (lang == 'ml' && subtitleMl != null && subtitleMl!.isNotEmpty) ? subtitleMl! : subtitle;

  factory RewardPartner.fromJson(Map<String, dynamic> json) => RewardPartner(
        id: (json['id'] as num).toInt(),
        code: json['code'] ?? '',
        name: json['name'] ?? '',
        nameMl: json['nameMl'],
        subtitle: json['subtitle'] ?? '',
        subtitleMl: json['subtitleMl'],
        iconKey: json['iconKey'] ?? 'store',
        category: json['category'] ?? 'RETAIL',
        minTokens: (json['minTokens'] as num?)?.toInt() ?? 500,
        maxTokens: (json['maxTokens'] as num?)?.toInt() ?? 10000,
        voucherValidityDays: (json['voucherValidityDays'] as num?)?.toInt() ?? 7,
      );
}

class WalletTransaction {
  final int id;
  final String type;
  final int amountTokens;
  final int balanceAfter;
  final String description;
  final String? descriptionMl;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amountTokens,
    required this.balanceAfter,
    required this.description,
    this.descriptionMl,
    required this.createdAt,
  });

  String localizedDesc(String lang) =>
      (lang == 'ml' && descriptionMl != null && descriptionMl!.isNotEmpty) ? descriptionMl! : description;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
        id: (json['id'] as num).toInt(),
        type: json['type'] ?? 'CREDIT',
        amountTokens: (json['amountTokens'] as num?)?.toInt() ?? 0,
        balanceAfter: (json['balanceAfter'] as num?)?.toInt() ?? 0,
        description: json['description'] ?? '',
        descriptionMl: json['descriptionMl'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class WalletData {
  final int tokenBalance;
  final double rupeeValue;
  final int tokensPerRupee;
  final int minRedeemTokens;
  final bool redeemUnlocked;
  final List<RewardPartner> partners;
  final List<WalletTransaction> recentTransactions;

  const WalletData({
    required this.tokenBalance,
    required this.rupeeValue,
    required this.tokensPerRupee,
    required this.minRedeemTokens,
    required this.redeemUnlocked,
    required this.partners,
    required this.recentTransactions,
  });

  factory WalletData.fromJson(Map<String, dynamic> json) => WalletData(
        tokenBalance: (json['tokenBalance'] as num?)?.toInt() ?? 0,
        rupeeValue: _toDouble(json['rupeeValue']),
        tokensPerRupee: (json['tokensPerRupee'] as num?)?.toInt() ?? 10,
        minRedeemTokens: (json['minRedeemTokens'] as num?)?.toInt() ?? 500,
        redeemUnlocked: json['redeemUnlocked'] == true,
        partners: (json['partners'] as List? ?? []).map((e) => RewardPartner.fromJson(e)).toList(),
        recentTransactions: (json['recentTransactions'] as List? ?? [])
            .map((e) => WalletTransaction.fromJson(e))
            .toList(),
      );
}

class VoucherItem {
  final int id;
  final String partnerCode;
  final String partnerName;
  final String? partnerNameMl;
  final String voucherCode;
  final String backupCode;
  final int tokensSpent;
  final double discountInr;
  final String status;
  final DateTime expiresAt;
  final DateTime? redeemedAt;
  final DateTime createdAt;

  const VoucherItem({
    required this.id,
    required this.partnerCode,
    required this.partnerName,
    this.partnerNameMl,
    required this.voucherCode,
    required this.backupCode,
    required this.tokensSpent,
    required this.discountInr,
    required this.status,
    required this.expiresAt,
    this.redeemedAt,
    required this.createdAt,
  });

  String get formattedBackupCode => backupCode.length == 6
      ? '${backupCode.substring(0, 3)} ${backupCode.substring(3)}'
      : backupCode;

  String localizedPartnerName(String lang) =>
      (lang == 'ml' && partnerNameMl != null && partnerNameMl!.isNotEmpty) ? partnerNameMl! : partnerName;

  factory VoucherItem.fromJson(Map<String, dynamic> json) => VoucherItem(
        id: (json['id'] as num).toInt(),
        partnerCode: json['partnerCode'] ?? '',
        partnerName: json['partnerName'] ?? '',
        partnerNameMl: json['partnerNameMl'],
        voucherCode: json['voucherCode'] ?? '',
        backupCode: json['backupCode'] ?? '',
        tokensSpent: (json['tokensSpent'] as num?)?.toInt() ?? 0,
        discountInr: _toDouble(json['discountInr']),
        status: json['status'] ?? 'ACTIVE',
        expiresAt: DateTime.parse(json['expiresAt']),
        redeemedAt: json['redeemedAt'] != null ? DateTime.parse(json['redeemedAt']) : null,
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class ProfileData {
  final int userId;
  final int householdId;
  final String fullName;
  final String initials;
  final String? email;
  final String? phone;
  final bool verified;
  final String houseNumber;
  final String locality;
  final String wardName;
  final String localBodyName;
  final String district;
  final String houseQrCode;
  final int tokenBalance;
  final double rupeeValue;
  final double monthlyFeeAmount;
  final bool monthlyFeePaid;
  final DateTime? feePaidUntil;
  final String preferredLanguage;
  final WardSummary supportInfo;

  const ProfileData({
    required this.userId,
    required this.householdId,
    required this.fullName,
    required this.initials,
    this.email,
    this.phone,
    required this.verified,
    required this.houseNumber,
    required this.locality,
    required this.wardName,
    required this.localBodyName,
    required this.district,
    required this.houseQrCode,
    required this.tokenBalance,
    required this.rupeeValue,
    required this.monthlyFeeAmount,
    required this.monthlyFeePaid,
    this.feePaidUntil,
    required this.preferredLanguage,
    required this.supportInfo,
  });

  String get addressLine1 => 'House $houseNumber • $locality, $wardName';
  String get addressLine2 => '$localBodyName, $district';

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
        userId: (json['userId'] as num).toInt(),
        householdId: (json['householdId'] as num).toInt(),
        fullName: json['fullName'] ?? '',
        initials: json['initials'] ?? 'HH',
        email: json['email'],
        phone: json['phone'],
        verified: json['verified'] == true,
        houseNumber: json['houseNumber'] ?? '',
        locality: json['locality'] ?? '',
        wardName: json['wardName'] ?? '',
        localBodyName: json['localBodyName'] ?? '',
        district: json['district'] ?? '',
        houseQrCode: json['houseQrCode'] ?? '',
        tokenBalance: (json['tokenBalance'] as num?)?.toInt() ?? 0,
        rupeeValue: _toDouble(json['rupeeValue']),
        monthlyFeeAmount: _toDouble(json['monthlyFeeAmount']),
        monthlyFeePaid: json['monthlyFeePaid'] == true,
        feePaidUntil: json['feePaidUntil'] != null ? DateTime.parse(json['feePaidUntil']) : null,
        preferredLanguage: json['preferredLanguage'] ?? 'en',
        supportInfo: WardSummary.fromJson(json['supportInfo'] ?? {}),
      );
}

class AppNotificationItem {
  final int id;
  final String title;
  final String? titleMl;
  final String message;
  final String? messageMl;
  final String type;
  final bool read;
  final DateTime createdAt;

  const AppNotificationItem({
    required this.id,
    required this.title,
    this.titleMl,
    required this.message,
    this.messageMl,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  String localizedTitle(String lang) =>
      (lang == 'ml' && titleMl != null && titleMl!.isNotEmpty) ? titleMl! : title;
  String localizedMessage(String lang) =>
      (lang == 'ml' && messageMl != null && messageMl!.isNotEmpty) ? messageMl! : message;

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) => AppNotificationItem(
        id: (json['id'] as num).toInt(),
        title: json['title'] ?? '',
        titleMl: json['titleMl'],
        message: json['message'] ?? '',
        messageMl: json['messageMl'],
        type: json['type'] ?? 'SYSTEM',
        read: json['read'] == true,
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class SupportTicket {
  final int id;
  final String wardName;
  final String subject;
  final String message;
  final String status;
  final String? resolutionNote;
  final DateTime createdAt;

  const SupportTicket({
    required this.id,
    required this.wardName,
    required this.subject,
    required this.message,
    required this.status,
    this.resolutionNote,
    required this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: (json['id'] as num).toInt(),
        wardName: json['wardName'] ?? '',
        subject: json['subject'] ?? '',
        message: json['message'] ?? '',
        status: json['status'] ?? 'OPEN',
        resolutionNote: json['resolutionNote'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class SupportOverview {
  final WardSummary wardSupport;
  final List<SupportTicket> tickets;

  const SupportOverview({required this.wardSupport, required this.tickets});

  factory SupportOverview.fromJson(Map<String, dynamic> json) => SupportOverview(
        wardSupport: WardSummary.fromJson(json['wardSupport'] ?? {}),
        tickets: (json['tickets'] as List? ?? []).map((e) => SupportTicket.fromJson(e)).toList(),
      );
}

class FeePaymentItem {
  final int id;
  final String billingMonth;
  final double amountInr;
  final String paymentMethod;
  final String receiptNumber;
  final String status;
  final String? collectedBy;
  final DateTime? paidAt;

  const FeePaymentItem({
    required this.id,
    required this.billingMonth,
    required this.amountInr,
    required this.paymentMethod,
    required this.receiptNumber,
    required this.status,
    this.collectedBy,
    this.paidAt,
  });

  factory FeePaymentItem.fromJson(Map<String, dynamic> json) => FeePaymentItem(
        id: (json['id'] as num).toInt(),
        billingMonth: json['billingMonth'] ?? '',
        amountInr: _toDouble(json['amountInr']),
        paymentMethod: json['paymentMethod'] ?? 'CASH_WORKER',
        receiptNumber: json['receiptNumber'] ?? '',
        status: json['status'] ?? 'PAID',
        collectedBy: json['collectedBy'],
        paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
      );
}

class FeeOverview {
  final double monthlyFeeAmount;
  final bool currentMonthPaid;
  final DateTime? feePaidUntil;
  final String houseNumber;
  final String wardName;
  final String localBodyName;
  final List<FeePaymentItem> payments;

  const FeeOverview({
    required this.monthlyFeeAmount,
    required this.currentMonthPaid,
    this.feePaidUntil,
    required this.houseNumber,
    required this.wardName,
    required this.localBodyName,
    required this.payments,
  });

  factory FeeOverview.fromJson(Map<String, dynamic> json) => FeeOverview(
        monthlyFeeAmount: _toDouble(json['monthlyFeeAmount']),
        currentMonthPaid: json['currentMonthPaid'] == true,
        feePaidUntil: json['feePaidUntil'] != null ? DateTime.parse(json['feePaidUntil']) : null,
        houseNumber: json['houseNumber'] ?? '',
        wardName: json['wardName'] ?? '',
        localBodyName: json['localBodyName'] ?? '',
        payments: (json['payments'] as List? ?? []).map((e) => FeePaymentItem.fromJson(e)).toList(),
      );
}

double _toDouble(dynamic val) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0.0;
}
