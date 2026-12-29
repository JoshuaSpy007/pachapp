class WorkerDashboard {
  final int workerId;
  final String workerCode;
  final String fullName;
  final String? email;
  final String wardName;
  final String localBodyName;
  final String preferredLanguage;
  final String todayLocality;
  final int todayHousesCount;
  final String todayTimeSlot;
  final int todayAvailableCount;
  final int todayRescheduledCount;
  final int housesCompletedThisMonth;
  final int monthlyTargetHouses;
  final int bonusTokens;
  final double bonusInr;
  final int unreadMessagesCount;

  WorkerDashboard({
    required this.workerId,
    required this.workerCode,
    required this.fullName,
    this.email,
    required this.wardName,
    required this.localBodyName,
    required this.preferredLanguage,
    required this.todayLocality,
    required this.todayHousesCount,
    required this.todayTimeSlot,
    required this.todayAvailableCount,
    required this.todayRescheduledCount,
    required this.housesCompletedThisMonth,
    required this.monthlyTargetHouses,
    required this.bonusTokens,
    required this.bonusInr,
    required this.unreadMessagesCount,
  });

  factory WorkerDashboard.fromJson(Map<String, dynamic> j) => WorkerDashboard(
        workerId: (j['workerId'] ?? 0) as int,
        workerCode: (j['workerCode'] ?? '').toString(),
        fullName: (j['fullName'] ?? 'Worker').toString(),
        email: j['email']?.toString(),
        wardName: (j['wardName'] ?? '').toString(),
        localBodyName: (j['localBodyName'] ?? '').toString(),
        preferredLanguage: (j['preferredLanguage'] ?? 'en').toString(),
        todayLocality: (j['todayLocality'] ?? '').toString(),
        todayHousesCount: (j['todayHousesCount'] ?? 0) as int,
        todayTimeSlot: (j['todayTimeSlot'] ?? '9:00 AM - 1:00 PM').toString(),
        todayAvailableCount: (j['todayAvailableCount'] ?? 0) as int,
        todayRescheduledCount: (j['todayRescheduledCount'] ?? 0) as int,
        housesCompletedThisMonth: (j['housesCompletedThisMonth'] ?? 0) as int,
        monthlyTargetHouses: (j['monthlyTargetHouses'] ?? 250) as int,
        bonusTokens: (j['bonusTokens'] ?? 0) as int,
        bonusInr: (j['bonusInr'] is num) ? (j['bonusInr'] as num).toDouble() : 0.0,
        unreadMessagesCount: (j['unreadMessagesCount'] ?? 0) as int,
      );
}

class WorkerEarningItem {
  final int pickupId;
  final String houseLabel;
  final String pickupDate;
  final String status;
  final String verificationSource;
  final int bonusTokens;

  WorkerEarningItem({
    required this.pickupId,
    required this.houseLabel,
    required this.pickupDate,
    required this.status,
    required this.verificationSource,
    required this.bonusTokens,
  });

  factory WorkerEarningItem.fromJson(Map<String, dynamic> j) => WorkerEarningItem(
        pickupId: (j['pickupId'] ?? 0) as int,
        houseLabel: (j['houseLabel'] ?? '').toString(),
        pickupDate: (j['pickupDate'] ?? '').toString(),
        status: (j['status'] ?? 'PENDING_REVIEW').toString(),
        verificationSource: (j['verificationSource'] ?? 'AI_VISION').toString(),
        bonusTokens: (j['bonusTokens'] ?? 0) as int,
      );
}

class WorkerBonusSummary {
  final String periodLabel;
  final int totalTokens;
  final double totalInr;
  final int tokensPerRupee;
  final int verifiedTokens;
  final int pendingTokens;
  final String localBodyName;
  final List<WorkerEarningItem> recentEarnings;

  WorkerBonusSummary({
    required this.periodLabel,
    required this.totalTokens,
    required this.totalInr,
    required this.tokensPerRupee,
    required this.verifiedTokens,
    required this.pendingTokens,
    required this.localBodyName,
    required this.recentEarnings,
  });

  factory WorkerBonusSummary.fromJson(Map<String, dynamic> j) => WorkerBonusSummary(
        periodLabel: (j['periodLabel'] ?? 'Monthly Incentive').toString(),
        totalTokens: (j['totalTokens'] ?? 0) as int,
        totalInr: (j['totalInr'] is num) ? (j['totalInr'] as num).toDouble() : 0.0,
        tokensPerRupee: (j['tokensPerRupee'] ?? 10) as int,
        verifiedTokens: (j['verifiedTokens'] ?? 0) as int,
        pendingTokens: (j['pendingTokens'] ?? 0) as int,
        localBodyName: (j['localBodyName'] ?? '').toString(),
        recentEarnings: (j['recentEarnings'] as List? ?? [])
            .map((e) => WorkerEarningItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class WorkerHistoryItem {
  final int pickupId;
  final String houseLabel;
  final String pickupDate;
  final String summaryText;
  final double weightKg;
  final int bottleCount;
  final int coverCount;
  final String? sackType;
  final String status;
  final String verificationSource;
  final int bonusTokens;
  final int houseTokens;
  final bool hasScaleProof;

  WorkerHistoryItem({
    required this.pickupId,
    required this.houseLabel,
    required this.pickupDate,
    required this.summaryText,
    required this.weightKg,
    required this.bottleCount,
    required this.coverCount,
    this.sackType,
    required this.status,
    required this.verificationSource,
    required this.bonusTokens,
    required this.houseTokens,
    required this.hasScaleProof,
  });

  factory WorkerHistoryItem.fromJson(Map<String, dynamic> j) => WorkerHistoryItem(
        pickupId: (j['pickupId'] ?? 0) as int,
        houseLabel: (j['houseLabel'] ?? '').toString(),
        pickupDate: (j['pickupDate'] ?? '').toString(),
        summaryText: (j['summaryText'] ?? '').toString(),
        weightKg: (j['weightKg'] is num) ? (j['weightKg'] as num).toDouble() : 0.0,
        bottleCount: (j['bottleCount'] ?? 0) as int,
        coverCount: (j['coverCount'] ?? 0) as int,
        sackType: j['sackType']?.toString(),
        status: (j['status'] ?? 'PENDING_REVIEW').toString(),
        verificationSource: (j['verificationSource'] ?? 'AI_VISION').toString(),
        bonusTokens: (j['bonusTokens'] ?? 0) as int,
        houseTokens: (j['houseTokens'] ?? 0) as int,
        hasScaleProof: j['hasScaleProof'] == true,
      );
}

class WorkerCalendarTask {
  final int id;
  final String title;
  final String ward;
  final String scheduleLabel;
  final String targetText;
  final String status;

  WorkerCalendarTask({
    required this.id,
    required this.title,
    required this.ward,
    required this.scheduleLabel,
    required this.targetText,
    required this.status,
  });

  factory WorkerCalendarTask.fromJson(Map<String, dynamic> j) => WorkerCalendarTask(
        id: (j['id'] ?? 0) as int,
        title: (j['title'] ?? '').toString(),
        ward: (j['ward'] ?? '').toString(),
        scheduleLabel: (j['scheduleLabel'] ?? '').toString(),
        targetText: (j['targetText'] ?? '').toString(),
        status: (j['status'] ?? 'ASSIGNED').toString(),
      );
}

class WorkerCalendarData {
  final String wardName;
  final int wardHouseCount;
  final List<WorkerCalendarTask> tasks;

  WorkerCalendarData({
    required this.wardName,
    required this.wardHouseCount,
    required this.tasks,
  });

  factory WorkerCalendarData.fromJson(Map<String, dynamic> j) => WorkerCalendarData(
        wardName: (j['wardName'] ?? '').toString(),
        wardHouseCount: (j['wardHouseCount'] ?? 0) as int,
        tasks: (j['tasks'] as List? ?? [])
            .map((e) => WorkerCalendarTask.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class WorkerMessageItem {
  final int id;
  final String senderType;
  final String senderName;
  final String body;
  final String? bodyMl;
  final bool read;
  final String createdAt;

  WorkerMessageItem({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.body,
    this.bodyMl,
    required this.read,
    required this.createdAt,
  });

  factory WorkerMessageItem.fromJson(Map<String, dynamic> j) => WorkerMessageItem(
        id: (j['id'] ?? 0) as int,
        senderType: (j['senderType'] ?? 'ADMIN').toString(),
        senderName: (j['senderName'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        bodyMl: j['bodyMl']?.toString(),
        read: j['read'] == true,
        createdAt: (j['createdAt'] ?? '').toString(),
      );
}

class WorkerHouseholdScan {
  final int householdId;
  final String houseQrCode;
  final String houseNumber;
  final String ownerName;
  final String locality;
  final String wardName;
  final bool verified;

  WorkerHouseholdScan({
    required this.householdId,
    required this.houseQrCode,
    required this.houseNumber,
    required this.ownerName,
    required this.locality,
    required this.wardName,
    required this.verified,
  });

  factory WorkerHouseholdScan.fromJson(Map<String, dynamic> j) => WorkerHouseholdScan(
        householdId: (j['householdId'] ?? 0) as int,
        houseQrCode: (j['houseQrCode'] ?? '').toString(),
        houseNumber: (j['houseNumber'] ?? '').toString(),
        ownerName: (j['ownerName'] ?? '').toString(),
        locality: (j['locality'] ?? '').toString(),
        wardName: (j['wardName'] ?? '').toString(),
        verified: j['verified'] == true,
      );
}

class CollectWasteResult {
  final int pickupId;
  final String houseLabel;
  final String ownerName;
  final String pickupDate;
  final int houseTokens;
  final double houseInr;
  final int workerBonusTokens;
  final double workerBonusInr;
  final double weightKg;
  final bool hasScaleProof;
  final String status;

  CollectWasteResult({
    required this.pickupId,
    required this.houseLabel,
    required this.ownerName,
    required this.pickupDate,
    required this.houseTokens,
    required this.houseInr,
    required this.workerBonusTokens,
    required this.workerBonusInr,
    required this.weightKg,
    required this.hasScaleProof,
    required this.status,
  });

  factory CollectWasteResult.fromJson(Map<String, dynamic> j) => CollectWasteResult(
        pickupId: (j['pickupId'] ?? 0) as int,
        houseLabel: (j['houseLabel'] ?? '').toString(),
        ownerName: (j['ownerName'] ?? '').toString(),
        pickupDate: (j['pickupDate'] ?? '').toString(),
        houseTokens: (j['houseTokens'] ?? 0) as int,
        houseInr: (j['houseInr'] is num) ? (j['houseInr'] as num).toDouble() : 0.0,
        workerBonusTokens: (j['workerBonusTokens'] ?? 0) as int,
        workerBonusInr: (j['workerBonusInr'] is num) ? (j['workerBonusInr'] as num).toDouble() : 0.0,
        weightKg: (j['weightKg'] is num) ? (j['weightKg'] as num).toDouble() : 0.0,
        hasScaleProof: j['hasScaleProof'] == true,
        status: (j['status'] ?? 'PENDING_REVIEW').toString(),
      );
}

class WorkerProfile {
  final int workerId;
  final String workerCode;
  final String fullName;
  final String? email;
  final String? phone;
  final String wardName;
  final String localBodyName;
  final String? vehicleId;
  final String? supportPhone;
  final String? supportEmail;
  final int bonusTokens;
  final double bonusInr;
  final int housesThisMonth;
  final String preferredLanguage;

  WorkerProfile({
    required this.workerId,
    required this.workerCode,
    required this.fullName,
    this.email,
    this.phone,
    required this.wardName,
    required this.localBodyName,
    this.vehicleId,
    this.supportPhone,
    this.supportEmail,
    required this.bonusTokens,
    required this.bonusInr,
    required this.housesThisMonth,
    required this.preferredLanguage,
  });

  factory WorkerProfile.fromJson(Map<String, dynamic> j) => WorkerProfile(
        workerId: (j['workerId'] ?? 0) as int,
        workerCode: (j['workerCode'] ?? '').toString(),
        fullName: (j['fullName'] ?? '').toString(),
        email: j['email']?.toString(),
        phone: j['phone']?.toString(),
        wardName: (j['wardName'] ?? '').toString(),
        localBodyName: (j['localBodyName'] ?? '').toString(),
        vehicleId: j['vehicleId']?.toString(),
        supportPhone: j['supportPhone']?.toString(),
        supportEmail: j['supportEmail']?.toString(),
        bonusTokens: (j['bonusTokens'] ?? 0) as int,
        bonusInr: (j['bonusInr'] is num) ? (j['bonusInr'] as num).toDouble() : 0.0,
        housesThisMonth: (j['housesThisMonth'] ?? 0) as int,
        preferredLanguage: (j['preferredLanguage'] ?? 'en').toString(),
      );
}
