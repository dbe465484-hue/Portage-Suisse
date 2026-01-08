import '../utils/file_save_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/shared_document_service.dart';
import '../services/auth_service.dart';
import '../utils/file_picker_helper.dart';
import '../widgets/notification_icon_widget.dart';
import '../utils/constants.dart';

import '../services/doc_type_service.dart';

class RHShareDocumentsScreen extends StatefulWidget {
  const RHShareDocumentsScreen({super.key});

  @override
  State<RHShareDocumentsScreen> createState() => _RHShareDocumentsScreenState();
}

class _RHShareDocumentsScreenState extends State<RHShareDocumentsScreen> with TickerProviderStateMixin {
  final SharedDocumentService _sharedDocumentService = SharedDocumentService();
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _consultants = [];
  List<SharedDocumentModel> _sharedDocuments = [];
  Map<String, int> _stats = {};
  bool _isLoading = true;
  String _searchQuery = '';
  final int _currentTabIndex = 0;
  List<String> _docTypes = [];
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadData();
    _animationController.forward();
    DocTypeService.getTypes().then((types) {
      setState(() {
        _docTypes = types;
      });
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final documentsFuture = _sharedDocumentService.getSharedByRH();
    final consultantsFuture = _authService.getConsultants();
    final results = await Future.wait([documentsFuture, consultantsFuture]);
    final documents = results[0] as List<SharedDocumentModel>;
    final consultants = results[1] as List<Map<String, dynamic>>;
    setState(() {
      _sharedDocuments = documents;
      _consultants = consultants;
      _stats = {
        'total': _sharedDocuments.length,
        'downloaded': _sharedDocuments.where((d) => d.isDownloaded).length,
        'pending': _sharedDocuments.where((d) => !d.isDownloaded).length,
      };
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showShareDocumentDialog(String consultantId) async {
    String? selectedType = _docTypes.isNotEmpty ? _docTypes.first : null;
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Partager un document', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type de document :', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _docTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() => selectedType = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text('Description (optionnelle) :', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Ajouter une description du document...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final result = await FilePickerHelper.pickFile(allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'docx', 'doc']);
                      if (result != null && selectedType != null) {
                        await _sharedDocumentService.shareDocument(
                          fileBytes: result.bytes,
                          fileName: result.name,
                          toUserId: consultantId,
                          type: selectedType!,
                          description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Document partagé avec succès', style: GoogleFonts.poppins())));
                        _loadData();
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 80,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade50,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_upload_outlined, size: 32, color: Colors.grey.shade600),
                          const SizedBox(height: 4),
                          Text('Cliquez pour sélectionner le fichier', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Annuler', style: GoogleFonts.poppins()),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatsCards() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(child: _statCard('Total partagés', _stats['total']?.toString() ?? '0', Icons.share, Colors.blue)),
          const SizedBox(width: 8),
          Expanded(child: _statCard('Téléchargés', _stats['downloaded']?.toString() ?? '0', Icons.download_done, Colors.green)),
          const SizedBox(width: 8),
          Expanded(child: _statCard('En attente', _stats['pending']?.toString() ?? '0', Icons.schedule, Colors.orange)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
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
          Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(
            label, 
            style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSharedDocumentsList() {
    final filteredDocs = _sharedDocuments.where((doc) {
      if (_searchQuery.isEmpty) return true;
      return doc.originalName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Stack(
      children: [
        filteredDocs.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(_searchQuery.isEmpty ? 'Aucun document partagé' : 'Aucun résultat pour "$_searchQuery"', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final doc = filteredDocs[index];
                  // Trouver le nom du consultant
                  final consultant = _consultants.firstWhere(
                    (c) => c['uid'] == doc.toUserId,
                    orElse: () => {'fullName': 'Consultant inconnu'}
                  );
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.originalName, 
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(doc.type, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                          Text('Consultant : ${consultant['fullName']}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.blue)),
                          Text('État : ${_getDocumentStatus(doc)}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
                          if (doc.status == 'rejected' && doc.rejectionReason != null)
                            Text('Raison : ${doc.rejectionReason}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.red)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  doc.isDownloaded ? Icons.download_done : Icons.download_rounded,
                                  color: doc.isDownloaded ? Colors.green : Colors.blue,
                                  size: 20,
                                ),
                                tooltip: 'Télécharger',
                                onPressed: () async {
                                  print('RH: Bouton télécharger cliqué pour: ${doc.originalName}');
                                  try {
                                    print('RH: Tentative de téléchargement du document ${doc.id}');
                                    final fileBytes = await _sharedDocumentService.downloadSharedDocument(doc.id);
                                    print('RH: Bytes reçus: ${fileBytes.length} bytes');
                                    if (fileBytes.isNotEmpty) {
                                      print('RH: Sauvegarde du fichier: ${doc.originalName}');
                    
                    
                                      final savedPath = await FileSaveHelper.saveFile(
                                        bytes: fileBytes,
                                        fileName: doc.originalName,
                                      );
                                      print('RH: Fichier sauvegardé à: $savedPath');
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle, color: Colors.white),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    'Document téléchargé avec succès\nEmplacement: $savedPath',
                                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            backgroundColor: Colors.green,
                                            duration: const Duration(seconds: 4),
                                          )
                                        );
                                        _loadData();
                                      }
                                    } else {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(
                                              children: [
                                                const Icon(Icons.warning, color: Colors.white),
                                                const SizedBox(width: 8),
                                                Text('Le document est vide ou introuvable', style: GoogleFonts.poppins(fontSize: 12)),
                                              ],
                                            ),
                                            backgroundColor: Colors.orange,
                                          )
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    print('ERREUR RH: ERREUR lors du téléchargement: $e');
                                    print('ERREUR RH: Stack trace: ${StackTrace.current}');
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Erreur de téléchargement: ${e.toString()}',
                                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                                          ),
                                          backgroundColor: Colors.red,
                                        )
                                      );
                                    }
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                icon: Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                tooltip: 'Supprimer',
                                onPressed: () async {
                                  await _sharedDocumentService.deleteSharedDocument(doc.id);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Document supprimé', style: GoogleFonts.poppins(fontSize: 12))));
                                  _loadData();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        Positioned(
          bottom: 24,
          right: 24,
          child: FloatingActionButton.extended(
            onPressed: () async {
              // Sélectionner le consultant avant de partager
              String? selectedConsultant;
              String searchConsultantQuery = '';
              await showDialog(
                context: context,
                builder: (context) {
                  return StatefulBuilder(
                    builder: (context, setDialogState) {
                      // Filtrer les consultants selon la recherche
                      final filteredConsultants = _consultants.where((consultant) {
                        if (searchConsultantQuery.isEmpty) return true;
                        final fullName = (consultant['fullName'] ?? '').toLowerCase();
                        final email = (consultant['email'] ?? '').toLowerCase();
                        final query = searchConsultantQuery.toLowerCase();
                        return fullName.contains(query) || email.contains(query);
                      }).toList();

                      return AlertDialog(
                        title: Text('Sélectionner un consultant', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                        content: SizedBox(
                          width: 300,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Barre de recherche
                              TextField(
                                decoration: InputDecoration(
                                  hintText: 'Rechercher un consultant...',
                                  hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 14),
                                  prefixIcon: Icon(Icons.search, color: AppColors.primary, size: 20),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                style: GoogleFonts.poppins(fontSize: 14),
                                onChanged: (value) {
                                  setDialogState(() => searchConsultantQuery = value);
                                },
                              ),
                              const SizedBox(height: 16),
                              // Liste des consultants filtrés
                              filteredConsultants.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(24.0),
                                      child: Column(
                                        children: [
                                          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Aucun consultant trouvé',
                                            style: GoogleFonts.poppins(
                                              color: Colors.grey.shade600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Flexible(
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: filteredConsultants.length,
                                        itemBuilder: (context, index) {
                                          final consultant = filteredConsultants[index];
                                          return RadioListTile<String>(
                                            title: Text(
                                              consultant['fullName'] ?? 'Utilisateur',
                                              style: GoogleFonts.poppins(fontSize: 14),
                                            ),
                                            subtitle: Text(
                                              consultant['email'] ?? '',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            value: consultant['uid'],
                                            groupValue: selectedConsultant,
                                            activeColor: AppColors.primary,
                                            onChanged: (value) {
                                              setDialogState(() => selectedConsultant = value);
                                            },
                                          );
                                        },
                                      ),
                                    ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('Annuler', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: selectedConsultant == null ? null : () {
                              Navigator.of(context).pop();
                              _showShareDocumentDialog(selectedConsultant!);
                            },
                            child: Text('Continuer', style: GoogleFonts.poppins()),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
            backgroundColor: Colors.blue,
            icon: const Icon(Icons.share),
            label: Text('Partager un document', style: GoogleFonts.poppins()),
          ),
        ),
      ],
    );
  }

  Widget _buildConsultantsList() {
    // Filtrer les consultants selon la recherche
    final filteredConsultants = _consultants.where((consultant) {
      if (_searchQuery.isEmpty) return true;
      
      final fullName = (consultant['fullName'] ?? '').toLowerCase();
      final email = (consultant['email'] ?? '').toLowerCase();
      final query = _searchQuery.toLowerCase();
      
      return fullName.contains(query) || 
        
             email.contains(query);
    }).toList();
    
    // Debug: afficher les consultants filtrés
    print('RECHERCHE: "$_searchQuery"');
    print('Consultants totaux: ${_consultants.length}');
    print('Consultants filtrés: ${filteredConsultants.length}');
    if (_consultants.isNotEmpty) {
      print('Exemple consultant: ${_consultants.first}');
    }

    if (filteredConsultants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty 
                ? 'Aucun consultant disponible' 
                : 'Aucun consultant trouvé pour "$_searchQuery"',
              style: GoogleFonts.poppins(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredConsultants.length,
      itemBuilder: (context, index) {
        final consultant = filteredConsultants[index];
        final sharedCount = _sharedDocuments.where((doc) => doc.toUserId == consultant['uid']).length;
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 20,
                  child: Text(
                    consultant['firstName']?[0] ?? 'U',
                    style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        consultant['fullName'] ?? 'Utilisateur',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$sharedCount document(s) partagé(s)', 
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.share, size: 20),
                  tooltip: 'Partager un document',
                  onPressed: () => _showShareDocumentDialog(consultant['uid']),
                ),
              ],
            ),
          ),
        );
      },
    );
  }



  String _getDocumentStatus(SharedDocumentModel doc) {
    if (doc.status == 'approved') return 'Validé';
    if (doc.status == 'rejected') return 'Refusé';
    if (doc.isDownloaded) return 'Téléchargé';
    return 'En attente';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.share_outlined, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Partage Documents RH',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [const NotificationIconWidget()],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withOpacity(0.05),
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
                    CircularProgressIndicator(color: AppColors.primary),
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
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeAnimation.value,
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primary.withOpacity(0.1),
                                Colors.white,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.1),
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
                                    colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.cloud_upload,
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
                                      'Partage de Documents RH',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Partagez et gérez vos documents avec les consultants',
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
                      );
                    },
                  ),
                  
                  _buildStatsCards(),
                  
                  // Barre de recherche compacte
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Rechercher un document ou consultant...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: AppColors.primary, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: Colors.grey.shade500, size: 20),
                                onPressed: () => setState(() => _searchQuery = ''),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                      style: GoogleFonts.poppins(fontSize: 14),
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                  ),
                  
                  // Section des onglets compacte
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DefaultTabController(
                        length: 2,
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.all(12),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.1),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TabBar(
                                labelColor: AppColors.primary,
                                unselectedLabelColor: Colors.grey.shade600,
                                indicatorSize: TabBarIndicatorSize.tab,
                                indicatorPadding: const EdgeInsets.all(4),
                                indicator: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                labelStyle: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600),
                                unselectedLabelStyle: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w500),
                                tabs: const [
                                  Tab(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.share_outlined, size: 16),
                                        SizedBox(height: 2),
                                        Text('Documents'),
                                      ],
                                    ),
                                  ),
                                  Tab(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.people_outline, size: 16),
                                        SizedBox(height: 2),
                                        Text('Consultants'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  _buildSharedDocumentsList(),
                                  _buildConsultantsList(),
                                ],
                              ),
                            ),
                          ],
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
