import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/demo_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  const PaymentConfirmationScreen({super.key});

  @override
  State<PaymentConfirmationScreen> createState() => _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  String? _receiptPath;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    setState(() {
      _isUploading = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _receiptPath = result.files.single.path;
          _isUploading = false;
        });
      } else {
        setState(() {
          _isUploading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при выборе файла: $e')),
        );
      }
    }
  }

  void _submitReceipt() {
    if (_receiptPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пожалуйста, загрузите чек')),
      );
      return;
    }

    final demoService = DemoService.instance;
    demoService.confirmPayment(_receiptPath);
    
    Navigator.of(context).popUntil((route) => route.isFirst);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Чек загружен. Ожидайте подтверждения организатора.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Подтверждение оплаты',
          style: AppTextStyles.title,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundGray,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Загрузите чек об оплате',
                    style: AppTextStyles.headline,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Прикрепите скриншот или PDF файл чека об оплате. Это поможет нам подтвердить вашу заявку.',
                    style: AppTextStyles.bodyLight,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryGreen.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Важно!',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Сделайте скриншот или прикрепите чек об оплате. Это поможет нам помочь вам в случае проблем с оплатой.',
                    style: AppTextStyles.bodyLight,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _receiptPath != null
                      ? AppColors.primaryGreen.withOpacity(0.1)
                      : AppColors.backgroundGray,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _receiptPath != null
                        ? AppColors.primaryGreen
                        : AppColors.textLight.withOpacity(0.3),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _receiptPath != null ? Icons.check_circle : Icons.upload_file,
                      size: 48,
                      color: _receiptPath != null
                          ? AppColors.primaryGreen
                          : AppColors.textLight,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _receiptPath != null
                          ? 'Чек загружен'
                          : 'Нажмите для загрузки',
                      style: AppTextStyles.body,
                    ),
                    if (_receiptPath != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _receiptPath!.split('/').last,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.orange.withOpacity(0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: AppColors.orange,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Подтверждение заявки может занять до одного рабочего дня.',
                      style: AppTextStyles.bodyLight,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitReceipt,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primaryGreen,
                  disabledBackgroundColor: AppColors.textLight,
                ),
                child: _isUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Отправить',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
