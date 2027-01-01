import 'package:material_ui/material_ui.dart';

import '../state/app_settings.dart';

/// UI text in Arabic and English.
class AppStrings {
  const AppStrings({
    required this.isRtl,
    required this.appTitle,
    required this.appShortTitle,
    required this.appName,
    required this.settings,
    required this.notificationsLabel,
    required this.walletIdLabel,
    required this.copyWalletTooltip,
    required this.walletIdCopied,
    required this.documentsSection,
    required this.viewAll,
    required this.quickAccess,
    required this.nationalId,
    required this.residentId,
    required this.governmentId,
    required this.drivingLicense,
    required this.passport,
    required this.visa,
    required this.shahada,
    required this.bankCard,
    required this.healthInsurance,
    required this.vehicleRegistration,
    required this.studentId,
    required this.workPermit,
    required this.addDocument,
    required this.editDocument,
    required this.deleteDocument,
    required this.deleteConfirm,
    required this.images,
    required this.back,
    required this.myProfile,
    required this.personalInfo,
    required this.tabHome,
    required this.tabProfile,
    required this.tabCards,
    required this.tabTravel,
    required this.tabScan,
    required this.tabNotifications,
    required this.close,
    required this.language,
    required this.arabicLabel,
    required this.englishLabel,
    required this.notificationsTitle,
    required this.notificationsSubtitle,
    required this.biometricLock,
    required this.biometricLockSubtitle,
    required this.done,
    required this.save,
    required this.saveFailed,
    required this.cancel,
    required this.edit,
    required this.delete,
    required this.remove,
    required this.emptyDocsTitle,
    required this.emptyDocsDesc,
    required this.emptyFilterDesc,
    required this.documentType,
    required this.fullName,
    required this.documentNumber,
    required this.expiryDate,
    required this.frontImage,
    required this.backImage,
    required this.profilePhoto,
    required this.addImage,
    required this.changeImage,
    required this.pickImageFailed,
    required this.requiredField,
    required this.documentSaved,
    required this.documentDeleted,
    required this.personalCopy,
    required this.personalCopyNote,
    required this.noImageStored,
    required this.frontSide,
    required this.backSide,
    required this.photoSide,
    required this.notificationsDenied,
    required this.editProfile,
    required this.ownerNameLabel,
    required this.walletIdField,
    required this.profilePhotoLabel,
    required this.profileSaved,
    required this.allDocuments,
    required this.travelTitle,
    required this.cardsTitle,
    required this.noExpiring,
    required this.expired,
    required this.expiresToday,
    required this.noExpiry,
    required this.expiryNotificationTitle,
    required this.security,
    required this.backup,
    required this.exportBackup,
    required this.importBackup,
    required this.backupPassword,
    required this.backupPasswordHint,
    required this.passwordTooShort,
    required this.exportSuccess,
    required this.exportFailed,
    required this.importSuccess,
    required this.importFailed,
    required this.importConfirm,
    required this.importConfirmTitle,
    required this.backupNote,
    required this.biometricUnavailable,
    required this.biometricReason,
    required this.biometricFailed,
    required this.unlock,
    required this.lockedTitle,
    required this.lockedDesc,
    required this.storageLocal,
    required this.storageWebNote,
    required this.expiredSection,
    required this.soonSection,
    required this.noNotificationsTitle,
    required this.noNotificationsDesc,
    required this.expiredNotificationBody,
    required this.soonNotificationBody,
    required this.clearNotifications,
    required this.notificationsCleared,
    required this.camera,
    required this.gallery,
    required this.scanCard,
    required this.scanDesc,
    required this.expiringSoonLabel,
    required this.searchHint,
    required this.allLabel,
    required this.noResultsTitle,
    required this.noResultsDesc,
    required this.copyDocumentNumber,
    required this.documentNumberCopied,
    required this.sortBy,
    required this.sortNewest,
    required this.sortExpiry,
    required this.sortName,
    required this.searchLabel,
    required this.toggleView,
    required this.showWalletId,
    required this.hideWalletId,
    required this.developerTitle,
    required this.developerDesc,
    required this.contactUs,
  });

  final bool isRtl;
  final String appTitle;
  final String appShortTitle;
  final String appName;
  final String settings;
  final String notificationsLabel;
  final String walletIdLabel;
  final String copyWalletTooltip;
  final String walletIdCopied;
  final String documentsSection;
  final String viewAll;
  final String quickAccess;
  final String nationalId;
  final String residentId;
  final String governmentId;
  final String drivingLicense;
  final String passport;
  final String visa;
  final String shahada;
  final String bankCard;
  final String healthInsurance;
  final String vehicleRegistration;
  final String studentId;
  final String workPermit;
  final String addDocument;
  final String editDocument;
  final String deleteDocument;
  final String deleteConfirm;
  final String images;
  final String back;
  final String myProfile;
  final String personalInfo;
  final String tabHome;
  final String tabProfile;
  final String tabCards;
  final String tabTravel;
  final String tabScan;
  final String tabNotifications;
  final String close;
  final String language;
  final String arabicLabel;
  final String englishLabel;
  final String notificationsTitle;
  final String notificationsSubtitle;
  final String biometricLock;
  final String biometricLockSubtitle;
  final String done;
  final String save;
  final String saveFailed;
  final String cancel;
  final String edit;
  final String delete;
  final String remove;
  final String emptyDocsTitle;
  final String emptyDocsDesc;
  final String emptyFilterDesc;
  final String documentType;
  final String fullName;
  final String documentNumber;
  final String expiryDate;
  final String frontImage;
  final String backImage;
  final String profilePhoto;
  final String addImage;
  final String changeImage;
  final String pickImageFailed;
  final String requiredField;
  final String documentSaved;
  final String documentDeleted;
  final String personalCopy;
  final String personalCopyNote;
  final String noImageStored;
  final String frontSide;
  final String backSide;
  final String photoSide;
  final String notificationsDenied;
  final String editProfile;
  final String ownerNameLabel;
  final String walletIdField;
  final String profilePhotoLabel;
  final String profileSaved;
  final String allDocuments;
  final String travelTitle;
  final String cardsTitle;
  final String noExpiring;
  final String expired;
  final String expiresToday;
  final String noExpiry;
  final String expiryNotificationTitle;
  final String security;
  final String backup;
  final String exportBackup;
  final String importBackup;
  final String backupPassword;
  final String backupPasswordHint;
  final String passwordTooShort;
  final String exportSuccess;
  final String exportFailed;
  final String importSuccess;
  final String importFailed;
  final String importConfirm;
  final String importConfirmTitle;
  final String backupNote;
  final String biometricUnavailable;
  final String biometricReason;
  final String biometricFailed;
  final String unlock;
  final String lockedTitle;
  final String lockedDesc;
  final String storageLocal;
  final String storageWebNote;
  final String expiredSection;
  final String soonSection;
  final String noNotificationsTitle;
  final String noNotificationsDesc;
  final String expiredNotificationBody;
  final String soonNotificationBody;
  final String clearNotifications;
  final String notificationsCleared;
  final String camera;
  final String gallery;
  final String scanCard;
  final String scanDesc;
  final String expiringSoonLabel;
  final String searchHint;
  final String allLabel;
  final String noResultsTitle;
  final String noResultsDesc;
  final String copyDocumentNumber;
  final String documentNumberCopied;
  final String sortBy;
  final String sortNewest;
  final String sortExpiry;
  final String sortName;
  final String searchLabel;
  final String toggleView;
  final String showWalletId;
  final String hideWalletId;
  final String developerTitle;
  final String developerDesc;
  final String contactUs;

  /// Returns the strings for the active app language.
  static AppStrings of(BuildContext context) {
    return AppSettingsScope.of(context).isRtl ? ar : en;
  }

  /// Label for a document type.
  String typeLabel(String typeName) {
    switch (typeName) {
      case 'identityCard':
        return nationalId;
      case 'residentId':
        return residentId;
      case 'governmentId':
        return governmentId;
      case 'drivingLicense':
        return drivingLicense;
      case 'passport':
        return passport;
      case 'visa':
        return visa;
      case 'shahada':
        return shahada;
      case 'bankCard':
        return bankCard;
      case 'healthInsurance':
        return healthInsurance;
      case 'vehicleRegistration':
        return vehicleRegistration;
      case 'studentId':
        return studentId;
      case 'workPermit':
        return workPermit;
      // Legacy removed types map to the general shahada category.
      default:
        return shahada;
    }
  }

  String savedDocsCount(int n) =>
      isRtl ? '$n وثيقة محفوظة' : '$n saved documents';

  String cardsCount(int n) => isRtl ? '$n بطاقة' : '$n cards';

  String docsCount(int n) => isRtl ? '$n وثيقة' : '$n documents';

  String soonCount(int n) =>
      isRtl ? '$n وثائق قريبة الانتهاء' : '$n expiring soon';

  String expiredCount(int n) => isRtl ? '$n منتهية' : '$n expired';

  String expiresInDays(int days) => isRtl
      ? 'تنتهي خلال $days يوم'
      : (days == 1 ? 'Expires in 1 day' : 'Expires in $days days');

  static const ar = AppStrings(
    isRtl: true,
    appTitle: 'Awash Dev eWallet',
    appShortTitle: 'Awash Dev',
    appName: 'Awash Dev eWallet',
    settings: 'الإعدادات',
    notificationsLabel: 'الإشعارات',
    walletIdLabel: 'رقم المحفظة:',
    copyWalletTooltip: 'نسخ رقم المحفظة',
    walletIdCopied: 'تم نسخ رقم المحفظة بنجاح',
    documentsSection: 'وثائقي وبطاقاتي الرقمية',
    viewAll: 'عرض الكل',
    quickAccess: 'الوصول السريع',
    nationalId: 'بطاقة الهوية الوطنية',
    residentId: 'هوية المقيم',
    governmentId: 'هوية حكومية',
    drivingLicense: 'رخصة القيادة',
    passport: 'جواز السفر',
    visa: 'تأشيرة',
    shahada: 'شهادة',
    bankCard: 'بطاقة بنكية',
    healthInsurance: 'تأمين صحي',
    vehicleRegistration: 'تسجيل مركبة',
    studentId: 'هوية طالب',
    workPermit: 'تصريح عمل',
    addDocument: 'إضافة وثيقة',
    editDocument: 'تعديل الوثيقة',
    deleteDocument: 'حذف الوثيقة',
    deleteConfirm: 'هل تريد حذف هذه الوثيقة؟ لا يمكن التراجع عن هذا الإجراء.',
    images: 'الصور',
    back: 'رجوع',
    myProfile: 'ملفي',
    personalInfo: 'معلوماتي الشخصية',
    tabHome: 'الرئيسية',
    tabProfile: 'ملفي',
    tabCards: 'البطاقات',
    tabTravel: 'السفر',
    tabScan: 'مسح',
    tabNotifications: 'الإشعارات',
    close: 'إغلاق',
    language: 'اللغة',
    arabicLabel: 'العربية',
    englishLabel: 'English',
    notificationsTitle: 'الإشعارات',
    notificationsSubtitle: 'تنبيهات انتهاء الوثائق',
    biometricLock: 'الحماية الحيوية',
    biometricLockSubtitle: 'طلب البصمة عند فتح التطبيق',
    done: 'تم',
    save: 'حفظ',
    saveFailed: 'تعذر حفظ الوثيقة',
    cancel: 'إلغاء',
    edit: 'تعديل',
    delete: 'حذف',
    remove: 'إزالة',
    emptyDocsTitle: 'لا توجد وثائق محفوظة',
    emptyDocsDesc: 'اضغط زر الإضافة لحفظ أول وثيقة لك.',
    emptyFilterDesc: 'لا توجد وثائق في هذه الفئة.',
    documentType: 'نوع الوثيقة',
    fullName: 'الاسم الكامل',
    documentNumber: 'رقم الوثيقة',
    expiryDate: 'تاريخ الانتهاء (اختياري)',
    frontImage: 'الصورة الأمامية',
    backImage: 'الصورة الخلفية (اختيارية)',
    profilePhoto: 'الصورة الشخصية (اختيارية)',
    addImage: 'إضافة صورة',
    changeImage: 'تغيير الصورة',
    pickImageFailed: 'تعذر اختيار الصورة',
    requiredField: 'هذا الحقل مطلوب',
    documentSaved: 'تم حفظ الوثيقة',
    documentDeleted: 'تم حذف الوثيقة',
    personalCopy: 'نسخة شخصية غير موثقة',
    personalCopyNote:
        'هذه نسخة شخصية محفوظة على جهازك وليست وثيقة رسمية موثقة.',
    noImageStored: 'لا توجد صورة محفوظة لهذا الوجه',
    frontSide: 'الوجه الأمامي',
    backSide: 'الوجه الخلفي',
    photoSide: 'الصورة الشخصية',
    notificationsDenied: 'لم يتم السماح بالإشعارات من الجهاز أو المتصفح',
    editProfile: 'تعديل الملف الشخصي',
    ownerNameLabel: 'الاسم',
    walletIdField: 'رقم المحفظة',
    profilePhotoLabel: 'الصورة الشخصية',
    profileSaved: 'تم حفظ البيانات',
    allDocuments: 'كل الوثائق',
    travelTitle: 'جوازات السفر والتأشيرات',
    cardsTitle: 'جميع البطاقات',
    noExpiring: 'لا توجد وثائق قريبة الانتهاء',
    expired: 'منتهية',
    expiresToday: 'تنتهي اليوم',
    noExpiry: 'بدون تاريخ انتهاء',
    expiryNotificationTitle: 'تنبيه انتهاء الوثائق',
    expiredNotificationBody: 'لديك وثائق منتهية. افتح المحفظة لمراجعتها.',
    soonNotificationBody:
        'لديك وثائق تنتهي خلال 30 يوم. افتح المحفظة لمراجعتها.',
    clearNotifications: 'مسح الإشعارات',
    notificationsCleared: 'تم مسح الإشعارات',
    camera: 'الكاميرا',
    gallery: 'معرض الصور',
    scanCard: 'مسح بطاقة',
    scanDesc: 'التقط صورة لبطاقتك لحفظها في المحفظة.',
    expiringSoonLabel: 'قريبة الانتهاء',
    searchHint: 'بحث',
    allLabel: 'الكل',
    noResultsTitle: 'لا توجد نتائج',
    noResultsDesc: 'جرب كلمة بحث أخرى أو غيّر الفئة.',
    copyDocumentNumber: 'نسخ رقم الوثيقة',
    documentNumberCopied: 'تم نسخ رقم الوثيقة',
    sortBy: 'ترتيب حسب',
    sortNewest: 'الأحدث',
    sortExpiry: 'تاريخ الانتهاء',
    sortName: 'الاسم',
    searchLabel: 'بحث',
    toggleView: 'تغيير طريقة العرض',
    showWalletId: 'إظهار الرقم',
    hideWalletId: 'إخفاء الرقم',
    developerTitle: 'المطور: Mohammed Hussen Mohammed',
    developerDesc: 'Awash Dev Solution PLC\nلإنشاء تطبيق مشابه أو متقدم، اتصل على 0987025788 أو زر portfolios.pro.et',
    contactUs: 'تواصل معنا',
    expiredSection: 'منتهية',
    soonSection: 'قريبة الانتهاء (تنبيه مسبق)',
    noNotificationsTitle: 'لا توجد تنبيهات',
    noNotificationsDesc: 'لا توجد وثائق منتهية أو قريبة الانتهاء.',
    security: 'الأمان',
    backup: 'النسخ الاحتياطي',
    exportBackup: 'تصدير نسخة احتياطية',
    importBackup: 'استيراد نسخة احتياطية',
    backupPassword: 'كلمة مرور النسخة الاحتياطية',
    backupPasswordHint: '4 أحرف على الأقل',
    passwordTooShort: 'كلمة المرور قصيرة',
    exportSuccess: 'تم تصدير النسخة الاحتياطية',
    exportFailed: 'تعذر تصدير النسخة الاحتياطية',
    importSuccess: 'تم استيراد النسخة الاحتياطية',
    importFailed: 'تعذر فتح النسخة. تحقق من كلمة المرور.',
    importConfirm: 'سيستبدل الاستيراد كل الوثائق الحالية. هل تريد المتابعة؟',
    importConfirmTitle: 'استيراد النسخة الاحتياطية',
    backupNote: 'النسخة الاحتياطية مشفرة بكلمة المرور التي تختارها.',
    biometricUnavailable: 'البصمة غير متاحة على هذا الجهاز',
    biometricReason: 'افتح المحفظة',
    biometricFailed: 'فشل التحقق',
    unlock: 'فتح',
    lockedTitle: 'المحفظة مقفلة',
    lockedDesc: 'استخدم البصمة أو قفل الجهاز للفتح.',
    storageLocal: 'التخزين المحلي المشفر',
    storageWebNote:
        'على المتصفح يُحفظ المفتاح في التخزين المحلي ولا يدعم أمان العتاد.',
  );

  static const en = AppStrings(
    isRtl: false,
    appTitle: 'Awash Dev eWallet',
    appShortTitle: 'Awash Dev',
    appName: 'Awash Dev eWallet',
    settings: 'Settings',
    notificationsLabel: 'Notifications',
    walletIdLabel: 'Wallet ID:',
    copyWalletTooltip: 'Copy wallet ID',
    walletIdCopied: 'Wallet ID copied',
    documentsSection: 'My documents and digital cards',
    viewAll: 'View all',
    quickAccess: 'Quick access',
    nationalId: 'National ID',
    residentId: 'Resident ID',
    governmentId: 'Government ID',
    drivingLicense: 'Driving License',
    passport: 'Passport',
    visa: 'Visa',
    shahada: 'Shahada Certificate',
    bankCard: 'Bank card',
    healthInsurance: 'Health insurance',
    vehicleRegistration: 'Vehicle registration',
    studentId: 'Student ID',
    workPermit: 'Work permit',
    addDocument: 'Add document',
    editDocument: 'Edit document',
    deleteDocument: 'Delete document',
    deleteConfirm: 'Delete this document? This cannot be undone.',
    images: 'Images',
    back: 'Back',
    myProfile: 'My profile',
    personalInfo: 'My personal info',
    tabHome: 'Home',
    tabProfile: 'Profile',
    tabCards: 'Cards',
    tabTravel: 'Travel',
    tabScan: 'Scan',
    tabNotifications: 'Alerts',
    close: 'Close',
    language: 'Language',
    arabicLabel: 'العربية',
    englishLabel: 'English',
    notificationsTitle: 'Notifications',
    notificationsSubtitle: 'Document expiry alerts',
    biometricLock: 'Biometric lock',
    biometricLockSubtitle: 'Ask for fingerprint when opening the app',
    done: 'Done',
    save: 'Save',
    saveFailed: 'Could not save the document',
    cancel: 'Cancel',
    edit: 'Edit',
    delete: 'Delete',
    remove: 'Remove',
    emptyDocsTitle: 'No saved documents',
    emptyDocsDesc: 'Tap the add button to save your first document.',
    emptyFilterDesc: 'No documents in this category.',
    documentType: 'Document type',
    fullName: 'Full name',
    documentNumber: 'Document number',
    expiryDate: 'Expiry date (optional)',
    frontImage: 'Front image',
    backImage: 'Back image (optional)',
    profilePhoto: 'Profile photo (optional)',
    addImage: 'Add image',
    changeImage: 'Change image',
    pickImageFailed: 'Could not pick the image',
    requiredField: 'This field is required',
    documentSaved: 'Document saved',
    documentDeleted: 'Document deleted',
    personalCopy: 'Personal copy — unverified',
    personalCopyNote: 'This is a personal copy stored on your device. It is not an official verified document.',
    noImageStored: 'No image saved for this side',
    frontSide: 'Front',
    backSide: 'Back',
    photoSide: 'Photo',
    notificationsDenied:
        'Notifications were not allowed by the device or browser',
    editProfile: 'Edit profile',
    ownerNameLabel: 'Name',
    walletIdField: 'Wallet ID',
    profilePhotoLabel: 'Profile photo',
    profileSaved: 'Saved',
    allDocuments: 'All documents',
    travelTitle: 'Passports and visas',
    cardsTitle: 'All cards',
    noExpiring: 'No documents expiring soon',
    expired: 'Expired',
    expiresToday: 'Expires today',
    noExpiry: 'No expiry date',
    expiryNotificationTitle: 'Document expiry alert',
    expiredNotificationBody:
        'You have expired documents. Open the wallet to review them.',
    soonNotificationBody: 'You have documents that expire within 30 days. Open the wallet to review them.',
    clearNotifications: 'Clear notifications',
    notificationsCleared: 'Notifications cleared',
    camera: 'Camera',
    gallery: 'Gallery',
    scanCard: 'Scan card',
    scanDesc: 'Take a photo of your card to save it in the wallet.',
    expiringSoonLabel: 'Expiring soon',
    searchHint: 'Search',
    allLabel: 'All',
    noResultsTitle: 'No results',
    noResultsDesc: 'Try another search term or category.',
    copyDocumentNumber: 'Copy document number',
    documentNumberCopied: 'Document number copied',
    sortBy: 'Sort by',
    sortNewest: 'Newest',
    sortExpiry: 'Expiry date',
    sortName: 'Name',
    searchLabel: 'Search',
    toggleView: 'Change view',
    showWalletId: 'Show ID',
    hideWalletId: 'Hide ID',
    developerTitle: 'Developer: Mohammed Hussen Mohammed',
    developerDesc: 'Awash Dev Solution PLC\nTo create a similar or advanced app, call 0987025788 or visit portfolios.pro.et',
    contactUs: 'Contact us',
    expiredSection: 'Expired',
    soonSection: 'Expiring soon (pre-notification)',
    noNotificationsTitle: 'No notifications',
    noNotificationsDesc: 'No expired or soon-to-expire documents.',
    security: 'Security',
    backup: 'Backup',
    exportBackup: 'Export backup',
    importBackup: 'Import backup',
    backupPassword: 'Backup password',
    backupPasswordHint: 'At least 4 characters',
    passwordTooShort: 'Password is too short',
    exportSuccess: 'Backup exported',
    exportFailed: 'Could not export the backup',
    importSuccess: 'Backup imported',
    importFailed: 'Could not open the backup. Check the password.',
    importConfirm: 'Import will replace all current documents. Continue?',
    importConfirmTitle: 'Import backup',
    backupNote: 'The backup is encrypted with the password you choose.',
    biometricUnavailable: 'Biometrics are not available on this device',
    biometricReason: 'Unlock the wallet',
    biometricFailed: 'Authentication failed',
    unlock: 'Unlock',
    lockedTitle: 'Wallet is locked',
    lockedDesc: 'Use your fingerprint or device lock to open.',
    storageLocal: 'Encrypted local storage',
    storageWebNote: 'On the web the key is kept in local browser storage. Hardware security is not available.',
  );
}
