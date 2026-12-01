import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/consultation/consultation_models.dart';

class ConsultationDocumentsWidget extends StatelessWidget {
  final List<ConsultationDocument> documents;
  final String consultantType;

  const ConsultationDocumentsWidget({
    super.key,
    required this.documents,
    required this.consultantType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DOCUMENTS & REPORTS', style: AppTheme.goldLabelStyle),
          const SizedBox(height: 12),
          if (documents.isEmpty)
            _buildEmptyState()
          else
            Column(
              children:
                  documents.map((doc) => _buildDocumentItem(doc)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    String text = 'No documents shared yet.';
    if (consultantType.toLowerCase().contains('astrologer')) {
      text = 'Birth charts, divisional charts, and reports will appear here.';
    } else if (consultantType.toLowerCase().contains('pandit')) {
      text =
          'Sankalpa details, preferred dates, and required materials will appear here.';
    } else if (consultantType.toLowerCase().contains('ayurveda')) {
      text = 'Health notes, lifestyle notes, and reports will appear here.';
    } else if (consultantType.toLowerCase().contains('yoga')) {
      text = 'Goals, practice notes, and routines will appear here.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmWhite.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_open, color: AppColors.templeGold),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: AppTheme.labelStyle
                      .copyWith(fontStyle: FontStyle.italic))),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(ConsultationDocument doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.warmWhite),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Row(
        children: [
          const Icon(Icons.description, color: AppColors.governmentBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.fileName,
                    style: AppTheme.bodyStyle
                        .copyWith(fontWeight: FontWeight.bold)),
                Text(doc.documentType,
                    style: AppTheme.labelStyle.copyWith(fontSize: 10)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.heritageBrown),
            onPressed: () {},
          )
        ],
      ),
    );
  }
}
