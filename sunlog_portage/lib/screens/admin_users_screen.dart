import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../services/log_service.dart';
import '../utils/firebase_error_translator.dart';

class AdminUsersScreen extends StatefulWidget {
const AdminUsersScreen({super.key});
@override
State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> with TickerProviderStateMixin {
final AuthService _authService = AuthService();
List<Map<String, dynamic>> _users = [];
bool _isLoading = true;
String _searchQuery = '';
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
    _loadUsers();
    _animationController.forward();
  }

@override
  void dispose() {
  _animationController.dispose();
  super.dispose();
  }

    Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _authService.getAllUsers();
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      final errorCode = FirebaseErrorTranslator.extractErrorCode(e.toString());
      final userFriendlyMessage = FirebaseErrorTranslator.translateError(errorCode);
      _showErrorMessage('Erreur lors du chargement: $userFriendlyMessage');
    }
  }

    List<Map<String, dynamic>> get _filteredUsers {
    if (_searchQuery.isEmpty) return _users;
    return _users.where((user) {
      final name = (user['fullName'] ?? '').toLowerCase();
      final email = (user['email'] ?? '').toLowerCase();
      final role = (user['role'] ?? '').toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || email.contains(query) || role.contains(query);
    }).toList();
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppColors.error,
      textColor: AppColors.white,
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppColors.primary,
      textColor: AppColors.white,
    );
  }

  void _showDetailedErrorDialog(String title, String message, String? technicalDetails) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              if (technicalDetails != null) ...[
                const SizedBox(height: 16),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    'Détails techniques',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        technicalDetails,
                        style: GoogleFonts.robotoMono(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Fermer',
                style: GoogleFonts.poppins(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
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
              child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Gestion des Utilisateurs',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              tooltip: 'Actualiser',
              onPressed: _loadUsers,
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _showAddUserDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
          label: Text(
            'Ajouter un utilisateur',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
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
        child: SingleChildScrollView(
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.1),
                            Colors.white,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.group,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gestion Centralisée des Utilisateurs',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Administrez les comptes, rôles et permissions de tous les utilisateurs',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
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
              
              // Statistiques rapides
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(child: _buildStatCard('Total', _users.length.toString(), Icons.people, Colors.blue)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Admins', _users.where((u) => u['role'] == 'admin').length.toString(), Icons.admin_panel_settings, Colors.orange)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('RH', _users.where((u) => u['role'] == 'rh').length.toString(), Icons.business_center, Colors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Consultants', _users.where((u) => u['role'] == 'consultant').length.toString(), Icons.person, Colors.purple)),
                  ],
                ),
              ),
              
              // Barre de recherche moderne
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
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
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, email ou rôle...',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
                      prefixIcon: Icon(Icons.search, color: AppColors.primary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.poppins(),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
              ),
              
              // Section principale des utilisateurs
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gérez les comptes, rôles et accès des utilisateurs de la plateforme.',
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ajoutez, modifiez, activez/désactivez ou supprimez des utilisateurs en toute sécurité. Utilisez les filtres et la recherche pour trouver rapidement un utilisateur.',
                      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Statistiques
              Row(
                children: [
                  _buildStatChip('Total: ${_users.length}', Colors.blue),
                  const SizedBox(width: 8),
                  _buildStatChip('Consultants: ${_users.where((u) => u['role'] == 'consultant').length}', AppColors.primary),
                  const SizedBox(width: 8),
                  _buildStatChip('RH: ${_users.where((u) => u['role'] == 'rh').length}', Colors.green),
                  const SizedBox(width: 8),
                  _buildStatChip('Admins: ${_users.where((u) => u['role'] == 'admin').length}', Colors.orange),
                  const SizedBox(width: 8),
                  _buildStatChip('Actifs: ${_users.where((u) => u['isActive'] == true).length}', Colors.purple),
                  const SizedBox(width: 8),
                  _buildStatChip('Inactifs: ${_users.where((u) => u['isActive'] == false).length}', Colors.red),
                ],
              ),
              const SizedBox(height: 24),
              // Barre de recherche
              TextField(
                decoration: InputDecoration(
                  hintText: 'Rechercher par nom, email ou rôle...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
              const SizedBox(height: 24),
              // Liste des utilisateurs
              _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            'Chargement des utilisateurs...',
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline, size: 64, color: AppColors.textSecondary),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isEmpty 
                                    ? 'Aucun utilisateur trouvé'
                                    : 'Aucun résultat pour "$_searchQuery"',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(0),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            return _buildUserCard(user, index);
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index) {
    final isActive = user['isActive'] ?? true;
    final role = user['role'] ?? 'consultant';
    final createdAt = user['createdAt'];
    String formattedDate = 'Date inconnue';
    
    if (createdAt != null) {
      try {
        final date = DateTime.fromMillisecondsSinceEpoch(createdAt as int);
        formattedDate = '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        formattedDate = 'Date invalide';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: role == 'admin' ? Colors.orange : AppColors.primary,
                  child: Icon(
                    role == 'admin' ? Icons.admin_panel_settings : Icons.person,
                    color: AppColors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Informations utilisateur
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user['fullName'] ?? 'Nom inconnu',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildRoleBadge(role),
                          const SizedBox(width: 8),
                          _buildStatusBadge(isActive),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'] ?? 'Email inconnu',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Créé le: $formattedDate',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      // Affichage des informations consultants
                      if (role == 'consultant') ...[
                        if (user['lastSalary'] != null && user['lastSalary'].toString().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.euro, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                'Dernier salaire: ${user['lastSalary']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (user['currentMission'] != null && user['currentMission'].toString().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.business, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Mission: ${user['currentMission']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                
                // Actions
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) {
                    switch (action) {
                      case 'edit':
                        _showEditUserDialog(user);
                        break;
                      case 'toggle_status':
                        _toggleUserStatus(user);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(user);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 18),
                          const SizedBox(width: 8),
                          Text('Modifier', style: GoogleFonts.poppins()),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle_status',
                      child: Row(
                        children: [
                          Icon(
                            isActive ? Icons.block : Icons.check_circle,
                            size: 18,
                            color: isActive ? Colors.red : AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isActive ? 'Désactiver' : 'Activer',
                            style: GoogleFonts.poppins(),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete, size: 18, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                            'Supprimer',
                            style: GoogleFonts.poppins(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    Color badgeColor;
    String badgeText;
    if (role == 'admin') {
      badgeColor = Colors.orange;
      badgeText = 'ADMIN';
    } else if (role == 'rh') {
      badgeColor = Colors.green;
      badgeText = 'RH';
    } else {
      badgeColor = AppColors.primary;
      badgeText = 'CONSULTANT';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: badgeColor,
          width: 1,
        ),
      ),
      child: Text(
        badgeText,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: badgeColor,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.primary : Colors.red,
          width: 1,
        ),
      ),
      child: Text(
        isActive ? 'ACTIF' : 'INACTIF',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isActive ? AppColors.primary : Colors.red,
        ),
      ),
    );
  }

  // Dialogs et actions
  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => _UserFormDialog(
        title: 'Ajouter un Utilisateur',
        onSave: (userData) async {
          setState(() => _isLoading = true);
          try {
            final userUid = await _authService.createUserByAdmin(
              email: userData['email']!,
              password: userData['password']!,
              fullName: userData['fullName']!,
              role: userData['role']!,
              lastSalary: userData['lastSalary'],
              currentMission: userData['currentMission'],
            );
            
            // Mettre à jour les champs téléphone et adresse si renseignés
            if ((userData['phone']?.isNotEmpty ?? false) || (userData['address']?.isNotEmpty ?? false)) {
              await _authService.updateUserProfile(
                uid: userUid,
                profileData: {
                  if (userData['phone']?.isNotEmpty ?? false) 'phone': userData['phone']!,
                  if (userData['address']?.isNotEmpty ?? false) 'address': userData['address']!,
                },
              );
            }
            await LogService.addLog(action: 'Ajout utilisateur: ${userData['fullName']} (${userData['role']})');
            _showSuccessMessage('Utilisateur créé avec succès ! Il pourra se connecter avec ses identifiants.');
            await _loadUsers(); // Recharger la liste sans déconnecter l'admin
          } catch (e) {
            final errorCode = FirebaseErrorTranslator.extractErrorCode(e.toString());
            final userFriendlyMessage = FirebaseErrorTranslator.translateError(errorCode);
            if (errorCode.contains('email-already-in-use') || errorCode.contains('invalid-email')) {
              _showDetailedErrorDialog(
                'Erreur lors de la création',
                userFriendlyMessage,
                e.toString(),
              );
            } else {
              _showErrorMessage(userFriendlyMessage);
            }
          } finally {
            setState(() => _isLoading = false);
          }
        },
      ),
    );
  }

  void _showEditUserDialog(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => _UserFormDialog(
        title: 'Modifier l\'Utilisateur',
        userData: user,
        isEditing: true,
        onSave: (userData) async {
          setState(() => _isLoading = true);
          try {
            await _authService.updateUserProfile(
              uid: user['uid'],
              profileData: {
                'fullName': userData['fullName']!,
                'role': userData['role']!,
                'phone': userData['phone']!,
                'address': userData['address']!,
                'lastSalary': userData['lastSalary'],
                'currentMission': userData['currentMission'],
                'updatedAt': DateTime.now().toIso8601String(),
              },
            );
            await LogService.addLog(action: 'Modification utilisateur: ${userData['fullName']} (${userData['role']})');
            _showSuccessMessage('Utilisateur modifié avec succès !');
            await _loadUsers();
          } catch (e) {
            final errorCode = FirebaseErrorTranslator.extractErrorCode(e.toString());
            final userFriendlyMessage = FirebaseErrorTranslator.translateError(errorCode);
            _showErrorMessage('Erreur lors de la modification: $userFriendlyMessage');
          } finally {
            setState(() => _isLoading = false);
          }
        },
      ),
    );
  }

  void _toggleUserStatus(Map<String, dynamic> user) async {
    setState(() => _isLoading = true);
    try {
      await _authService.toggleUserStatus(user['uid']);
      final newStatus = !(user['isActive'] ?? true);
      await LogService.addLog(action: '${newStatus ? 'Activation' : 'Désactivation'} utilisateur: ${user['fullName']}');
      _showSuccessMessage(
        newStatus ? 'Utilisateur activé' : 'Utilisateur désactivé'
      );
      await _loadUsers();
    } catch (e) {
      final errorCode = FirebaseErrorTranslator.extractErrorCode(e.toString());
      final userFriendlyMessage = FirebaseErrorTranslator.translateError(errorCode);
      _showErrorMessage('Changement de statut: $userFriendlyMessage');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(
              'Confirmer la suppression',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Êtes-vous sûr de vouloir supprimer cet utilisateur ?',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user['fullName'] ?? 'Nom inconnu'}',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '📧 ${user['email'] ?? 'Email inconnu'}',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                  Text(
                    '🏷️ ${user['role'] == 'admin' ? 'Administrateur' : 'Consultant'}',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Cette action est irréversible et supprimera définitivement toutes les données associées.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                  await _authService.deleteUser(user['uid']);
                  await LogService.addLog(action: 'Suppression utilisateur: ${user['fullName']}');
                  _showSuccessMessage('Utilisateur supprimé avec succès');
                  await _loadUsers();
                } catch (e) {
                  final errorCode = FirebaseErrorTranslator.extractErrorCode(e.toString());
                  final userFriendlyMessage = FirebaseErrorTranslator.translateError(errorCode);
                  _showErrorMessage('Suppression: $userFriendlyMessage');
                } finally {
                  setState(() => _isLoading = false);
                }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: AppColors.white,
            ),
            child: Text(
              'Supprimer définitivement',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// Dialog de formulaire utilisateur
class _UserFormDialog extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? userData;
  final bool isEditing;
  final Function(Map<String, String?>) onSave;

  const _UserFormDialog({
    required this.title,
    this.userData,
    this.isEditing = false,
    required this.onSave,
  });

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _lastSalaryController = TextEditingController();
  final _currentMissionController = TextEditingController();
  String _selectedRole = 'consultant';

  @override
  void initState() {
    super.initState();
    if (widget.userData != null) {
      _nameController.text = widget.userData!['fullName'] ?? '';
      _emailController.text = widget.userData!['email'] ?? '';
      _selectedRole = widget.userData!['role'] ?? 'consultant';
      _phoneController.text = widget.userData!['phone'] ?? '';
      _addressController.text = widget.userData!['address'] ?? '';
      _lastSalaryController.text = widget.userData!['lastSalary'] ?? '';
      _currentMissionController.text = widget.userData!['currentMission'] ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _lastSalaryController.dispose();
    _currentMissionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 500,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header fixe
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Text(
                  widget.title,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              // Contenu scrollable
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              // Nom complet
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom complet',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Le nom est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email (lecture seule en mode édition)
              TextFormField(
                controller: _emailController,
                enabled: !widget.isEditing, // Désactivé en mode édition
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.email),
                  helperText: widget.isEditing ? 'Email non modifiable' : null,
                ),
                validator: (value) {
                  if (!widget.isEditing && (value?.isEmpty ?? true)) {
                    return 'L\'email est requis';
                  }
                  if (value != null && value.isNotEmpty && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Format d\'email invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Téléphone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                  helperText: 'Optionnel',
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Adresse
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Adresse',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                  helperText: 'Optionnel',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Mot de passe (seulement pour création)
              if (!widget.isEditing) ...[
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                    helperText: 'Minimum 6 caractères',
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Le mot de passe est requis';
                    }
                    if (value!.length < 6) {
                      return 'Minimum 6 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Rôle
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Rôle',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.admin_panel_settings),
                ),
                items: const [
                  DropdownMenuItem(value: 'consultant', child: Text('Consultant')),
                  DropdownMenuItem(value: 'rh', child: Text('RH')),
                  DropdownMenuItem(value: 'admin', child: Text('Administrateur')),
                ],
                onChanged: (value) {
                  setState(() => _selectedRole = value!);
                },
              ),

              // Champs spécifiques aux consultants
              if (_selectedRole == 'consultant') ...[
                const SizedBox(height: 16),
                
                // Dernier salaire
                TextFormField(
                  controller: _lastSalaryController,
                  decoration: const InputDecoration(
                    labelText: 'Dernier salaire',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.euro),
                    helperText: 'Ex: 45000€, 500€/jour, etc.',
                  ),
                  validator: (value) {
                    // Optionnel pour les consultants
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Mission en cours
                TextFormField(
                  controller: _currentMissionController,
                  decoration: const InputDecoration(
                    labelText: 'Mission en cours / Société',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                    helperText: 'Ex: Projet CRM chez ABC Corp',
                  ),
                  maxLines: 2,
                  validator: (value) {
                    // Optionnel pour les consultants
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 24),

                    ],
                  ),
                ),
              ),
              
              // Boutons fixes en bas
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Annuler', style: GoogleFonts.poppins()),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final userData = {
                            'fullName': _nameController.text.trim(),
                            'role': _selectedRole,
                            'phone': _phoneController.text.trim(),
                            'address': _addressController.text.trim(),
                            'lastSalary': _selectedRole == 'consultant' ? _lastSalaryController.text.trim() : null,
                            'currentMission': _selectedRole == 'consultant' ? _currentMissionController.text.trim() : null,
                          };

                          // Ajouter email et mot de passe seulement lors de la création
                          if (!widget.isEditing) {
                            userData['email'] = _emailController.text.trim();
                            userData['password'] = _passwordController.text;
                          }

                          Navigator.pop(context);
                          widget.onSave(userData);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                      ),
                      child: Text(
                        widget.isEditing ? 'Modifier' : 'Créer',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}