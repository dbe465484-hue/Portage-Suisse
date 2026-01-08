import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/shared_document_service.dart';
import '../../utils/firebase_error_translator.dart';
import '../../widgets/notification_icon_widget.dart';
import '../../widgets/contact_icon_widget.dart';
import '../../utils/file_picker_helper.dart';

class ConsultantReceivedDocumentsScreen extends StatefulWidget {
const ConsultantReceivedDocumentsScreen({super.key});

  @override
  State<ConsultantReceivedDocumentsScreen> createState() => _ConsultantReceivedDocumentsScreenState();
}

class _ConsultantReceivedDocumentsScreenState extends State<ConsultantReceivedDocumentsScreen> {
final SharedDocumentService _sharedDocumentService = SharedDocumentService();
  
List<SharedDocumentModel> _receivedDocuments = [];
Map<String, int> _stats = {};
bool _isLoading = true;
String _searchQuery = '';

@override
void initState() {
super.initState();
_loadReceivedDocuments();
  }

  Future<void> _loadReceivedDocuments() async {
    try {
      setState(() => _isLoading = true);
      
      final documents = await _sharedDocumentService.getReceivedByConsultant();
      
      setState(() {
        _receivedDocuments = documents;
        _stats = {
          'total': _receivedDocuments.length,
          'downloaded': _receivedDocuments.where((doc) => doc.isDownloaded).length,
          'new': _receivedDocuments.where((doc) => !doc.isDownloaded).length,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  Widget _buildStatsCards() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Total reçus', _stats['total']?.toString() ?? '0', Icons.inbox, const Color.fromARGB(255, 5, 126, 67))),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('Nouveaux', _stats['new']?.toString() ?? '0', Icons.fiber_new, Colors.orange.shade600)),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('Téléchargés', _stats['downloaded']?.toString() ?? '0', Icons.download_done, Colors.green.shade600)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildReceivedDocumentsList() {
    final filteredDocs = _receivedDocuments.where((doc) {
      if (_searchQuery.isEmpty) return true;
      return doc.originalName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             doc.type.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredDocs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'Aucun document reçu' : 'Aucun résultat pour "$_searchQuery"',
              style: GoogleFonts.poppins(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'Les documents que les administrateurs partagent avec vous apparaîtront ici',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredDocs.length,
      itemBuilder: (context, index) {
        return _buildReceivedDocumentCard(filteredDocs[index]);
      },
    );
  }

  Widget _buildReceivedDocumentCard(SharedDocumentModel document) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getFileIcon(document.fileType),
                  size: 24,
                  color: const Color.fromARGB(255, 5, 126, 67),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.originalName,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(_getCategoryIcon(document.type), size: 12, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            document.type,
                            style: GoogleFonts.poppins(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!document.isDownloaded)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade500,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'NOUVEAU',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _downloadReceivedDocument(document),
                  icon: Icon(
                    document.isDownloaded ? Icons.download_done : Icons.download,
                    size: 14,
                  ),
                  label: Text(
                    document.isDownloaded ? 'Télécharger à nouveau' : 'Télécharger',
                    style: GoogleFonts.poppins(fontSize: 10),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 5, 126, 67),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String type) {
    switch (type.toLowerCase()) {
      case 'contrat':
        return Icons.description;
      case 'fiche de paie':
        return Icons.receipt_long;
      case 'note de frais':
        return Icons.receipt;
      case 'facture':
        return Icons.request_quote;
      case 'justificatif':
        return Icons.verified;
      case 'attestation':
        return Icons.workspace_premium;
      default:
        return Icons.insert_drive_file;
    }
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'doc':
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _downloadReceivedDocument(SharedDocumentModel document) async {
    try {
      FilePickerHelper.downloadFile(document.originalName, document.downloadUrl);
      if (!document.isDownloaded) {
        await _sharedDocumentService.markAsDownloaded(document.id);
        _loadReceivedDocuments();
        _showSuccessDialog('Document téléchargé', 'Le document a été téléchargé avec succès.');
      }
    } catch (e) {
      _showErrorDialog('Erreur', 'Impossible de télécharger le document : ${e.toString()}');
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
            ),
            child: Text('OK', style: GoogleFonts.poppins(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: Text('OK', style: GoogleFonts.poppins(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 126, 67),
        elevation: 0,
        toolbarHeight: 60,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color.fromARGB(255, 5, 126, 67),
                const Color.fromARGB(255, 5, 126, 67).withOpacity(0.8),
              ],
            ),
          ),
        ),
        title: Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.inbox_outlined, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Documents Reçus',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 18,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        actions: [
          const ContactIconWidget(),
          const NotificationIconWidget(),
          IconButton(
            onPressed: _loadReceivedDocuments,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Actualiser',
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color.fromARGB(255, 5, 126, 67).withOpacity(0.05),
              const Color(0xFFF8FAFB),
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: const Color.fromARGB(255, 5, 126, 67)),
                    const SizedBox(height: 16),
                    Text(
                      'Chargement des documents...',
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  // Header Section compact avec animation
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                          Colors.white,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [const Color.fromARGB(255, 5, 126, 67), const Color.fromARGB(255, 5, 126, 67).withOpacity(0.8)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.inbox,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Documents Reçus',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 5, 126, 67),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Consultez et téléchargez vos documents partagés',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  _buildStatsCards(),
                  
                  // Barre de recherche compacte
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Rechercher un document...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: const Color.fromARGB(255, 5, 126, 67), size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                      style: GoogleFonts.poppins(fontSize: 14),
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                  ),
                  
                  Expanded(child: _buildReceivedDocumentsList()),
                ],
              ),
      ),
    );
  }
}
