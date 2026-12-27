// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'ILCKL Admin';

  @override
  String get navEvents => 'Acara';

  @override
  String get navScan => 'Imbas';

  @override
  String get navMembers => 'Ahli';

  @override
  String get navSettings => 'Tetapan';

  @override
  String get retry => 'Cuba Semula';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get close => 'Tutup';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin ke papan keratan';

  @override
  String get clear => 'Kosongkan';

  @override
  String get search => 'Cari';

  @override
  String get loading => 'Memuatkan…';

  @override
  String get optional => 'Pilihan';

  @override
  String get required => 'Wajib';

  @override
  String offlineBanner(String time) {
    return 'Mod luar talian — memaparkan data cache dari $time MYT';
  }

  @override
  String get setupTitle => 'Tetapan Sambungan';

  @override
  String get setupSubtitle =>
      'Sambungkan peranti ini ke DET Event menggunakan kunci API meja boleh dibatalkan (detevt_*) atau imbas kod QR Tetapan.';

  @override
  String get setupPresetLabel => 'Persekitaran';

  @override
  String get presetProduction => 'Produksi';

  @override
  String get presetLocalIos => 'Tempatan (iOS)';

  @override
  String get presetLocalAndroid => 'Tempatan (Android)';

  @override
  String get presetCustom => 'Tersuai';

  @override
  String get baseUrlLabel => 'URL Asas DET Event';

  @override
  String get baseUrlHint => 'https://events.ilckl.org.my';

  @override
  String get apiKeyLabel => 'Kunci API Pengimbas (detevt_*)';

  @override
  String get apiKeyHint => 'detevt_...';

  @override
  String get pasteKey => 'Tampal';

  @override
  String get scanSetupQr => 'Imbas QR Tetapan';

  @override
  String get scanSetupQrHint =>
      'Halakan kamera ke kod QR Tetapan (JSON, parameter URI, atau kunci detevt_*).';

  @override
  String get setupQrInvalid =>
      'Kod QR Tetapan tidak sah atau URL tidak selamat.';

  @override
  String get verifyAndConnect => 'Sahkan & Sambung';

  @override
  String get skipToPublicEvents => 'Langkau ke Acara Awam';

  @override
  String get openIlcklLogin => 'Buka Log Masuk Keahlian ILCKL';

  @override
  String get httpsRequiredError =>
      'Binaan produksi memerlukan HTTPS untuk URL selain localhost.';

  @override
  String connectionSuccess(int count) {
    return 'Berjaya disambung! $count acara ditemui.';
  }

  @override
  String get eventsTitle => 'Acara DET';

  @override
  String get eventDayBannerTitle => 'Hari Acara Aktif';

  @override
  String get openScanner => 'Buka Pengimbas';

  @override
  String get noEventsTitle => 'Tiada acara tersedia';

  @override
  String get noEventsSubtitle =>
      'Tarik untuk muat semula atau semak sambungan pelayan DET Event anda.';

  @override
  String get phaseBefore => 'Akan Datang';

  @override
  String get phaseDuring => 'Hari Acara';

  @override
  String get phaseAfter => 'Tamat';

  @override
  String get preRegOpen => 'Pra-daftar Dibuka';

  @override
  String get walkInOpen => 'Walk-in Dibuka';

  @override
  String get tabRoster => 'Senarai';

  @override
  String get tabStats => 'Statistik';

  @override
  String get tabAudit => 'Log Audit';

  @override
  String get scopeLockedTitle => 'Skop tambahan diperlukan';

  @override
  String get scopeLockedStats =>
      'Kunci API ini tidak mempunyai skop stats:read atau peranan admin.';

  @override
  String get scopeLockedAudit =>
      'Kunci API ini tidak mempunyai skop audit:read atau peranan admin.';

  @override
  String get noAuditLogs => 'Tiada log audit ditemui.';

  @override
  String get kpiTotal => 'Jumlah';

  @override
  String get kpiCheckedIn => 'Daftar Masuk';

  @override
  String get kpiPending => 'Menunggu';

  @override
  String get kpiPreReg => 'Pra-daftar';

  @override
  String get kpiWalkIn => 'Walk-in';

  @override
  String get filterAll => 'Semua';

  @override
  String get filterCheckedIn => 'Daftar Masuk';

  @override
  String get filterRegistered => 'Menunggu';

  @override
  String get filterPreReg => 'Pra-daftar';

  @override
  String get filterWalkIn => 'Walk-in';

  @override
  String get groupUnassigned => 'Belum Ditetapkan';

  @override
  String get rosterSearchHint =>
      'Cari nama, e-mel, organisasi, atau PAR-XXXXXX';

  @override
  String get rosterEmpty => 'Tiada peserta sepadan dengan penapis.';

  @override
  String get rosterNeedsAuthTitle => 'Sambungkan Kunci Pengimbas';

  @override
  String get rosterNeedsAuthSubtitle =>
      'Senarai peserta memerlukan kunci API detevt_* dengan skop registrations:read.';

  @override
  String get accommodationAlert => 'Keperluan Khas';

  @override
  String get dietaryAlert => 'Pemakanan';

  @override
  String get checkIn => 'Daftar Masuk';

  @override
  String get undoCheckIn => 'Batal Daftar Masuk';

  @override
  String get deskNoteLabel => 'Nota Meja';

  @override
  String get deskNoteHint => 'Nota pilihan (maks 300 aksara)';

  @override
  String get groupLabel => 'Kumpulan';

  @override
  String get groupNone => 'Tiada';

  @override
  String get savedSuccessfully => 'Perubahan disimpan.';

  @override
  String get walkInTitle => 'Walk-in Pantas';

  @override
  String get walkInAction => 'Walk-in';

  @override
  String get fullNameLabel => 'Nama Penuh';

  @override
  String get emailLabel => 'E-mel';

  @override
  String get phoneLabel => 'Nombor Telefon';

  @override
  String get organizationLabel => 'Organisasi';

  @override
  String get roleTitleLabel => 'Jawatan / Peranan';

  @override
  String get accessibilityNeedsLabel => 'Keperluan Aksesibiliti';

  @override
  String get dietaryRequirementsLabel => 'Keperluan Pemakanan';

  @override
  String get checkInNowLabel => 'Daftar masuk serta-merta';

  @override
  String get submitWalkIn => 'Daftar Walk-in';

  @override
  String get walkInSuccessTitle => 'Walk-in Berjaya Didaftarkan';

  @override
  String get registerAnother => 'Daftar Lagi';

  @override
  String get scannerTitle => 'Pengimbas QR Daftar Masuk';

  @override
  String get selectEvent => 'Pilih Acara';

  @override
  String get noEventSelected => 'Pilih acara sebelum mengimbas tiket.';

  @override
  String get manualCodeHint => 'Masukkan PAR-XXXXXX';

  @override
  String get verifyCode => 'Daftar Masuk';

  @override
  String get torchTooltip => 'Tukar lampu suluh';

  @override
  String get switchCameraTooltip => 'Tukar kamera';

  @override
  String get cameraUnavailableTitle => 'Kamera tidak tersedia';

  @override
  String get cameraUnavailableSubtitle =>
      'Benarkan akses kamera di tetapan sistem atau gunakan input manual / pengimbas kod bar di bawah.';

  @override
  String get scanSuccessTitle => 'Berjaya Daftar Masuk';

  @override
  String get scanDuplicateTitle => 'Sudah Daftar Masuk';

  @override
  String get scanErrorTitle => 'Imbasan Gagal';

  @override
  String checkedInAt(String time) {
    return 'Daftar masuk pada $time';
  }

  @override
  String get scanNext => 'Imbas Seterusnya';

  @override
  String get methodQr => 'QR HMAC';

  @override
  String get methodManual => 'Kod Manual';

  @override
  String get wedgeModeLabel => 'Mod Wedge Berterusan';

  @override
  String get wedgeModeSubtitle =>
      'Fokus semula input manual secara automatik untuk pengimbas Bluetooth/USB.';

  @override
  String get membersTitle => 'Keahlian ILCKL';

  @override
  String get tabMyAccount => 'Akaun Saya';

  @override
  String get tabCatalog => 'Katalog & Mohon';

  @override
  String get tabMemberAdmin => 'Admin Ahli';

  @override
  String get ilcklSignInTitle => 'Log Masuk ILCKL';

  @override
  String get ilcklSignInSubtitle => 'Gunakan akaun ahli ILCKL (Supabase) anda.';

  @override
  String get passwordLabel => 'Kata Laluan';

  @override
  String get signIn => 'Log Masuk';

  @override
  String get signOut => 'Log Keluar';

  @override
  String get sessionExpiredMessage =>
      'Sesi ILCKL anda telah tamat. Sila log masuk semula.';

  @override
  String get pendingApprovalBanner =>
      'Permohonan keahlian anda sedang menunggu kelulusan admin.';

  @override
  String get noLinkedMemberTitle => 'Tiada profil ahli dipautkan';

  @override
  String get noLinkedMemberSubtitle =>
      'Hantar permohonan di bawah untuk memautkan rekod keahlian ke akaun ini.';

  @override
  String get digitalCardTitle => 'Kad Keahlian Digital';

  @override
  String get viewDigitalCard => 'Lihat Kad Digital';

  @override
  String get cardUnavailable =>
      'Kad keahlian digital hanya tersedia untuk keahlian Aktif atau Tamat Tempoh.';

  @override
  String get editProfile => 'Sunting Profil';

  @override
  String get membershipNoLabel => 'No. Keahlian';

  @override
  String get icNumberLabel => 'No. KP';

  @override
  String get addressLabel => 'Alamat';

  @override
  String get okuCategoryLabel => 'Kategori OKU';

  @override
  String get membershipTypeLabel => 'Jenis Keahlian';

  @override
  String get titleLabel => 'Gelaran (cth. Encik / Puan)';

  @override
  String get genderLabel => 'Jantina';

  @override
  String get genderMale => 'Lelaki';

  @override
  String get genderFemale => 'Perempuan';

  @override
  String get nationalityLabel => 'Warganegara';

  @override
  String get dobLabel => 'Tarikh Lahir (YYYY-MM-DD)';

  @override
  String get expiryDateLabel => 'Tarikh Tamat Tempoh';

  @override
  String get registrationDateLabel => 'Tarikh Daftar';

  @override
  String get applyMembershipTitle => 'Permohonan Keahlian Baharu';

  @override
  String get submitApplication => 'Hantar Permohonan';

  @override
  String get applicationSubmitted =>
      'Permohonan dihantar dan menunggu kelulusan.';

  @override
  String get pendingBadge => 'Menunggu API';

  @override
  String get memberAdminPendingTitle => 'API Admin Menunggu Pelancaran Pelayan';

  @override
  String get memberAdminPendingSubtitle =>
      'API ilckl-admin yang didokumentasikan kini hanya menyokong titik hujung layan diri ahli. Direktori ahli, kelulusan, dan pengurusan status akan disambungkan sebaik sahaja /api/v1/admin/* dilancarkan.';

  @override
  String get memberAdminDebugNotice =>
      'PRATONTON NYAHPIJAT — Memaparkan rekod ahli simulasi. Binaan produksi tidak menggunakan data palsu.';

  @override
  String get approve => 'Lulus';

  @override
  String get reject => 'Tolak';

  @override
  String get okuPhysical => 'Fizikal';

  @override
  String get okuVision => 'Penglihatan';

  @override
  String get okuHearing => 'Pendengaran';

  @override
  String get okuLearning => 'Pembelajaran';

  @override
  String get okuMental => 'Mental';

  @override
  String get okuSpeech => 'Pertuturan';

  @override
  String get okuMultiple => 'Pelbagai';

  @override
  String get statusPending => 'Menunggu';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusExpired => 'Tamat Tempoh';

  @override
  String get statusRejected => 'Ditolak';

  @override
  String get statusDeactivated => 'Dinyahaktifkan';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get settingsDetSection => 'Sambungan DET Event';

  @override
  String get settingsIlcklSection => 'Pelayan Keahlian ILCKL';

  @override
  String get settingsPreferencesSection => 'Keutamaan';

  @override
  String get settingsOfflineSection => 'Cache Luar Talian';

  @override
  String get settingsDeveloperSection => 'Pembangun (Nyahpijat Sahaja)';

  @override
  String get settingsAboutSection => 'Perihal';

  @override
  String get reconfigureScannerKey => 'Tetapkan / Ganti Kunci API';

  @override
  String get disconnectScannerKey => 'Putuskan Kunci Pengimbas';

  @override
  String get disconnectConfirmTitle => 'Putuskan kunci pengimbas?';

  @override
  String get disconnectConfirmBody =>
      'Ini memadam kunci API detevt_* yang disimpan daripada storan selamat peranti.';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get languageSystem => 'Lalai Sistem';

  @override
  String get languageEn => 'English';

  @override
  String get languageMs => 'Bahasa Melayu';

  @override
  String get themeLabel => 'Paparan';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Cerah';

  @override
  String get themeDark => 'Gelap';

  @override
  String get soundFeedbackLabel => 'Bunyi Imbasan';

  @override
  String get hapticFeedbackLabel => 'Getaran Haptik';

  @override
  String get clearCache => 'Kosongkan Data Cache';

  @override
  String get cacheCleared => 'Cache luar talian dikosongkan.';

  @override
  String lastCachedLabel(String time) {
    return 'Cache terakhir: $time';
  }

  @override
  String get noCachedData => 'Belum ada data cache.';

  @override
  String get debugMockToggleLabel => 'Pratonton Admin Ahli dengan data palsu';

  @override
  String get debugMockToggleSubtitle =>
      'Tersedia dalam binaan nyahpijat sahaja.';

  @override
  String get accessibilitySummary =>
      'Menyokong saiz teks dinamik sistem, kontras tinggi WCAG AA, sasaran sentuhan 48dp, dan pengumuman TalkBack / VoiceOver.';

  @override
  String get authTabClerk => 'Log Masuk Clerk';

  @override
  String get authTabApiKey => 'Kunci API Meja';

  @override
  String get clerkSignInSubtitle =>
      'Log masuk dengan e-mel staf atau admin anda menggunakan kod pengesahan sekali guna (tiada kata laluan diperlukan).';

  @override
  String get sendCode => 'Hantar Kod';

  @override
  String get resendCode => 'Hantar Semula Kod';

  @override
  String get otpCodeLabel => 'Kod Pengesahan';

  @override
  String get otpCodeHint => 'Kod 6 digit dihantar ke e-mel anda';

  @override
  String otpCodeSent(String email) {
    return 'Kod pengesahan dihantar ke $email.';
  }

  @override
  String get verifyAndSignIn => 'Sahkan & Log Masuk';

  @override
  String get changeEmail => 'Tukar e-mel';

  @override
  String get clerkKeyLabel => 'Kunci Awam Clerk (Publishable Key)';

  @override
  String get clerkTestKeyBadge => 'KUNCI UJIAN';

  @override
  String get clerkLiveKeyBadge => 'KUNCI PRODUKSI';

  @override
  String get clerkServerSettings => 'Pelayan & Kunci Clerk';

  @override
  String get roleRequiredTitle => 'Peranan Staf atau Admin Diperlukan';

  @override
  String roleRequiredSubtitle(String email, String role) {
    return 'Log masuk sebagai $email (peranan: $role). Minta pentadbir ILCKL memberikan peranan staff atau admin dalam DET Event.';
  }

  @override
  String get adminRoleRequiredStats =>
      'Statistik acara memerlukan peranan admin dalam DET Event (atau kunci stats:read).';

  @override
  String get adminRoleRequiredAudit =>
      'Log audit memerlukan peranan admin dalam DET Event (atau kunci audit:read).';

  @override
  String clerkConnectedLabel(String email, String role) {
    return 'Clerk · $email ($role)';
  }

  @override
  String get authNotConfiguredTitle => 'Log Masuk untuk Akses';

  @override
  String get authTabSupabase => 'Log Masuk ILCKL';

  @override
  String get supabaseSignInSubtitle =>
      'Log masuk sekali dengan akaun ILCKL anda untuk membuka Acara dan Keahlian.';

  @override
  String get supabaseUuidLabel => 'UUID Pengguna Supabase';

  @override
  String get copyUuidHint =>
      'Kongsi UUID ini dengan admin untuk memautkan peranan anda dalam DET Event → Admin Users.';

  @override
  String get recheckAccess => 'Semak Semula Akses';

  @override
  String get recheckCacheHint =>
      'Perubahan peranan mengambil masa sehingga 60 saat untuk disegerakkan.';

  @override
  String get continueToMembers => 'Teruskan ke Keahlian Saya';

  @override
  String get emailUnconfirmedTitle => 'Pengesahan E-mel Diperlukan';

  @override
  String get emailUnconfirmedSubtitle =>
      'Sahkan alamat e-mel anda dalam Supabase sebelum menggunakan alat daftar masuk DET Event. Anda masih boleh menggunakan tab Ahli.';

  @override
  String get verificationFailedTitle => 'Gagal Mengesahkan Akses Acara';

  @override
  String get switchSignInMethod => 'Tukar Kaedah Log Masuk';

  @override
  String supabaseConnectedLabel(String email, String role) {
    return 'Supabase · $email ($role)';
  }

  @override
  String get signOutIlcklNote =>
      'Turut log keluar daripada DET Event jika log masuk Supabase aktif.';

  @override
  String get roleMember => 'ahli';

  @override
  String get roleParticipant => 'peserta';

  @override
  String get roleSourceSync => 'Disegerakkan dari ILCKL';

  @override
  String get roleSourceLocal => 'Gantian tempatan';

  @override
  String get roleSourceEnv => 'Admin env';

  @override
  String get myTicketsTitle => 'Tiket Acara Saya';

  @override
  String get viewMyTickets => 'Lihat Tiket Acara Saya';

  @override
  String get noTicketsTitle => 'Tiada tiket acara ditemui';

  @override
  String get noTicketsSubtitle =>
      'Tiket yang didaftarkan bawah e-mel anda akan dipaparkan di sini bersama kod QR.';

  @override
  String get expandQr => 'Besarkan QR';

  @override
  String get ticketQrNote =>
      'Tunjukkan kod QR atau kod manual ini di meja pendaftaran.';

  @override
  String get ticketCodeLabel => 'Kod Tiket';

  @override
  String get detEventAuthSection => 'Log Masuk DET Event';

  @override
  String get notSignedIn => 'Belum log masuk';
}
