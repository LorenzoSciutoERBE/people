// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get candidateAcceptedOfferRequired =>
      'Salva un\'offerta con stato Accettata prima di assumere questa persona. La sola decisione positiva non basta.';

  @override
  String get candidateOfferStageRequired =>
      'Sposta il candidato nella fase di offerta prima di confermare l\'assunzione.';

  @override
  String get candidateOfferMissing => 'Nessuna offerta salvata';

  @override
  String employmentRemindersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incontri di follow-up scaduti',
      one: '1 incontro di follow-up scaduto',
    );
    return '$_temp0';
  }

  @override
  String get employmentPlanTitle => 'Data di assunzione e incontri successivi';

  @override
  String get employmentHiringDate => 'Data di assunzione';

  @override
  String get employmentPlanDescription =>
      'Incontri suggeriti di 1 ora dalle 15:00 alle 16:00, dopo 1, 3, 6 e 12 mesi dall\'assunzione. Seleziona un incontro per modificarne la data o l\'ora di inizio.';

  @override
  String get employmentSaveExplanation =>
      'Salva la data di assunzione e gli incontri di follow-up per questa persona.';

  @override
  String get employmentHireExplanation =>
      'Conferma l\'assunzione per spostare il candidato in Persone assunte e salvare questi incontri. Servono un\'offerta accettata e una decisione positiva nella fase di offerta.';

  @override
  String get employmentExportOnSave =>
      'Esporta anche un file calendario (.ics)';

  @override
  String get employmentExportExplanation =>
      'Dopo il salvataggio, scegli dove salvare il file e importalo nel tuo calendario. Se annulli la finestra del file, le modifiche restano salvate in People.';

  @override
  String get employmentPlanSaved =>
      'Data di assunzione e incontri di follow-up salvati.';

  @override
  String get employmentHireSaved =>
      'Assunzione confermata. Trovi questa persona e i suoi incontri in Persone assunte.';

  @override
  String employmentMilestone(int months) {
    return 'Incontro dopo $months mesi';
  }

  @override
  String get employmentPlanSave => 'Salva piano degli incontri';

  @override
  String get employmentHireAndPlan => 'Conferma assunzione';

  @override
  String get employmentPlanEdit => 'Pianifica incontri successivi';

  @override
  String get employmentExportCalendar => 'Esporta calendario (.ics)';

  @override
  String get employmentCalendarSaved =>
      'File calendario salvato. Importalo nel tuo calendario per pianificare gli incontri e ricevere promemoria.';

  @override
  String get employmentCalendarExportFailed =>
      'Le modifiche sono salvate in People, ma non è stato possibile esportare il file calendario. Riprova con Esporta calendario da Persone assunte e scegli una cartella scrivibile.';

  @override
  String get employmentPlanInvalid =>
      'Ogni incontro deve essere nella data di assunzione o successivamente.';

  @override
  String get employmentMeetingCompleted => 'Completato';

  @override
  String get employmentUpcoming => 'Incontri imminenti e scaduti';

  @override
  String get employmentOverdue => 'Scaduto';

  @override
  String get employmentRemindersInfo =>
      'L\'app mostra un avviso per gli incontri scaduti ancora da completare. Il calendario esportato include promemoria 1 giorno e 15 minuti prima di ogni incontro.';

  @override
  String get hiredPeopleTitle => 'Persone assunte';

  @override
  String get hiredPeopleSubtitle =>
      'Conserva insieme lo storico della selezione e delle valutazioni successive.';

  @override
  String get hiredPeopleEmpty =>
      'Nessuna persona assunta. Le persone compaiono qui quando raggiungono una fase di assunzione.';

  @override
  String get hiredPeopleSearch => 'Cerca persone assunte';

  @override
  String get employeeReviewsTitle => 'Storico delle valutazioni';

  @override
  String get employeeReviewsEmpty =>
      'Nessuna valutazione successiva all\'assunzione. Aggiungi la prima per iniziare lo storico.';

  @override
  String get employeeReviewsHidden =>
      'Le valutazioni sono nascoste. Usa Mostra valutazioni nella barra superiore per visualizzarle.';

  @override
  String get employeeAddReview => 'Aggiungi valutazione';

  @override
  String get employeeEditReview => 'Modifica valutazione';

  @override
  String get employeeReviewTitle => 'Titolo della valutazione';

  @override
  String get employeeReviewer => 'Valutatore';

  @override
  String get employeeReviewDate => 'Data della valutazione';

  @override
  String get employeeReviewNotes => 'Discussione e feedback';

  @override
  String get employeeReviewGoals => 'Obiettivi e azioni successive';

  @override
  String get employeeReviewRequired =>
      'Completa titolo, valutatore e discussione prima di salvare.';

  @override
  String get employeeReviewSaved => 'Valutazione salvata.';

  @override
  String get employeeRecruitingHistory => 'Storico della selezione';

  @override
  String get appTitle => 'People';

  @override
  String get unsavedChangesTitle => 'Modifiche non salvate';

  @override
  String get unsavedChangesMessage =>
      'Le modifiche non sono state salvate. Vuoi eliminarle?';

  @override
  String get keepEditing => 'Continua a modificare';

  @override
  String get discardChanges => 'Elimina modifiche';

  @override
  String get candidateActions => 'Azioni candidato';

  @override
  String get candidateMoveToStage => 'Sposta in una fase';

  @override
  String get candidateMoveForwardBlocked =>
      'Registra un feedback positivo prima di avanzare.';

  @override
  String get candidateRejectBlocked =>
      'Registra un feedback negativo prima di scartare.';

  @override
  String get candidateHireBlocked =>
      'Per assumere servono la fase di offerta, un\'offerta accettata e una decisione positiva.';

  @override
  String get candidateTransitionBlocked =>
      'Passa alla fase attiva successiva oppure scegli un esito finale.';

  @override
  String get companyLogoLabel => 'Logo aziendale';

  @override
  String get minimizeWindow => 'Riduci a icona';

  @override
  String get maximizeWindow => 'Ingrandisci';

  @override
  String get restoreWindow => 'Ripristina';

  @override
  String get closeWindow => 'Chiudi finestra';

  @override
  String get windowActionFailed => 'Impossibile aggiornare la finestra.';

  @override
  String get languageTooltip => 'Lingua';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get authSignIn => 'Collega le API GitHub';

  @override
  String get authSignOut => 'Disconnetti';

  @override
  String authenticatedAs(String username) {
    return 'API GitHub collegate come: $username';
  }

  @override
  String get authUnknownError =>
      'Connessione alle API GitHub non riuscita. Riprova.';

  @override
  String get authMissingConfiguration =>
      'Le credenziali OAuth GitHub non sono presenti nella configurazione di build.';

  @override
  String get authUnsupportedPlatform =>
      'L\'accesso GitHub è disponibile solo su Windows.';

  @override
  String get authBrowserLaunchFailed =>
      'Impossibile aprire il browser di sistema.';

  @override
  String get authCallbackTimeout => 'Accesso a GitHub scaduto. Riprova.';

  @override
  String get authInvalidCallback =>
      'La risposta di autorizzazione non è valida. Riprova.';

  @override
  String get authDenied => 'L\'accesso alle API GitHub è stato negato.';

  @override
  String get authNetworkError =>
      'Un errore di rete ha interrotto la connessione alle API GitHub.';

  @override
  String get authServiceError =>
      'GitHub non ha completato la richiesta. Riprova più tardi.';

  @override
  String get authInvalidCredentials =>
      'L\'autorizzazione GitHub salvata non è valida. Ricollega l\'API.';

  @override
  String get scoutingFiltersTitle => 'Filtri scouting';

  @override
  String get scoutingKeywordLabel => 'Competenze o parole chiave';

  @override
  String get scoutingKeywordHint => 'Flutter, Rust, machine learning';

  @override
  String get scoutingLocationLabel => 'Località';

  @override
  String get scoutingLocationHint => 'Milano, Italia';

  @override
  String get scoutingMinimumRepositories => 'Repository pubblici minimi';

  @override
  String get scoutingMinimumFollowers => 'Follower minimi';

  @override
  String get scoutingStartButton => 'Avvia scouting';

  @override
  String get scoutingInProgress => 'Ricerca su GitHub in corso...';

  @override
  String get scoutingConnectFirst =>
      'Collega le API GitHub per iniziare lo scouting.';

  @override
  String get scoutingReadyPrompt =>
      'Scegli competenze o località, poi avvia lo scouting.';

  @override
  String get scoutingEmptyQuery =>
      'Inserisci una competenza o una località per cercare utenti GitHub.';

  @override
  String get scoutingAuthenticationRequired =>
      'Ricollega le API GitHub per continuare.';

  @override
  String get scoutingRateLimitExceeded =>
      'La ricerca GitHub è limitata. Attendi qualche istante e riprova.';

  @override
  String get scoutingRequestTimedOut =>
      'GitHub ha impiegato troppo tempo per rispondere. Controlla la connessione e riprova.';

  @override
  String get scoutingInvalidResponse =>
      'GitHub ha restituito una risposta imprevista. Riprova.';

  @override
  String get scoutingNetworkError =>
      'Controlla la connessione Internet e riprova.';

  @override
  String get scoutingServiceError =>
      'GitHub non ha completato la ricerca. Riprova più tardi.';

  @override
  String get scoutingNoResults => 'Nessun candidato corrisponde ai filtri.';

  @override
  String scoutingResultsOfTotal(int shown, int total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$shown di $totalString candidati';
  }

  @override
  String get scoutingLoadMoreFailed =>
      'Impossibile caricare altri candidati. Riprova.';

  @override
  String get scoutingClearFilters => 'Azzera filtri';

  @override
  String get scoutingKeywordHelper => 'Separa più competenze con una virgola.';

  @override
  String get scoutingNoBiography => 'Biografia non disponibile.';

  @override
  String get scoutingPublicActivity => 'pubblico';

  @override
  String get scoutingOpenProfile => 'Apri profilo';

  @override
  String get scoutingOpenProfileError =>
      'Impossibile aprire questo profilo GitHub.';

  @override
  String get scoutingLinkedIn => 'LinkedIn';

  @override
  String get scoutingOpenSocialLinkError =>
      'Impossibile aprire questo link social.';

  @override
  String get scoutingRequireLinkedIn => 'Solo profili con LinkedIn';

  @override
  String get scoutingLinkedInNeedsCriteria =>
      'Imposta un altro filtro per avviare la ricerca.';

  @override
  String scoutingLinkedInMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profili con LinkedIn trovati',
      one: '1 profilo con LinkedIn trovato',
      zero: 'Nessun profilo con LinkedIn trovato finora',
    );
    return '$_temp0';
  }

  @override
  String get scoutingLoadMore => 'Carica altri';

  @override
  String get scoutingRetry => 'Riprova';

  @override
  String get candidateBoardTitle => 'Pipeline di selezione';

  @override
  String get candidatesShowHired => 'Visualizza assunti';

  @override
  String get candidatesShowRejected => 'Visualizza rigettati';

  @override
  String get candidateAdd => 'Aggiungi candidato';

  @override
  String get candidateEdit => 'Modifica candidato';

  @override
  String get candidateDelete => 'Elimina candidato';

  @override
  String get candidateDeleteConfirm =>
      'Eliminare il candidato e il CV cifrato?';

  @override
  String get candidateEmpty =>
      'Nessun candidato. Aggiungine uno o importalo dalla ricerca.';

  @override
  String get candidateSave => 'Salva candidato';

  @override
  String get candidateCancel => 'Annulla';

  @override
  String get candidateFirstName => 'Nome';

  @override
  String get candidateLastName => 'Cognome';

  @override
  String get candidateNameRequired => 'Inserisci almeno il nome.';

  @override
  String get candidateEmail => 'Email';

  @override
  String get candidatePhone => 'Telefono';

  @override
  String get candidateLocation => 'Località';

  @override
  String get candidateHeadline => 'Profilo professionale';

  @override
  String get candidateSkills => 'Competenze (separate da virgole)';

  @override
  String get candidateExperience => 'Anni di esperienza';

  @override
  String get candidateExperienceInvalid =>
      'Inserisci un numero intero di anni, uguale o superiore a zero.';

  @override
  String get candidateSource => 'Canale di provenienza';

  @override
  String get candidateStage => 'Fase del processo';

  @override
  String get candidateGithubUrl => 'Profilo GitHub';

  @override
  String get candidateLinkedinUrl => 'Profilo LinkedIn';

  @override
  String get candidateResume => 'CV';

  @override
  String get candidateImportResume => 'Importa CV';

  @override
  String get candidateReplaceResume => 'Sostituisci CV';

  @override
  String get candidateResumeEncrypted => 'Salvato localmente con cifratura';

  @override
  String get candidateOcrRunning => 'Lettura offline del CV in corso...';

  @override
  String get candidateOcrApplied =>
      'Testo estratto. Verifica i dati suggeriti prima di salvare.';

  @override
  String get candidateOcrTextPreview => 'Verifica il testo estratto';

  @override
  String get candidateOcrNoContacts =>
      'Il testo è stato estratto, ma non sono stati riconosciuti dati di contatto. Verifica il testo estratto e inserisci i dati manualmente.';

  @override
  String get candidateOcrNoText =>
      'Nessun testo estratto. Controlla le lingue OCR di Windows.';

  @override
  String get candidateOcrError =>
      'Lettura offline non riuscita. Verifica che Windows abbia una lingua OCR installata.';

  @override
  String get candidateResumeUnsupported =>
      'Scegli un file PDF, PNG o JPEG fino a 15 MB.';

  @override
  String get candidateFeedback => 'Colloquio e feedback';

  @override
  String get candidateFeedbackRequired => 'Feedback obbligatorio';

  @override
  String get candidateFeedbackMissing => 'In attesa di decisione';

  @override
  String get candidateFeedbackPositive => 'Positivo';

  @override
  String get candidateFeedbackNegative => 'Negativo';

  @override
  String get candidateOverallDecision => 'Giudizio complessivo';

  @override
  String get candidateRatings => 'Valutazioni';

  @override
  String get candidateAverageRating => 'Voto medio';

  @override
  String get candidateRatingNotRated => 'Da valutare';

  @override
  String candidateRatingScore(String score) {
    return '$score / 5';
  }

  @override
  String candidateRatedCriteria(int rated, int total) {
    return '$rated criteri valutati su $total';
  }

  @override
  String get ratingTechnicalSkills => 'Competenze tecniche';

  @override
  String get ratingProblemSolving => 'Problem solving';

  @override
  String get ratingCommunication => 'Comunicazione';

  @override
  String get ratingTeamFit => 'Affinità col team';

  @override
  String get ratingMotivation => 'Motivazione';

  @override
  String get recruitingNavToggle => 'Espandi o compatta il menu';

  @override
  String get candidateProfileSaved => 'Anagrafica candidato salvata';

  @override
  String get candidateFeedbackSave => 'Salva feedback';

  @override
  String get candidateFeedbackDate => 'Data del colloquio';

  @override
  String get candidateFeedbackNotes => 'Note del colloquio';

  @override
  String get candidateFeedbackHistory => 'Attività di selezione';

  @override
  String get candidateFeedbackNone => 'Nessuna nota di colloquio.';

  @override
  String get candidateFeedbackSaved => 'Feedback salvato';

  @override
  String get candidateOffer => 'Offerta / precontratto';

  @override
  String get candidateOfferPosition => 'Posizione';

  @override
  String get candidateOfferSalary => 'Retribuzione';

  @override
  String get candidateOfferCurrency => 'Valuta';

  @override
  String get candidateOfferContractType => 'Tipo di contratto';

  @override
  String get candidateOfferStartDate => 'Data di inizio proposta';

  @override
  String get candidateOfferNotes => 'Note sull\'offerta';

  @override
  String get candidateOfferStatus => 'Stato dell\'offerta';

  @override
  String get candidateOfferDraft => 'Bozza';

  @override
  String get candidateOfferSent => 'Inviata';

  @override
  String get candidateOfferAccepted => 'Accettata';

  @override
  String get candidateOfferDeclined => 'Rifiutata';

  @override
  String get candidateOfferSave => 'Salva offerta';

  @override
  String get candidateSourcesTitle => 'Canali di provenienza';

  @override
  String get candidateRolesTitle => 'Ruoli di selezione';

  @override
  String get candidateRolesEmpty =>
      'Aggiungi i ruoli per cui hai aperto una ricerca.';

  @override
  String get candidateRoleAdd => 'Aggiungi ruolo';

  @override
  String get candidateRoleName => 'Nome del ruolo';

  @override
  String get candidateRoleOpen => 'Aperto';

  @override
  String get candidateRoleClosed => 'Chiuso';

  @override
  String get candidateRoleLabel => 'Ruolo di selezione';

  @override
  String get candidateRoleUnassigned => 'Nessun ruolo assegnato';

  @override
  String get candidateRoleFilterLabel => 'Filtra per ruolo';

  @override
  String get candidateRoleAll => 'Tutti i ruoli';

  @override
  String candidateRoleClosedLabel(String role) {
    return '$role (chiuso)';
  }

  @override
  String get candidateRolesInvalid =>
      'Inserisci un nome diverso per ogni ruolo.';

  @override
  String get candidateRoleInUse =>
      'Chiudi i ruoli con candidati assegnati per conservarne lo storico.';

  @override
  String get candidateRoleUnavailable =>
      'Seleziona un ruolo aperto oppure rimuovi l’assegnazione.';

  @override
  String get candidateOtherDetails => 'Altri dettagli anagrafici';

  @override
  String get candidateHireAction => 'Assumi';

  @override
  String get candidateRejectAction => 'Rigetta';

  @override
  String candidateRejectConfirm(String candidate) {
    return 'Vuoi registrare il rigetto di $candidate e chiudere la selezione?';
  }

  @override
  String get candidateStagesTitle => 'Fasi di selezione';

  @override
  String get candidateSourceAdd => 'Aggiungi canale';

  @override
  String get candidateAddFromScouting => 'Aggiungi alla pipeline';

  @override
  String get candidateAlreadyTracked =>
      'Questo profilo GitHub è già nella pipeline.';

  @override
  String get recruitingNavPipeline => 'Pipeline';

  @override
  String get recruitingNavCandidates => 'Candidati';

  @override
  String get recruitingNavSection => 'Selezione';

  @override
  String get candidatesListTitle => 'Tutti i candidati';

  @override
  String get candidatesSearchHint =>
      'Cerca per nome, competenza, località o email';

  @override
  String get candidatesFilterStage => 'Fase';

  @override
  String get candidatesFilterSource => 'Fonte';

  @override
  String get candidatesFilterFeedback => 'Feedback';

  @override
  String get candidatesAllStages => 'Tutte le fasi';

  @override
  String get candidatesAllSources => 'Tutte le fonti';

  @override
  String get candidatesFeedbackAny => 'Qualsiasi feedback';

  @override
  String get candidatesFeedbackMissingOption => 'Feedback mancante';

  @override
  String get candidatesWithResume => 'Con CV';

  @override
  String get candidatesSortLabel => 'Ordina per';

  @override
  String get candidatesSortRecent => 'Aggiornati di recente';

  @override
  String get candidatesSortName => 'Nome';

  @override
  String get candidatesSortStage => 'Fase della pipeline';

  @override
  String get candidatesClearFilters => 'Azzera filtri';

  @override
  String get candidatesNoResults => 'Nessun candidato corrisponde ai filtri.';

  @override
  String candidatesCount(int shown, int total) {
    return '$shown di $total candidati';
  }

  @override
  String candidatesUpdatedOn(String date) {
    return 'Aggiornato il $date';
  }

  @override
  String get candidateStatPending => 'Feedback al candidato da comunicare';

  @override
  String get candidateStatTotal => 'Totale';

  @override
  String get recruitingNavSearch => 'Ricerca GitHub';

  @override
  String get recruitingNavFavorites => 'Preferiti';

  @override
  String get recruitingNavSettings => 'Impostazioni';

  @override
  String get recruitingFavoritesTitle => 'Profili GitHub salvati';

  @override
  String get recruitingFavoritesEmpty =>
      'Ancora nessun preferito. Salva i profili dalla ricerca GitHub per ritrovarli.';

  @override
  String get recruitingSaveFavorite => 'Salva nei preferiti';

  @override
  String get recruitingRemoveFavorite => 'Rimuovi dai preferiti';

  @override
  String get recruitingFavoriteSaved => 'Profilo aggiunto ai preferiti.';

  @override
  String get candidateSettingName => 'Nome';

  @override
  String get candidateSettingSave => 'Salva impostazioni';

  @override
  String get candidateDefaultNew => 'Revisione CV';

  @override
  String get candidateDefaultScreening => 'Colloquio conoscitivo';

  @override
  String get candidateDefaultTechnical => 'Colloquio tecnico';

  @override
  String get candidateDefaultFinal => 'Colloquio con la Germania';

  @override
  String get candidateDefaultOffer => 'Offerta';

  @override
  String get candidateDefaultHired => 'Assunto';

  @override
  String get candidateDefaultRejected => 'Rifiutato';

  @override
  String get candidateDefaultGrafton => 'Grafton';

  @override
  String get candidateDefaultPoli => 'Poli';

  @override
  String get candidateDefaultGithub => 'GitHub';

  @override
  String get candidateDefaultOther => 'Altro';

  @override
  String get candidateOpenResume => 'Apri CV';

  @override
  String get candidateOpenGithub => 'Apri il profilo GitHub nel browser';

  @override
  String get candidateOpenLinkedin => 'Apri il profilo LinkedIn nel browser';

  @override
  String get candidateProfileLinkError =>
      'Controlla l’indirizzo del profilo e riprova.';

  @override
  String get candidateActionFailed =>
      'Impossibile salvare la modifica. Verifica i dati e riprova.';

  @override
  String get recruitingHideEvaluations => 'Nascondi giudizi';

  @override
  String get recruitingShowEvaluations => 'Mostra giudizi';

  @override
  String get candidatePersonalDetails => 'Dati anagrafici';

  @override
  String get candidateHiringProcess => 'Processo di selezione';

  @override
  String get candidateStageEvaluation => 'Valutazione fase';

  @override
  String get candidateStageEvaluationsTitle =>
      'Valutazioni di fase e screening';

  @override
  String get candidateInterviewStep => 'Colloquio';

  @override
  String get candidateEvaluationDate => 'Data valutazione';

  @override
  String get candidateEvaluationNotes => 'Note di valutazione';

  @override
  String get candidateCurrentStageAction => 'Fase attuale';

  @override
  String get candidateFeedbackSentToCandidate =>
      'Feedback comunicato al candidato';

  @override
  String candidateAdvanceStage(String stage) {
    return 'Avanza a $stage';
  }

  @override
  String get candidateInterviewTimeOptional =>
      'Aggiungi orario del colloquio (facoltativo)';

  @override
  String pipelineViewStep(String stage) {
    return 'Apri $stage';
  }

  @override
  String get pipelineCommunicationRequired =>
      'Comunica il feedback al candidato e segna la comunicazione prima di continuare.';

  @override
  String get pipelineFeedbackPending => 'Feedback al candidato da comunicare';

  @override
  String get pipelineFeedbackShared => 'Feedback comunicato al candidato';

  @override
  String get pipelineReviewCv => 'Rivedi il CV';

  @override
  String get pipelineAwaitingFeedback => 'Aggiungi feedback';

  @override
  String get pipelineReady => 'Pronto per il prossimo step';

  @override
  String get pipelineEditFeedback => 'Modifica colloquio e feedback';

  @override
  String get pipelineCurrentStep => 'FASE ATTUALE';

  @override
  String get pipelineOutcome => 'ESITO';

  @override
  String get pipelineOutcomeOptions => 'Assunto o rifiutato';

  @override
  String pipelineStartDate(String date) {
    return 'Inizio: $date';
  }

  @override
  String get pipelineCompletedSteps => 'Fasi precedenti';

  @override
  String get candidateCvNotes => 'Note revisione CV';

  @override
  String get candidateCvNotesOptional => 'Note revisione CV (facoltative)';

  @override
  String get candidateCvNotesEmpty => 'Nessuna nota sulla revisione del CV.';

  @override
  String get candidateCvNotesSave => 'Salva note CV';

  @override
  String get pipelineInterviewDescription =>
      'Salva note ed esito. Se ti servono, puoi aggiungere la data del colloquio e l’autore del feedback.';

  @override
  String get pipelineOfferDescription =>
      'Prepara e invia la proposta, poi registra la risposta del candidato. L’accettazione conclude il processo di selezione.';
}
