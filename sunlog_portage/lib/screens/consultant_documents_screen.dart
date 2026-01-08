import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/document_service.dart';
import '../services/doc_type_service.dart';
import '../utils/firebase_error_translator.dart';
import '../widgets/notification_icon_widget.dart';
import '../widgets/contact_icon_widget.dart';
import '../utils/file_picker_helper.dart';
import '../utils/constants.dart';
import '../services/log_service.dart';
import 'consultant/consultant_profile_screen.dart';

class ConsultantDocumentsScreen extends StatefulWidget {
const ConsultantDocumentsScreen({super.key});

  @override
  State<ConsultantDocumentsScreen> createState() => _ConsultantDocumentsScreenState();
}

class _ConsultantDocumentsScreenState extends State<ConsultantDocumentsScreen> {
  final DocumentService _documentService = DocumentService();
  List<DocumentModel> _documents = [];
  bool _isLoading = true;
  int _currentIndex = 1; // 1 pour Documents


  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red.shade600),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message, style: GoogleFonts.poppins()),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: Text('OK', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade600),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message, style: GoogleFonts.poppins()),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
              ),
              child: Text('OK', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _downloadDocument(DocumentModel document) {
    LogService.addLog(action: 'Téléchargement du document "${document.originalName}" (${document.type})');
    
    FilePickerHelper.downloadFile(document.originalName, document.downloadUrl);
  }

  Future<void> _deleteDocument(String documentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirmer la suppression',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Êtes-vous sûr de vouloir supprimer ce document ?',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Annuler', style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: Text('Supprimer', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await _documentService.deleteDocument(documentId);
        await LogService.addLog(action: 'Suppression du document "$documentId"');
        _showSuccessDialog('Succès', 'Document supprimé avec succès !');
        _loadDocuments();
      } catch (e) {
        _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
      }
    }
  }

  void _selectAndUploadFile(String type) async {
    Navigator.of(context).pop(); // Fermer la dialog de sélection

    final result = await FilePickerHelper.pickFile(
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'docx', 'doc'],
    );
    
    if (result != null) {
      _uploadDocument(result.bytes, result.name, type);
    }
  }

  Future<void> _uploadDocument(Uint8List fileBytes, String fileName, String type) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Téléversement en cours...',
                style: GoogleFonts.poppins(),
              ),
            ],
          ),
        );
      },
    );

    try {
      await _documentService.uploadDocument(
        fileBytes: fileBytes,
        fileName: fileName,
        type: type, // Pass the selected type string
      );
     
      await LogService.addLog(action: 'Ajout du document"$fileName" ($type)');

      Navigator.of(context).pop();
      _showSuccessDialog('Succès', 'Document téléversé avec succès !');
      _loadDocuments();
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    try {
      setState(() => _isLoading = true);
      final documents = await _documentService.getUserDocuments();
      setState(() {
        _documents = documents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  void _showUploadDialog() {
    String? selectedType;
    late Stream<List<String>> typesStream;
    typesStream = DocTypeService.getTypesStream();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return StreamBuilder<List<String>>(
              stream: typesStream,
              builder: (context, snapshot) {
                final types = snapshot.data ?? [];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (types.isNotEmpty && selectedType == null) {
                  selectedType = types.first;
                }
                return AlertDialog(
                  title: Text(
                    'Téléverser un document',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Type de document :',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: types.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setDialogState(() {
                            selectedType = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade50,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 48,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Cliquez pour sélectionner un fichier',
                              style: GoogleFonts.poppins(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Formats: PDF, JPG, PNG, DOCX (max 10MB)',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Annuler', style: GoogleFonts.poppins()),
                    ),
                    ElevatedButton(
                      onPressed: selectedType == null
                          ? null
                          : () => _selectAndUploadFile(selectedType!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 5, 126, 67),
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Sélectionner fichier', style: GoogleFonts.poppins()),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }


  Widget _buildDocumentCard(DocumentModel document) {
    Color statusColor;
    IconData statusIcon;

    switch (document.status) {
      case DocumentStatus.pending:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case DocumentStatus.approved:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case DocumentStatus.rejected:
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      case DocumentStatus.needsRevision:
        statusColor = Colors.purple;
        statusIcon = Icons.edit;
        break;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getFileIcon(document.fileType),
                  size: 32,
                  color: const Color.fromARGB(255, 5, 126, 67),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.originalName,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        document.type,
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        statusIcon,
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          document.status.displayName,
                          style: GoogleFonts.poppins(
                            color: statusColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Téléversé le ${_formatDate(document.uploadDate)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(document.fileSize / 1024 / 1024).toStringAsFixed(1)} MB',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            if (document.statusComment != null && document.statusComment!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: document.status == DocumentStatus.rejected 
                    ? Colors.red.shade50
                    : document.status == DocumentStatus.needsRevision
                      ? Colors.orange.shade50
                      : const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: document.status == DocumentStatus.rejected 
                      ? Colors.red.shade300
                      : document.status == DocumentStatus.needsRevision
                        ? Colors.orange.shade300
                        : const Color.fromARGB(255, 5, 126, 67).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          document.status == DocumentStatus.rejected 
                            ? Icons.error_outline
                            : document.status == DocumentStatus.needsRevision
                              ? Icons.edit
                              : Icons.comment,
                          size: 16,
                          color: document.status == DocumentStatus.rejected 
                            ? Colors.red.shade600
                            : document.status == DocumentStatus.needsRevision
                              ? Colors.orange.shade600
                              : const Color.fromARGB(255, 5, 126, 67),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          document.status == DocumentStatus.rejected 
                            ? 'Raison du refus :'
                            : document.status == DocumentStatus.needsRevision
                              ? 'Modifications demandées :'
                              : 'Commentaire de l\'administrateur :',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: document.status == DocumentStatus.rejected 
                              ? Colors.red.shade700
                              : document.status == DocumentStatus.needsRevision
                                ? Colors.orange.shade700
                                : const Color.fromARGB(255, 5, 126, 67),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      document.statusComment!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: document.status == DocumentStatus.rejected 
                          ? Colors.red.shade600
                          : document.status == DocumentStatus.needsRevision
                            ? Colors.orange.shade600
                            : const Color.fromARGB(255, 5, 126, 67).withOpacity(0.8),
                        height: 1.3,
                      ),
                    ),
                    if (document.status == DocumentStatus.rejected) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, size: 14, color: Colors.red.shade700),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Vous pouvez téléverser un nouveau document corrigé en tenant compte de ces remarques.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.red.shade700,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            // Actions
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _downloadDocument(document),
                  icon: const Icon(Icons.download, size: 16),
                  label: Text('Télécharger', style: GoogleFonts.poppins(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 5, 126, 67),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: const Size(0, 32),
                  ),
                ),
                if (document.status == DocumentStatus.rejected)
                  ElevatedButton.icon(
                    onPressed: _showUploadDialog,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text('Remplacer', style: GoogleFonts.poppins(fontSize: 11)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                if (document.status == DocumentStatus.pending)
                  TextButton.icon(
                    onPressed: () => _deleteDocument(document.id),
                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                    label: Text(
                      'Supprimer',
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.red),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                if (document.status == DocumentStatus.rejected)
                  TextButton.icon(
                    onPressed: () => _deleteDocument(document.id),
                    icon: const Icon(Icons.delete_forever, size: 16, color: Colors.red),
                    label: Text(
                      'Supprimer',
                      style: GoogleFonts.poppins(fontSize: 11, color: Colors.red),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mes Documents',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 5, 126, 67),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          const ContactIconWidget(),
          const NotificationIconWidget(),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color.fromARGB(255, 5, 126, 67),
              const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Column(
                children: [
                  // Statistiques
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Total',
                            _documents.length.toString(),
                            Icons.folder,
                            const Color.fromARGB(255, 5, 126, 67),
                          ),
                        ),
                        Expanded(
                          child: _buildStatCard(
                            'Attente',
                            _documents.where((d) => d.status == DocumentStatus.pending).length.toString(),
                            Icons.schedule,
                            Colors.orange.shade600,
                          ),
                        ),
                        Expanded(
                          child: _buildStatCard(
                            'Validés',
                            _documents.where((d) => d.status == DocumentStatus.approved).length.toString(),
                            Icons.check_circle,
                            Colors.green.shade600,
                          ),
                        ),
                        Expanded(
                          child: _buildStatCard(
                            'Refusés',
                            _documents.where((d) => d.status == DocumentStatus.rejected).length.toString(),
                            Icons.cancel,
                            Colors.red.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Liste des documents
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: _documents.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.folder_open,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Aucun document téléversé',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Cliquez sur le bouton + pour ajouter votre premier document',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _documents.length,
                              itemBuilder: (context, index) {
                                return _buildDocumentCard(_documents[index]);
                              },
                            ),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showUploadDialog,
        backgroundColor: const Color.fromARGB(255, 5, 126, 67),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          'Ajouter document',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/consultant_dashboard');
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ConsultantProfileScreen(),
              ),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            activeIcon: Icon(Icons.folder),
            label: 'Documents',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

}