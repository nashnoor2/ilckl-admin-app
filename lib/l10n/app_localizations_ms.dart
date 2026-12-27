// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'ILCKL Scanner';

  @override
  String get navScan => 'Imbas';

  @override
  String get navCheckIns => 'Daftar Masuk';

  @override
  String get navSettings => 'Tetapan';

  @override
  String get signInTitle => 'Log Masuk';

  @override
  String get authTabSupabase => 'Log Masuk ILCKL';

  @override
  String get authTabClerk => 'Log Masuk Clerk';

  @override
  String get supabaseSignInSubtitle =>
      'Log masuk dengan akaun staf atau admin ILCKL anda untuk menggunakan pengimbas daftar masuk.';

  @override
  String get clerkSignInSubtitle =>
      'Log masuk dengan e-mel staf atau admin anda menggunakan kod pengesahan sekali guna.';

  @override
  String get emailLabel => 'E-mel';

  @override
  String get passwordLabel => 'Kata Laluan';

  @override
  String get signIn => 'Log Masuk';

  @override
  String get signOut => 'Log Keluar';

  @override
  String get required => 'Wajib';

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
  String get recheckAccess => 'Semak Semula Akses';

  @override
  String get recheckCacheHint =>
      'Perubahan peranan mengambil masa sehingga 60 saat untuk disegerakkan.';

  @override
  String get switchAccount => 'Tukar Akaun';

  @override
  String get roleRequiredTitle => 'Peranan Staf atau Admin Diperlukan';

  @override
  String roleRequiredSubtitle(String email, String role) {
    return 'Log masuk sebagai $email (peranan: $role). Minta pentadbir ILCKL memberikan akses pengimbas.';
  }

  @override
  String get roleMember => 'ahli';

  @override
  String get roleParticipant => 'peserta';

  @override
  String get emailUnconfirmedTitle => 'Pengesahan E-mel Diperlukan';

  @override
  String get emailUnconfirmedSubtitle =>
      'Sahkan alamat e-mel anda sebelum menggunakan pengimbas daftar masuk.';

  @override
  String get verificationFailedTitle => 'Gagal Mengesahkan Akses';

  @override
  String get noEventsTitle => 'Tiada acara tersedia';

  @override
  String get retry => 'Cuba Semula';

  @override
  String get clear => 'Kosongkan';

  @override
  String get save => 'Simpan';

  @override
  String get close => 'Tutup';

  @override
  String offlineBanner(String time) {
    return 'Mod luar talian — memaparkan data cache dari $time MYT';
  }

  @override
  String checkedInCountSummary(int checkedIn, int total) {
    return '$checkedIn / $total telah daftar masuk';
  }

  @override
  String get searchHint => 'Cari nama, e-mel, organisasi, atau PAR-XXXXXX';

  @override
  String get groupUnassigned => 'Belum Ditetapkan';

  @override
  String get noCheckInsTitle => 'Belum ada peserta daftar masuk';

  @override
  String get noCheckInsSubtitle =>
      'Senarai peserta yang telah diimbas untuk acara ini akan dipaparkan di sini.';

  @override
  String get loadMore => 'Muat Lagi';

  @override
  String get accommodationAlert => 'Keperluan Khas';

  @override
  String get dietaryAlert => 'Pemakanan';

  @override
  String get scannerTitle => 'Pengimbas QR Daftar Masuk';

  @override
  String get cameraUnavailableTitle => 'Kamera tidak tersedia';

  @override
  String get cameraUnavailableSubtitle =>
      'Benarkan akses kamera di tetapan sistem atau gunakan input manual / pengimbas kod bar di bawah.';

  @override
  String get manualCodeHint => 'Masukkan PAR-XXXXXX';

  @override
  String get verifyCode => 'Daftar Masuk';

  @override
  String get torchTooltip => 'Tukar lampu suluh';

  @override
  String get switchCameraTooltip => 'Tukar kamera';

  @override
  String get scanSuccessTitle => 'Berjaya Daftar Masuk';

  @override
  String get scanDuplicateTitle => 'Sudah Daftar Masuk';

  @override
  String get scanErrorTitle => 'Imbasan Gagal';

  @override
  String selectedEventLabel(String title) {
    return 'Acara dipilih: $title';
  }

  @override
  String checkedInAt(String time) {
    return 'Daftar masuk pada $time';
  }

  @override
  String get methodQr => 'QR HMAC';

  @override
  String get methodManual => 'Kod Manual';

  @override
  String get groupLabel => 'Kumpulan';

  @override
  String get groupNone => 'Tiada';

  @override
  String get deskNoteLabel => 'Nota Meja';

  @override
  String get deskNoteHint => 'Nota pilihan (maks 300 aksara)';

  @override
  String get savedSuccessfully => 'Perubahan disimpan.';

  @override
  String get undoCheckIn => 'Batal Daftar Masuk';

  @override
  String get checkIn => 'Daftar Masuk';

  @override
  String get scanNext => 'Imbas Seterusnya';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get accountSection => 'Akaun';

  @override
  String get notSignedIn => 'Belum log masuk';

  @override
  String get preferencesSection => 'Keutamaan';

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
  String get wedgeModeLabel => 'Mod Wedge Berterusan';

  @override
  String get wedgeModeSubtitle =>
      'Fokus semula input manual secara automatik untuk pengimbas Bluetooth/USB.';

  @override
  String get clearCache => 'Kosongkan Data Cache';

  @override
  String get cacheCleared => 'Cache luar talian dikosongkan.';

  @override
  String get aboutSection => 'Perihal';
}
