// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get offlineBanner => 'Vous êtes hors ligne. Affichage des résultats enregistrés.';

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opportunités',
      one: '1 opportunité',
      zero: '0 opportunité',
    );
    return '$_temp0';
  }

  @override
  String get exploreWhatsNext => 'EXPLOREZ LA SUITE';

  @override
  String get findYourNextOpportunity => 'Trouvez votre\nprochaine opportunité';

  @override
  String get discoverOpportunities =>
      'Découvrez des opportunités qui correspondent à vos compétences.';

  @override
  String get recommendedForYou => 'Recommandées pour vous';

  @override
  String get noOpportunitiesYet => 'Aucune opportunité pour le moment';

  @override
  String get noOpportunitiesMessage => 'Revenez bientôt. Les nouvelles annonces apparaissent ici.';

  @override
  String get applicants => 'Candidats';

  @override
  String get noApplicantsYet => 'Aucun candidat pour le moment';

  @override
  String get noApplicantsMessage => 'Les nouvelles candidatures apparaîtront ici.';

  @override
  String get viewCv => 'Voir le CV';

  @override
  String viewCvNamed(String fileName) {
    return 'Voir le CV · $fileName';
  }

  @override
  String get couldNotOpenCv => 'Impossible d\'ouvrir le CV.';

  @override
  String get skillsLabel => 'Compétences';

  @override
  String get coverMessageTitle => 'Message de motivation';

  @override
  String get noCoverMessage => 'Aucun message de motivation.';

  @override
  String get statusLabel => 'Statut';

  @override
  String applicantStatusChanged(String name, String status) {
    return '$name : $status';
  }

  @override
  String get openProfile => 'Ouvrir le profil';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get searchOpportunitiesTitle => 'Rechercher des opportunités';

  @override
  String get searchHint => 'Intitulé, compétence ou mot-clé';

  @override
  String get allLocations => 'Tous les lieux';

  @override
  String get allTypes => 'Tous les types';

  @override
  String get noMatchesFound => 'Aucun résultat';

  @override
  String get noMatchesMessage => 'Essayez un autre mot-clé ou retirez des filtres.';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get pageNotFound => 'Page introuvable';

  @override
  String get sessionExpired => 'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSearch => 'Recherche';

  @override
  String get navMyPosts => 'Mes annonces';

  @override
  String get navProfile => 'Profil';

  @override
  String get welcomeBack => 'BON RETOUR !';

  @override
  String get manageYourOpportunities => 'Gérez vos\nopportunités';

  @override
  String get addNewOpportunity => 'Ajouter une opportunité';

  @override
  String get recentPosts => 'Annonces récentes';

  @override
  String get noPostsYet => 'Aucune annonce pour le moment';

  @override
  String get noPostsHomeMessage =>
      'Touchez « Ajouter une opportunité » pour publier votre première annonce.';

  @override
  String get noPostsMyPostsMessage => 'Vos opportunités publiées apparaîtront ici.';

  @override
  String get addNewShort => '+ Ajouter';

  @override
  String get postOptions => 'Options de l\'annonce';

  @override
  String get viewApplicants => 'Voir les candidats';

  @override
  String applicantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidats',
      one: '1 candidat',
      zero: '0 candidat',
    );
    return '$_temp0';
  }

  @override
  String get editPost => 'Modifier l\'annonce';

  @override
  String get closePost => 'Clôturer l\'annonce (arrêter les candidatures)';

  @override
  String get reopenPost => 'Rouvrir l\'annonce';

  @override
  String get deletePost => 'Supprimer l\'annonce';

  @override
  String get postUpdated => 'Annonce mise à jour.';

  @override
  String get postClosed => 'Annonce clôturée.';

  @override
  String get postReopened => 'Annonce rouverte.';

  @override
  String get postDeleted => 'Annonce supprimée.';

  @override
  String get deletePostTitle => 'Supprimer cette annonce ?';

  @override
  String deletePostMessage(String title, String applicants) {
    return 'Cela supprime « $title » et toutes ses candidatures ($applicants). Cette action est irréversible.';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get splashTagline => 'Votre prochaine opportunité commence\nici.';

  @override
  String get getStarted => 'Commencer';

  @override
  String get logInToContinue => 'Connectez-vous pour continuer.';

  @override
  String get emailAddressLabel => 'Adresse e-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get logIn => 'Se connecter';

  @override
  String get noAccountPrompt => 'Vous n\'avez pas de compte ? ';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get haveAccountPrompt => 'Vous avez déjà un compte ? ';

  @override
  String get joinHiring => 'Rejoignez Khadamni et commencez à recruter.';

  @override
  String get joinToday => 'Rejoignez Khadamni dès aujourd\'hui.';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get phoneNumberLabel => 'Numéro de téléphone';

  @override
  String get companyNameLabel => 'Nom de l\'entreprise';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get appNameOverline => 'KHADAMNI';

  @override
  String get chooseRoleTitle => 'Créez votre compte';

  @override
  String get chooseRoleSubtitle => 'Choisissez comment utiliser Khadamni.';

  @override
  String get roleSeekerTitle => 'Je cherche un emploi';

  @override
  String get roleSeekerSubtitle => 'Trouvez des emplois et des opportunités freelance.';

  @override
  String get roleEmployerTitle => 'Je recrute';

  @override
  String get roleEmployerSubtitle => 'Publiez des opportunités et trouvez des candidats.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get emailRequired => 'L\'adresse e-mail est obligatoire';

  @override
  String get emailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get passwordRequired => 'Le mot de passe est obligatoire';

  @override
  String get passwordTooShort => 'Utilisez au moins 8 caractères';

  @override
  String get phoneInvalid => 'Saisissez un numéro de téléphone valide';

  @override
  String get fullNameRequired => 'Le nom complet est obligatoire';

  @override
  String get companyNameRequired => 'Le nom de l\'entreprise est obligatoire';

  @override
  String get titleRequired => 'Le titre est obligatoire';

  @override
  String get locationRequired => 'Le lieu est obligatoire';

  @override
  String get descriptionRequired => 'La description est obligatoire';

  @override
  String get requiredSkillsRequired => 'Les compétences requises sont obligatoires';

  @override
  String get applyTitle => 'Postuler à l\'opportunité';

  @override
  String get applicantFullNameLabel => 'Nom complet du candidat';

  @override
  String get applicantEmailLabel => 'Adresse e-mail du candidat';

  @override
  String get cvUploadLabel => 'Téléversement du CV';

  @override
  String get coverMessageLabel => 'Message de motivation (facultatif)';

  @override
  String get coverMessageHint => 'Expliquez à l\'employeur pourquoi vous êtes le bon profil…';

  @override
  String get submitApplication => 'Envoyer la candidature';

  @override
  String get applicationSent => 'Candidature envoyée !';

  @override
  String applicationSentBody(String company, String title) {
    return '$company examinera votre candidature pour $title et vous contactera par e-mail.';
  }

  @override
  String get applyDone => 'Terminé';

  @override
  String get cvUploadPrompt => 'Téléversez votre CV';

  @override
  String get cvUploadHint => 'PDF, DOC ou DOCX · 5 Mo max.';

  @override
  String cvTapToChange(String size) {
    return '$size · Appuyez pour changer';
  }

  @override
  String get removeFile => 'Supprimer le fichier';

  @override
  String get cvMissing => 'Veuillez téléverser votre CV.';

  @override
  String get cvInvalidType => 'Veuillez choisir un fichier PDF, DOC ou DOCX.';

  @override
  String get cvTooLarge => 'Le fichier est trop volumineux (5 Mo max.).';

  @override
  String get cvUnreadable => 'Impossible de lire ce fichier. Veuillez en choisir un autre.';

  @override
  String get filePickerFailed => 'Impossible d\'ouvrir le sélecteur de fichiers.';

  @override
  String get applyNow => 'Postuler maintenant';

  @override
  String get appliedCheck => 'Candidature envoyée ✓';

  @override
  String get noLongerAccepting => 'N\'accepte plus de candidatures';

  @override
  String get aboutTheCompany => 'À propos de l\'entreprise';

  @override
  String get jobDescription => 'Description du poste';

  @override
  String get requiredSkills => 'Compétences requises';

  @override
  String get contactInformation => 'Coordonnées';

  @override
  String get couldNotOpenNotification => 'Impossible d\'ouvrir cette notification.';

  @override
  String get newApplicationNotice => 'Vous avez une nouvelle candidature.';

  @override
  String get applicationStatusNotice => 'Le statut de votre candidature a été mis à jour.';

  @override
  String get viewAction => 'Voir';
}
