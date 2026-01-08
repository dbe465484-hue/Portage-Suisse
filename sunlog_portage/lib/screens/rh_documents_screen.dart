import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/document_service.dart';
import '../utils/firebase_error_translator.dart';
import '../widgets/notification_icon_widget.dart';
import '../services/auth_service.dart';
import '../utils/file_save_helper.dart';

  /// Widget bulle colorée pour l'état du document
  Widget _statusBubble(DocumentStatus status) {
    Color bgColor;
    String label;
    if (status == DocumentStatus.approved) {
      bgColor = Colors.green.shade600;
      label = 'Validé';
    } else if (status == DocumentStatus.rejected) {
      bgColor = Colors.red.shade600;
      label = 'Refusé';
    } else if (status == DocumentStatus.pending) {
      bgColor = Colors.orange.shade600;
      label = 'En attente';
    } else if (status == DocumentStatus.needsRevision) {
      bgColor = Colors.blue.shade600;
      label = 'À réviser';
    } else {
      bgColor = Colors.grey;
      label = 'Inconnu';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

class RHDocumentsScreen extends StatefulWidget {
  const RHDocumentsScreen({super.key});

  @override
  State<RHDocumentsScreen> createState() => _RHDocumentsScreenState();
}

class _RHDocumentsScreenState extends State<RHDocumentsScreen> with TickerProviderStateMixin {
  final DocumentService _documentService = DocumentService();
  late TabController _tabController;
  List<DocumentModel> _allDocuments = [];
  List<DocumentModel> _pendingDocuments = [];
  Map<String, int> _stats = {};
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDocuments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDocuments() async {
    try {
      setState(() => _isLoading = true);
      final documents = await _documentService.getAllDocuments();
      setState(() {
        _allDocuments = documents;
        _pendingDocuments = _allDocuments.where((doc) => doc.status == DocumentStatus.pending).toList();
        _stats = {
          'total': _allDocuments.length,
          'pending': _pendingDocuments.length,
          'approved': _allDocuments.where((doc) => doc.status == DocumentStatus.approved).length,
          'rejected': _allDocuments.where((doc) => doc.status == DocumentStatus.rejected).length,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white),
            child: Text('OK', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Total', _stats['total']?.toString() ?? '0', Icons.folder, const Color.fromARGB(255, 5, 126, 67))),
          const SizedBox(width: 6),
          Expanded(child: _buildStatCard('En attente', _stats['pending']?.toString() ?? '0', Icons.schedule, Colors.orange.shade600)),
          const SizedBox(width: 6),
          Expanded(child: _buildStatCard('Validés', _stats['approved']?.toString() ?? '0', Icons.check_circle, Colors.green.shade600)),
          const SizedBox(width: 6),
          Expanded(child: _buildStatCard('Refusés', _stats['rejected']?.toString() ?? '0', Icons.cancel, Colors.red.shade600)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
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
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          Text(
            label, 
            style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsList(List<DocumentModel> documents, {bool showActions = true}) {
    final filteredDocs = documents.where((doc) {
      if (_searchQuery.isEmpty) return true;
      return doc.originalName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             doc.category.toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredDocs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'Aucun document trouvé' : 'Aucun résultat pour "$_searchQuery"',
              style: GoogleFonts.poppins(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredDocs.length,
      itemBuilder: (context, index) {
        return _buildDocumentCard(filteredDocs[index], showActions: showActions);
      },
    );
  }

  Widget _buildStatisticsTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Répartition des documents', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildStatusBar('En attente', _stats['pending'] ?? 0, _stats['total'] ?? 1, Colors.orange),
                const SizedBox(height: 8),
                _buildStatusBar('Validés', _stats['approved'] ?? 0, _stats['total'] ?? 1, Colors.green),
                const SizedBox(height: 8),
                _buildStatusBar('Refusés', _stats['rejected'] ?? 0, _stats['total'] ?? 1, Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: GoogleFonts.poppins(fontSize: 12)),
        ),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage / 100,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$count (${percentage.toStringAsFixed(1)}%)', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildDocumentCard(DocumentModel doc, {bool showActions = true}) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: AuthService().getUserData(doc.userId),
      builder: (context, snapshot) {
        String fullName = 'Consultant inconnu';
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          fullName = snapshot.data?['fullName'] ?? 'Consultant inconnu';
        }
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            title: Text(doc.originalName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Consultant : $fullName', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                Text(doc.category.toString(), style: GoogleFonts.poppins()),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _statusBubble(doc.status),
                    if (doc.status == DocumentStatus.rejected && doc.statusComment != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text('Raison : ${doc.statusComment}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.red)),
                      ),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.download_rounded, color: Colors.blue),
                  tooltip: 'Télécharger',
                  onPressed: () async {
                    print('RH DOC: Bouton télécharger cliqué pour: ${doc.originalName}');
                    try {
                      print('RH DOC: Tentative de téléchargement du document ${doc.id}');
                      // Récupérer les bytes du document
                      final fileBytes = await _documentService.downloadDocument(doc.id);
                      print('RH DOC: Bytes reçus: ${fileBytes.length} bytes');
                      if (fileBytes.isNotEmpty) {
                        print('RH DOC: Sauvegarde du fichier: ${doc.originalName}');
                        // Sauvegarder le fichier sur le dispositif
                        final savedPath = await FileSaveHelper.saveFile(
                          bytes: fileBytes,
                          fileName: doc.originalName,
                        );
                        print('RH DOC: Fichier sauvegardé à: $savedPath');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Document téléchargé avec succès !',
                                      style: GoogleFonts.poppins(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 4),
                            )
                          );
                          _loadDocuments();
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.warning, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text('Le document est vide ou introuvable', style: GoogleFonts.poppins()),
                                ],
                              ),
                              backgroundColor: Colors.orange,
                            )
                          );
                        }
                      }
                    } catch (e) {
                      print('ERREUR RH DOC: ERREUR lors du téléchargement: $e');
                      print('ERREUR RH DOC: Stack trace: ${StackTrace.current}');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.error, color: Colors.white),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Erreur de téléchargement: ${e.toString()}',
                                    style: GoogleFonts.poppins(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: Colors.red,
                          )
                        );
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Supprimer',
                  onPressed: () async {
                    await _documentService.deleteDocument(doc.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Document supprimé', style: GoogleFonts.poppins())));
                    _loadDocuments();
                  },
                ),
                if (showActions) ...[
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                    tooltip: 'Valider',
                    onPressed: doc.status == DocumentStatus.approved ? null : () async {
                      await _documentService.updateDocumentStatus(doc.id, DocumentStatus.approved);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Document validé', style: GoogleFonts.poppins())));
                      _loadDocuments();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel_outlined, color: Colors.orange),
                    tooltip: 'Refuser',
                    onPressed: doc.status == DocumentStatus.rejected ? null : () async {
                      String? reason = await _showRefuseReasonDialog(context);
                      if (reason != null && reason.isNotEmpty) {
                        await _documentService.rejectDocument(doc.id, reason);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Document refusé', style: GoogleFonts.poppins())));
                        _loadDocuments();
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }


  Future<String?> _showRefuseReasonDialog(BuildContext context) async {
    final controller = TextEditingController();
    return await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Raison du refus', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Indiquez la raison du refus'),
            maxLines: 2,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler', style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: Text('Valider', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: const Icon(
                Icons.folder_shared,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Documents Partagés RH',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Gestion et validation des documents',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 5, 126, 67),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 5, 126, 67),
                Color.fromARGB(255, 4, 100, 53),
              ],
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          const NotificationIconWidget(),
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.more_vert, color: Colors.white, size: 20),
            ),
            onSelected: (String value) {
              switch (value) {
                case 'refresh':
                  _loadDocuments();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'refresh',
                child: ListTile(
                  leading: Icon(Icons.refresh),
                  title: Text('Actualiser'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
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
                            Icons.folder_shared,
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
                                'Documents Partagés',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 5, 126, 67),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Validez et gérez les documents des consultants',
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
                  // Barre de recherche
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
                  
                  // TabBar sous la barre de recherche
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.3), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: const Color.fromARGB(255, 5, 126, 67),
                      unselectedLabelColor: Colors.grey.shade600,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.all(4),
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(255, 5, 126, 67).withOpacity(0.2),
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
                              Icon(Icons.pending_actions, size: 16),
                              SizedBox(height: 2),
                              Text('Validation'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder, size: 16),
                              SizedBox(height: 2),
                              Text('Documents'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.analytics, size: 16),
                              SizedBox(height: 2),
                              Text('Stats'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildDocumentsList(_pendingDocuments, showActions: true),
                        _buildDocumentsList(_allDocuments, showActions: false),
                        _buildStatisticsTab(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}


