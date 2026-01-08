import 'package:http/http.dart' as http;

/// Service d'envoi d'emails via send_mail.php directement
class EmailService {
  // URL directe pour envoyer les emails
  static const String _sendMailUrl = 'http://my.sunlog-portage.fr/api/send_mail.php';
  static const String _apiKey = 'P0rt@ge2025!';

  /// Envoie un email directement via send_mail.php
  Future<bool> sendEmail({
    required String to,
    required String subject,
    required String text,
    String? html,
  }) async {
    try {
      print('📧 Envoi direct de l\'email - Destinataire: $to');

      // Envoyer l'email directement via HTTP
      final response = await http.post(
        Uri.parse(_sendMailUrl),
        body: {
          'api_key': _apiKey,
          'to': to,
          'subject': subject,
          'text': text,
          if (html != null) 'html': html,
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('  ✅ Email envoyé avec succès');
        return true;
      } else {
        print('  ❌ Erreur envoi email: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('  ❌ Erreur lors de l\'envoi email: $e');
      return false;
    }
  }

  /// Envoie un email de document validé au consultant
  Future<void> sendDocumentValidatedEmail({
    required String consultantEmail,
    required String consultantName,
    required String documentName,
    required String documentType,
    String? validatedBy,
  }) async {
    final subject = 'Document validé - $documentName';
    
    final text = '''
Bonjour $consultantName,

Votre document "$documentName" (type: $documentType) a été validé avec succès.

${validatedBy != null ? 'Validé par: $validatedBy\n' : ''}
Vous pouvez maintenant consulter le statut de votre document dans votre espace personnel.

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Document validé',
      greeting: 'Bonjour $consultantName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Votre document <strong>$documentName</strong> (type: <em>$documentType</em>) 
          a été <span style="color: #10b981; font-weight: bold;">validé avec succès</span>.
        </p>
        ${validatedBy != null ? '<p style="font-size: 14px; color: #666;">Validé par: $validatedBy</p>' : ''}
        <div style="background-color: #f0fdf4; border-left: 4px solid #10b981; padding: 15px; margin: 20px 0;">
          <p style="margin: 0; color: #059669;">
            ✓ Votre document est maintenant disponible dans votre espace personnel.
          </p>
        </div>
      ''',
    );

    await sendEmail(
      to: consultantEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie un email de document refusé au consultant
  Future<void> sendDocumentRejectedEmail({
    required String consultantEmail,
    required String consultantName,
    required String documentName,
    required String documentType,
    required String rejectionReason,
    String? rejectedBy,
  }) async {
    final subject = 'Document refusé - $documentName';
    
    final text = '''
Bonjour $consultantName,

Votre document "$documentName" (type: $documentType) a été refusé.

Raison du refus:
$rejectionReason

${rejectedBy != null ? 'Traité par: $rejectedBy\n' : ''}
Veuillez corriger votre document et le soumettre à nouveau.

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Document refusé',
      greeting: 'Bonjour $consultantName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Votre document <strong>$documentName</strong> (type: <em>$documentType</em>) 
          a été <span style="color: #ef4444; font-weight: bold;">refusé</span>.
        </p>
        <div style="background-color: #fef2f2; border-left: 4px solid #ef4444; padding: 15px; margin: 20px 0;">
          <p style="margin: 0 0 10px 0; font-weight: bold; color: #991b1b;">Raison du refus:</p>
          <p style="margin: 0; color: #7f1d1d;">$rejectionReason</p>
        </div>
        ${rejectedBy != null ? '<p style="font-size: 14px; color: #666;">Traité par: $rejectedBy</p>' : ''}
        <p style="font-size: 14px; color: #666; margin-top: 20px;">
          Veuillez corriger votre document selon les indications ci-dessus et le soumettre à nouveau.
        </p>
      ''',
    );

    await sendEmail(
      to: consultantEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie un email de document à réviser au consultant
  Future<void> sendDocumentNeedsRevisionEmail({
    required String consultantEmail,
    required String consultantName,
    required String documentName,
    required String documentType,
    required String revisionComment,
  }) async {
    final subject = 'Document à réviser - $documentName';
    
    final text = '''
Bonjour $consultantName,

Votre document "$documentName" (type: $documentType) nécessite des modifications.

Détails:
$revisionComment

Veuillez apporter les modifications demandées et soumettre à nouveau le document.

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Document à réviser',
      greeting: 'Bonjour $consultantName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Votre document <strong>$documentName</strong> (type: <em>$documentType</em>) 
          <span style="color: #f59e0b; font-weight: bold;">nécessite des modifications</span>.
        </p>
        <div style="background-color: #fffbeb; border-left: 4px solid #f59e0b; padding: 15px; margin: 20px 0;">
          <p style="margin: 0 0 10px 0; font-weight: bold; color: #92400e;">Modifications demandées:</p>
          <p style="margin: 0; color: #78350f;">$revisionComment</p>
        </div>
        <p style="font-size: 14px; color: #666; margin-top: 20px;">
          Veuillez apporter les modifications demandées et soumettre à nouveau le document.
        </p>
      ''',
    );

    await sendEmail(
      to: consultantEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie une notification de nouveau document aux RH
  Future<void> sendNewDocumentNotificationToRH({
    required String rhEmail,
    required String rhName,
    required String consultantName,
    required String consultantEmail,
    required String documentName,
    required String documentType,
  }) async {
    final subject = 'Nouveau document à valider - $consultantName';
    
    final text = '''
Bonjour $rhName,

Un nouveau document a été téléversé et attend votre validation.

Consultant: $consultantName ($consultantEmail)
Document: $documentName
Type: $documentType

Veuillez vous connecter à votre espace RH pour traiter ce document.

Cordialement,
Système Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Nouveau document à valider',
      greeting: 'Bonjour $rhName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Un nouveau document a été téléversé et <strong>attend votre validation</strong>.
        </p>
        <div style="background-color: #eff6ff; border-left: 4px solid #3b82f6; padding: 15px; margin: 20px 0;">
          <p style="margin: 0 0 8px 0;"><strong>Consultant:</strong> $consultantName</p>
          <p style="margin: 0 0 8px 0;"><strong>Email:</strong> $consultantEmail</p>
          <p style="margin: 0 0 8px 0;"><strong>Document:</strong> $documentName</p>
          <p style="margin: 0;"><strong>Type:</strong> $documentType</p>
        </div>
        <p style="font-size: 14px; color: #666; margin-top: 20px;">
          Veuillez vous connecter à votre espace RH pour traiter ce document.
        </p>
      ''',
    );

    await sendEmail(
      to: rhEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie une notification de document partagé au consultant
  Future<void> sendDocumentSharedEmail({
    required String consultantEmail,
    required String consultantName,
    required String documentName,
    required String documentType,
    required String sharedBy,
    String? description,
  }) async {
    final subject = 'Nouveau document reçu - $documentName';
    
    final text = '''
Bonjour $consultantName,

Un nouveau document a été partagé avec vous.

Document: $documentName
Type: $documentType
Partagé par: $sharedBy
${description != null ? 'Description: $description\n' : ''}
Connectez-vous à votre espace pour consulter ce document.

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Nouveau document reçu',
      greeting: 'Bonjour $consultantName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Un nouveau document a été <strong>partagé avec vous</strong>.
        </p>
        <div style="background-color: #f0f9ff; border-left: 4px solid #0ea5e9; padding: 15px; margin: 20px 0;">
          <p style="margin: 0 0 8px 0;"><strong>Document:</strong> $documentName</p>
          <p style="margin: 0 0 8px 0;"><strong>Type:</strong> $documentType</p>
          <p style="margin: 0 0 8px 0;"><strong>Partagé par:</strong> $sharedBy</p>
          ${description != null ? '<p style="margin: 0;"><strong>Description:</strong> $description</p>' : ''}
        </div>
        <p style="font-size: 14px; color: #666; margin-top: 20px;">
          Connectez-vous à votre espace pour consulter et télécharger ce document.
        </p>
      ''',
    );

    await sendEmail(
      to: consultantEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie une notification de création de compte
  Future<void> sendAccountCreatedEmail({
    required String userEmail,
    required String userName,
    required String userRole,
    required String temporaryPassword,
  }) async {
    final subject = 'Bienvenue sur Sunlog Portage';
    
    final text = '''
Bonjour $userName,

Votre compte Sunlog Portage a été créé avec succès !

Rôle: $userRole
Email: $userEmail
Mot de passe temporaire: $temporaryPassword

Veuillez vous connecter et changer votre mot de passe lors de votre première connexion.

Lien de connexion: https://sunlog-portage.fr

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: 'Bienvenue sur Sunlog Portage',
      greeting: 'Bonjour $userName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          Votre compte Sunlog Portage a été <strong>créé avec succès</strong> !
        </p>
        <div style="background-color: #f0fdf4; border-left: 4px solid #10b981; padding: 15px; margin: 20px 0;">
          <p style="margin: 0 0 8px 0;"><strong>Rôle:</strong> $userRole</p>
          <p style="margin: 0 0 8px 0;"><strong>Email:</strong> $userEmail</p>
          <p style="margin: 0;"><strong>Mot de passe temporaire:</strong> <code style="background-color: #e5e7eb; padding: 2px 6px; border-radius: 3px;">$temporaryPassword</code></p>
        </div>
        <div style="background-color: #fef3c7; border-left: 4px solid #f59e0b; padding: 15px; margin: 20px 0;">
          <p style="margin: 0; color: #92400e;">
            Veuillez changer votre mot de passe lors de votre première connexion.
          </p>
        </div>
        <div style="text-align: center; margin: 30px 0;">
          <a href="https://sunlog-portage.fr" style="display: inline-block; background-color: #3b82f6; color: white; padding: 12px 30px; text-decoration: none; border-radius: 6px; font-weight: bold;">
            Se connecter maintenant
          </a>
        </div>
      ''',
    );

    await sendEmail(
      to: userEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Envoie une notification générique
  Future<void> sendGenericNotificationEmail({
    required String userEmail,
    required String userName,
    required String notificationTitle,
    required String notificationMessage,
  }) async {
    final subject = notificationTitle;
    
    final text = '''
Bonjour $userName,

$notificationMessage

Cordialement,
L'équipe Sunlog Portage
''';

    final html = _buildEmailTemplate(
      title: notificationTitle,
      greeting: 'Bonjour $userName,',
      mainContent: '''
        <p style="font-size: 16px; line-height: 1.6; color: #333;">
          $notificationMessage
        </p>
      ''',
    );

    await sendEmail(
      to: userEmail,
      subject: subject,
      text: text,
      html: html,
    );
  }

  /// Construit un template HTML professionnel pour les emails
  String _buildEmailTemplate({
    required String title,
    required String greeting,
    required String mainContent,
  }) {
    return '''
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$title</title>
</head>
<body style="margin: 0; padding: 0; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f3f4f6;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color: #f3f4f6; padding: 20px 0;">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0" style="background-color: white; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1);">
          
          <!-- Header -->
          <tr>
            <td style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); padding: 30px 40px; text-align: center;">
              <h1 style="margin: 0; color: white; font-size: 24px; font-weight: 600;">
                Sunlog Portage
              </h1>
            </td>
          </tr>
          
          <!-- Body -->
          <tr>
            <td style="padding: 40px;">
              <p style="margin: 0 0 20px 0; font-size: 18px; color: #333;">$greeting</p>
              
              $mainContent
              
              <p style="margin: 30px 0 0 0; font-size: 14px; color: #666;">
                Cordialement,<br>
                <strong>L'équipe Sunlog Portage</strong>
              </p>
            </td>
          </tr>
          
          <!-- Footer -->
          <tr>
            <td style="background-color: #f9fafb; padding: 20px 40px; text-align: center; border-top: 1px solid #e5e7eb;">
              <p style="margin: 0 0 10px 0; font-size: 12px; color: #6b7280;">
                © ${DateTime.now().year} Sunlog Portage. Tous droits réservés.
              </p>
              <p style="margin: 0; font-size: 12px; color: #9ca3af;">
                Si vous avez des questions, contactez-nous à 
                <a href="mailto:contact@sunlog-portage.fr" style="color: #3b82f6; text-decoration: none;">contact@sunlog-portage.fr</a>
              </p>
            </td>
          </tr>
          
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';
  }
}
