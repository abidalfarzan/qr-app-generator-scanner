import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:generascanify/model/tickets.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/rendering.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:flutter/services.dart';

class DetailPage extends StatefulWidget {
  final Ticket ticket;

  const DetailPage({super.key, required this.ticket});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final GlobalKey<State<QrImageView>> qrKey = GlobalKey();
  bool _isDownloading = false;

  Future<void> _downloadQRCode() async {
    try {
      setState(() => _isDownloading = true);

      RenderRepaintBoundary? boundary =
          qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary != null) {
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        Uint8List pngBytes = byteData!.buffer.asUint8List();

        // 1. Dapatkan direktori sementara
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/qr_${widget.ticket.id}.png';
        final file = File(path);

        // 2. Tulis byte ke file sementara
        await file.writeAsBytes(pngBytes);

        // 3. Simpan ke Galeri menggunakan 'gal'
        // Cek izin (optional tapi disarankan)
        bool hasAccess = await Gal.hasAccess();
        if (!hasAccess) {
          await Gal.requestAccess();
        }

        await Gal.putImage(path); // Ini inti perintah simpan galerinya

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ QR Code berhasil disimpan ke Galeri!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Gagal menyimpan: $e')));
      debugPrint("Error Gal: $e");
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    if (widget.ticket.status.toLowerCase() == 'redeemed') {
      statusColor = Colors.green;
      statusText = 'Redeemed';
    } else if (widget.ticket.status.toLowerCase() == 'vip') {
      statusColor = Colors.green;
      statusText = 'VIP';
    } else {
      statusColor = Colors.grey;
      statusText = 'Unredeemed';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF78A9E6),
        elevation: 0,
        title: const Text('Ticket Detail'),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ticket Info Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ticket Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow('Name', widget.ticket.name),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Status',
                        statusText,
                        valueColor: statusColor,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Created',
                        _formatDate(widget.ticket.createdAt),
                      ),
                      if (widget.ticket.redeemedAt != null)
                        Column(
                          children: [
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Redeemed',
                              _formatDate(widget.ticket.redeemedAt!),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      _buildInfoRow('ID', widget.ticket.id, isCode: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // QR Code Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'QR Code',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      RepaintBoundary(
                        key: qrKey,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: QrImageView(
                            data: widget.ticket.id,
                            version: QrVersions.auto,
                            size: 280,
                            gapless: false,
                            errorStateBuilder: (cntx, err) {
                              return Center(child: Text('Error: $err'));
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isDownloading ? null : _downloadQRCode,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.download),
                          label: Text(
                            _isDownloading
                                ? 'Downloading...'
                                : 'Download QR Code',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF78A9E6),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color? valueColor,
    bool isCode = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        if (isCode)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                color: Colors.black87,
              ),
            ),
          )
        else
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: valueColor ?? Colors.black87,
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
