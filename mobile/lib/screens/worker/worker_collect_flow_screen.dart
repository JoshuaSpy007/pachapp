import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/worker_models.dart';
import '../../providers/app_provider.dart';

class WorkerCollectFlowScreen extends StatefulWidget {
  const WorkerCollectFlowScreen({super.key});

  @override
  State<WorkerCollectFlowScreen> createState() =>
      _WorkerCollectFlowScreenState();
}

class _WorkerCollectFlowScreenState extends State<WorkerCollectFlowScreen> {
  // 0: Scan QR, 1: Capture Photo, 2: AI Verification, 3: Scale Proof, 4: Submitted
  int _step = 0;
  final _qrCtrl = TextEditingController();
  final MobileScannerController _scannerCtrl = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _scannerActive = true;
  bool _busy = false;
  String? _error;

  WorkerHouseholdScan? _scannedHouse;
  int _bottles = 14;
  int _covers = 6;
  String? _sackType;
  final double _aiEstimatedKg = 4.0;
  double _actualWeightKg = 4.0;
  bool _hasScaleProof = false;
  CollectWasteResult? _result;

  @override
  void dispose() {
    _scannerCtrl.dispose();
    _qrCtrl.dispose();
    super.dispose();
  }

  int get _estimatedHouseTokens {
    int total = (_bottles * 50) + (_covers * 2);
    if (_sackType != null) {
      total += (_actualWeightKg * 10).round();
    }
    return total;
  }

  Future<void> _verifyQr([String? scannedCode]) async {
    final code = (scannedCode ?? _qrCtrl.text).trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter or scan a House QR code.');
      return;
    }
    if (scannedCode != null) {
      _qrCtrl.text = code;
    }
    setState(() {
      _busy = true;
      _error = null;
      _scannerActive = false;
    });
    try {
      final hh = await context.read<AppProvider>().scanHouseQr(code);
      await _scannerCtrl.stop();
      setState(() => _scannedHouse = hh);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _scannerActive = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetScanner() async {
    setState(() {
      _scannedHouse = null;
      _qrCtrl.clear();
      _error = null;
      _scannerActive = true;
    });
    await _scannerCtrl.start();
  }

  Future<void> _submitCollection() async {
    if (_scannedHouse == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await context.read<AppProvider>().submitWorkerCollection(
            houseQrCode: _scannedHouse!.houseQrCode,
            bottleCount: _bottles,
            coverCount: _covers,
            sackType: _sackType,
            aiEstimatedKg: _sackType != null ? _aiEstimatedKg : null,
            actualWeightKg: _sackType != null ? _actualWeightKg : null,
            hasScaleProof: _hasScaleProof,
          );
      setState(() {
        _result = res;
        _step = 4;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openSackSheet() {
    String selectedType = _sackType ?? 'Plastic Bottles';
    final weightCtrl = TextEditingController(text: _actualWeightKg.toStringAsFixed(1));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final parsed = double.tryParse(weightCtrl.text.trim()) ?? _aiEstimatedKg;
          final mismatch = parsed > _aiEstimatedKg + 0.5;
          const types = ['Plastic Bottles', 'Paper', 'Glass Bottles', 'Metal'];

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: PachColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: PachColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Black Sack (1101)',
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: PachColors.primaryDark),
                      ),
                      IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  const Text(
                    'What is inside this sack?',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: types.map((t) {
                      final active = selectedType == t;
                      return ChoiceChip(
                        label: Text(t),
                        selected: active,
                        selectedColor: PachColors.primary,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : PachColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setSheetState(() => selectedType = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: PachColors.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('AI Estimated Weight:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('${_aiEstimatedKg.toStringAsFixed(1)} kg',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PachColors.primaryDark)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: weightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setSheetState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Actual Weight (kg)',
                      suffixIcon: Icon(Icons.scale_outlined),
                    ),
                  ),
                  if (mismatch) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PachColors.alertBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: PachColors.alertBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  color: PachColors.alertText, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'Weight Mismatch Detected',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: PachColors.alertText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Entered weight exceeds AI estimate (${_aiEstimatedKg.toStringAsFixed(1)} kg).',
                            style: const TextStyle(
                                fontSize: 12, color: PachColors.alertText),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _sackType = selectedType;
                                _actualWeightKg = parsed;
                                _step = 3;
                              });
                              Navigator.pop(ctx);
                            },
                            icon: const Icon(Icons.camera_alt_outlined,
                                size: 17, color: PachColors.alertText),
                            label: const Text(
                              'Capture Weighing Scale Photo',
                              style: TextStyle(
                                  color: PachColors.alertText,
                                  fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: PachColors.alertBorder),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _sackType = selectedType;
                          _actualWeightKg = parsed;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save Sack Details'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Verify House Visit',
      'Capture Waste Photo',
      'AI Verification',
      'Weighing Scale Proof',
      'Collection Submitted',
    ];

    return Scaffold(
      appBar: _step == 4
          ? null
          : AppBar(
              title: Text(
                titles[_step],
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
              ),
            ),
      body: SafeArea(
        child: switch (_step) {
          0 => _buildStepScanQr(),
          1 => _buildStepCamera(),
          2 => _buildStepAiVerify(),
          3 => _buildStepScaleProof(),
          _ => _buildStepSubmitted(),
        },
      ),
    );
  }

  Widget _buildStepScanQr() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: PachColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Step 1 of 2 • Scan House QR & GPS',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: PachColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          height: 260,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFF141C16),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _scannedHouse != null
                  ? PachColors.primary
                  : const Color(0xFF2D4735),
              width: 2,
            ),
          ),
          child: _scannedHouse != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: PachColors.primaryDark.withValues(alpha: 0.9),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 64, color: Color(0xFF4ADE80)),
                          SizedBox(height: 10),
                          Text(
                            'House QR Scanned!',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: TextButton.icon(
                        onPressed: _resetScanner,
                        icon: const Icon(Icons.refresh_rounded,
                            color: Colors.white, size: 18),
                        label: const Text('Rescan',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _scannerCtrl,
                      onDetect: (capture) {
                        if (!_scannerActive || _busy) return;
                        for (final barcode in capture.barcodes) {
                          final val = barcode.rawValue;
                          if (val != null && val.trim().isNotEmpty) {
                            _verifyQr(val.trim());
                            break;
                          }
                        }
                      },
                      errorBuilder: (context, error, child) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.videocam_off_rounded,
                                  color: Colors.white60, size: 42),
                              const SizedBox(height: 10),
                              Text(
                                'Camera unavailable (${error.errorCode.name}).\nAllow camera permission or enter QR below.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Subtle scan frame guide
                    Center(
                      child: Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF4ADE80),
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                    // Top controls: Torch & Switch Camera
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => _scannerCtrl.toggleTorch(),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black45,
                            ),
                            icon: const Icon(Icons.flash_on_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () => _scannerCtrl.switchCamera(),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black45,
                            ),
                            icon: const Icon(Icons.cameraswitch_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Point camera at the House QR code',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _qrCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., PACH-HH-XXXX',
                  prefixIcon: Icon(Icons.qr_code_scanner_rounded),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _busy ? null : _verifyQr,
                child: Text(_busy ? '...' : 'Verify'),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!,
              style: const TextStyle(color: PachColors.alertText, fontSize: 13)),
        ],
        if (_scannedHouse != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PachColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PachColors.primary),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: PachColors.primarySoft,
                  child: Icon(Icons.check_rounded, color: PachColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QR Verified • House ${_scannedHouse!.houseNumber}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PachColors.primaryDark),
                      ),
                      Text(
                        '${_scannedHouse!.ownerName} • ${_scannedHouse!.locality}, ${_scannedHouse!.wardName}',
                        style: const TextStyle(
                            fontSize: 12.5, color: PachColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _step = 1),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Open Camera & Capture  →'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Live camera only • Gallery upload disabled',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: PachColors.textMuted),
          ),
        ],
      ],
    );
  }

  Widget _buildStepCamera() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: PachColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '●  House ${_scannedHouse?.houseNumber ?? ''} • GPS Verified',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: PachColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2922),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera_outlined,
                      size: 72, color: Colors.white54),
                  SizedBox(height: 12),
                  Text(
                    'Keep all waste & sack inside the frame',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Gallery Off • Live Capture Mode',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _step = 2),
              icon: const Icon(Icons.camera_rounded),
              label: const Text('Capture & Run AI Verification'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepAiVerify() {
    final inr = (_estimatedHouseTokens / 10).toStringAsFixed(2);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: PachColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Step 2 of 2 • House ${_scannedHouse?.houseNumber ?? ''} • GPS Verified',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: PachColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [Color(0xFF234E2E), Color(0xFF16351F)],
            ),
          ),
          child: const Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _TagPill('101 Bottle 94%'),
                _TagPill('103 Milk Cover 91%'),
                _TagPill('1101 Sack 96%'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Detected Items (Edit if needed)',
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: PachColors.primaryDark),
        ),
        const SizedBox(height: 10),
        _CounterRow(
          title: '101 • Plastic Bottles',
          subtitle: '50 pts/item',
          value: _bottles,
          onChanged: (v) => setState(() => _bottles = v),
        ),
        const SizedBox(height: 10),
        _CounterRow(
          title: '103 • Milk Covers',
          subtitle: '2 pts/item',
          value: _covers,
          onChanged: (v) => setState(() => _covers = v),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _sackType != null
                ? PachColors.primarySoft
                : PachColors.accentGoldBg.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _sackType != null
                  ? PachColors.primary
                  : PachColors.accentGold.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1101 • Black Sack',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _sackType != null
                          ? '$_sackType • ${_actualWeightKg.toStringAsFixed(1)} kg${_hasScaleProof ? " (Scale OCR)" : ""}'
                          : 'Tap to select content & weight',
                      style: const TextStyle(
                          fontSize: 12, color: PachColors.textSecondary),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: _openSackSheet,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: Text(_sackType != null ? 'Edit' : 'Select →'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: PachColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('House Reward:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Text(
                '$_estimatedHouseTokens Tokens (₹$inr)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: PachColors.primaryDark,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!,
              style: const TextStyle(color: PachColors.alertText, fontSize: 13)),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _busy ? null : _submitCollection,
            child: Text(
              _busy ? 'Submitting...' : 'Confirm & Submit Collection',
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Original photo & edits saved for IT Officer audit.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: PachColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildStepScaleProof() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: PachColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'House ${_scannedHouse?.houseNumber ?? ''} • Black Sack (1101)',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: PachColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFF1F2B23),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.scale_rounded, size: 68, color: Colors.white70),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: PachColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Read: ${_actualWeightKg.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PachColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PachColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: PachColors.primary),
                  SizedBox(width: 8),
                  Text('Scale Reading Matched',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15.5)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Entered: ${_actualWeightKg.toStringAsFixed(1)} kg  •  AI Est: ${_aiEstimatedKg.toStringAsFixed(1)} kg',
                style: const TextStyle(
                    fontSize: 13, color: PachColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PachColors.accentGoldBg.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Sent for quick IT Professional verification.',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: PachColors.accentGold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step = 2),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 50)),
                child: const Text('Retake Photo'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasScaleProof = true;
                    _step = 2;
                  });
                },
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 50)),
                child: const Text('Attach Proof & Continue →'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepSubmitted() {
    final r = _result;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: PachColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: PachColors.primary.withValues(alpha: 0.25),
                  blurRadius: 24,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 24),
          const Text(
            'Collection Submitted!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: PachColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${r?.houseLabel ?? ''} • ${r?.ownerName ?? ''} • ${r?.pickupDate ?? ''}',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: PachColors.textSecondary, fontSize: 13.5),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PachColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PachColors.border),
              boxShadow: PachColors.cardShadow,
            ),
            child: Column(
              children: [
                _SummaryRow('Householder Reward',
                    '${r?.houseTokens ?? 0} Tokens (₹${(r?.houseInr ?? 0).toStringAsFixed(2)})'),
                const SizedBox(height: 10),
                _SummaryRow('Your Worker Bonus',
                    '+${r?.workerBonusTokens ?? 0} Tokens (₹${(r?.workerBonusInr ?? 0).toStringAsFixed(2)})'),
                if (r?.hasScaleProof == true) ...[
                  const SizedBox(height: 10),
                  _SummaryRow('Sack Proof Attached',
                      '${r?.weightKg.toStringAsFixed(1)} kg (Scale OCR)'),
                ],
                const Divider(height: 22, color: PachColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Status',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: PachColors.accentGoldBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Pending Review',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PachColors.accentGold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Points unlock after IT Professional approval.',
                  style: TextStyle(fontSize: 12, color: PachColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _step = 0;
                  _sackType = null;
                  _hasScaleProof = false;
                  _result = null;
                });
                _resetScanner();
              },
              child: const Text('Scan Next House QR  →'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: PachColors.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                    color: PachColors.primaryDark, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String text;
  const _TagPill(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: PachColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final int value;
  final ValueChanged<int> onChanged;

  const _CounterRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: PachColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PachColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14.5)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: PachColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => onChanged(value > 0 ? value - 1 : 0),
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Text('$value',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          IconButton(
            onPressed: () => onChanged(value + 1),
            icon: const Icon(Icons.add_circle_outline_rounded,
                color: PachColors.primary),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13.5, color: PachColors.textSecondary)),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: PachColors.primaryDark)),
      ],
    );
  }
}
