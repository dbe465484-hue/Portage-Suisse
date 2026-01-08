<?php
/**
 * EXEMPLE DE CONFIGURATION SMTP
 * Copiez ce fichier et renommez-le en modifiant send_mail.php
 */

// ========================================
// GMAIL - Option recommandée pour débuter
// ========================================

define('SMTP_HOST', 'smtp.gmail.com');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'sunlog.portage@gmail.com');  // Votre adresse Gmail
define('SMTP_PASSWORD', 'xxxx xxxx xxxx xxxx');       // Mot de passe app (16 caractères)
define('FROM_EMAIL', 'sunlog.portage@gmail.com');
define('FROM_NAME', 'Sunlog Portage');

/**
 * COMMENT OBTENIR UN MOT DE PASSE D'APPLICATION GMAIL ?
 * 
 * 1. Créez un compte Gmail dédié
 * 2. Activez la validation en 2 étapes :
 *    → https://myaccount.google.com/security
 * 3. Générez un mot de passe d'application :
 *    → https://myaccount.google.com/apppasswords
 *    → Sélectionnez "Mail" et "Autre"
 * 4. Copiez le mot de passe (16 caractères sans espaces)
 */


// ========================================
// OVH - Si vous avez un hébergement OVH
// ========================================

/*
define('SMTP_HOST', 'ssl0.ovh.net');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'noreply@sunlog-portage.fr');  // Votre adresse email OVH
define('SMTP_PASSWORD', 'votre-mot-de-passe');         // Mot de passe de cette adresse
define('FROM_EMAIL', 'noreply@sunlog-portage.fr');
define('FROM_NAME', 'Sunlog Portage');
*/


// ========================================
// O2SWITCH - Si vous avez O2Switch
// ========================================

/*
define('SMTP_HOST', 'mail.votre-domaine.fr');  // ou o2switch.net
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'noreply@sunlog-portage.fr');
define('SMTP_PASSWORD', 'votre-mot-de-passe');
define('FROM_EMAIL', 'noreply@sunlog-portage.fr');
define('FROM_NAME', 'Sunlog Portage');
*/


// ========================================
// OFFICE 365 / OUTLOOK - Microsoft
// ========================================

/*
define('SMTP_HOST', 'smtp.office365.com');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'noreply@sunlog-portage.fr');
define('SMTP_PASSWORD', 'votre-mot-de-passe');
define('FROM_EMAIL', 'noreply@sunlog-portage.fr');
define('FROM_NAME', 'Sunlog Portage');
*/


// ========================================
// SENDGRID - Service d'envoi d'emails
// ========================================

/*
define('SMTP_HOST', 'smtp.sendgrid.net');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'apikey');
define('SMTP_PASSWORD', 'votre-cle-api-sendgrid');
define('FROM_EMAIL', 'noreply@sunlog-portage.fr');
define('FROM_NAME', 'Sunlog Portage');
*/


// ========================================
// MAILGUN - Service d'envoi d'emails
// ========================================

/*
define('SMTP_HOST', 'smtp.mailgun.org');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'postmaster@mg.sunlog-portage.fr');
define('SMTP_PASSWORD', 'votre-mot-de-passe-mailgun');
define('FROM_EMAIL', 'noreply@sunlog-portage.fr');
define('FROM_NAME', 'Sunlog Portage');
*/

?>
