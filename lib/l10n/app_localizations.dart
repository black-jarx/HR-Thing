import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String t(String key) {
    final map = isArabic ? _ar : _en;
    return map[key] ?? _en[key] ?? key;
  }

  String trStatus(String status) {
    switch (status.toLowerCase()) {
      case 'all':
        return t('all');
      case 'active':
        return t('status_active');
      case 'on leave':
        return t('status_on_leave');
      case 'probation':
        return t('status_probation');
      case 'terminated':
        return t('status_terminated');
      case 'present':
        return t('status_present');
      case 'remote':
        return t('status_remote');
      case 'late':
        return t('status_late');
      case 'absent':
        return t('status_absent');
      case 'unmarked':
        return t('status_unmarked');
      case 'pending':
        return t('status_pending');
      case 'approved':
        return t('status_approved');
      case 'rejected':
        return t('status_rejected');
      case 'paid':
        return t('status_paid');
      default:
        return status;
    }
  }

  String trLeaveType(String type) {
    switch (type.toLowerCase()) {
      case 'annual':
        return t('leave_annual');
      case 'sick':
        return t('leave_sick');
      case 'remote':
        return t('leave_remote');
      case 'unpaid':
        return t('leave_unpaid');
      case 'emergency':
        return t('leave_emergency');
      default:
        return type;
    }
  }

  static String toEnglishDigits(String input) {
    const arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const easternArabic = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(arabicIndic[i], '$i');
      out = out.replaceAll(easternArabic[i], '$i');
    }
    return out;
  }

  static const Map<String, String> _en = {
    // App & Nav
    'app_title': 'HR Pulse Dashboard',
    'hr_dashboard': 'HR Dashboard',
    'local_sqlite_suite': 'Local SQLite HR Suite',
    'loading_db': 'Loading local SQLite HR database...',
    'db_init_failed': 'Database initialization failed',
    'retry': 'Retry',
    'nav_dashboard': 'Dashboard',
    'nav_employees': 'Employees',
    'nav_attendance': 'Attendance',
    'nav_payroll': 'Payroll',
    'nav_leaves': 'Leaves',
    'nav_settings': 'Settings',
    'toggle_theme': 'Toggle theme',
    'switch_to_light': 'Switch to light mode',
    'switch_to_dark': 'Switch to dark mode',

    // Common
    'all': 'All',
    'add': 'Add',
    'edit': 'Edit',
    'delete': 'Delete',
    'save': 'Save',
    'update': 'Update',
    'cancel': 'Cancel',
    'close': 'Close',
    'submit': 'Submit',
    'prev': 'Prev',
    'next': 'Next',
    'view_all': 'View all',
    'view_profile': 'View profile',
    'required': 'Required',
    'enter_valid_amount': 'Enter valid amount',
    'unknown_employee': 'Unknown Employee',
    'unknown': 'Unknown',
    'unassigned': 'Unassigned',
    'actions': 'Actions',
    'status': 'Status',
    'department': 'Department',
    'notes_optional': 'Notes (optional)',
    'note_optional': 'Note (optional)',
    'days_short': 'd',
    'days': 'days',
    'to': 'to',
    'export_csv': 'Export CSV',
    'staff': 'staff',

    // Statuses
    'status_active': 'Active',
    'status_on_leave': 'On Leave',
    'status_probation': 'Probation',
    'status_terminated': 'Terminated',
    'status_present': 'Present',
    'status_remote': 'Remote',
    'status_late': 'Late',
    'status_absent': 'Absent',
    'status_unmarked': 'Unmarked',
    'status_pending': 'Pending',
    'status_approved': 'Approved',
    'status_rejected': 'Rejected',
    'status_paid': 'Paid',

    // Leave Types
    'leave_annual': 'Annual',
    'leave_sick': 'Sick',
    'leave_remote': 'Remote',
    'leave_unpaid': 'Unpaid',
    'leave_emergency': 'Emergency',

    // Dashboard
    'dashboard_title': 'Overview Dashboard',
    'add_employee': 'Add Employee',
    'total_employees': 'Total Employees',
    'active_departments': 'active departments',
    'present_today': 'Present Today',
    'attendance_rate': 'attendance rate',
    'monthly_payroll': 'Monthly Payroll',
    'period': 'Period',
    'pending_leaves': 'Pending Leaves',
    'away_today': 'away today',
    'presence_breakdown': "Today's Presence Breakdown",
    'present_in_office': 'Present (In-office)',
    'late_arrival': 'Late Arrival',
    'headcount_by_dept': 'Headcount by Department',
    'no_departments_yet': 'No departments or employees added yet.',
    'recent_leave_requests': 'Recent Leave Requests',
    'no_leave_requests': 'No leave requests recorded yet.',

    // Employees
    'employees_title': 'Employees Directory',
    'team_members_of': 'of',
    'team_members': 'team members',
    'search_employees': 'Search name, ID, role, dept...',
    'no_employees_found': 'No employees yet. Add your first employee to get started.',
    'no_matching_employees': 'No matching employees found.',
    'employee': 'Employee',
    'role': 'Role',
    'job_title': 'Job Title / Role',
    'salary': 'Salary',
    'monthly_salary': 'Monthly Salary',
    'hire_date': 'Hire Date',
    'employee_id': 'Employee ID',
    'full_name': 'Full Name',
    'email_address': 'Email Address',
    'email': 'Email',
    'phone_number': 'Phone Number',
    'phone': 'Phone',
    'notes': 'Notes',
    'edit_employee': 'Edit Employee',
    'save_employee': 'Save Employee',
    'delete_employee_q': 'Delete Employee?',
    'delete_employee_msg': 'Remove this employee along with their attendance, payroll, and leave history?',
    'per_month': '/mo',

    // Attendance
    'attendance_title': 'Presence & Attendance',
    'mark_all_present': 'Mark All Present',
    'log_presence': 'Log Presence',
    'check_in': 'Check-In (HH:mm)',
    'check_out': 'Check-Out (HH:mm)',
    'in_label': 'In',
    'out_label': 'Out',
    'edit_times_tooltip': 'Edit check-in / check-out times',
    'no_active_employees': 'No active employees to mark attendance for.',

    // Payroll
    'payroll_title': 'Payroll & Salaries',
    'paid_label': 'paid',
    'generate_payroll': 'Generate Payroll',
    'generate_from_active': 'Generate From Active Employees',
    'mark_all_paid': 'Mark All Paid',
    'total_net_payroll': 'Total Net Payroll',
    'total_bonuses': 'Total Bonuses',
    'total_deductions': 'Total Deductions',
    'no_payroll_for_month': 'No payroll records for this period yet.',
    'base': 'Base',
    'base_salary': 'Base Salary',
    'bonus': 'Bonus',
    'deductions': 'Deductions',
    'net_salary': 'Net Salary',
    'payslip': 'Payslip',
    'update_payslip': 'Update Payslip',
    'payroll_csv_exported': 'Payroll CSV exported to',

    // Leaves
    'leaves_title': 'Leave Management',
    'pending_approval': 'pending approval',
    'new_request': 'New Request',
    'new_leave_request': 'New Leave Request',
    'leave_type': 'Leave Type',
    'start_date': 'Start Date',
    'end_date': 'End Date',
    'reason': 'Reason',
    'approve': 'Approve',
    'reject': 'Reject',
    'delete_request': 'Delete request',
    'no_employees_for_leave': 'Add an employee first before creating a leave request.',

    // Settings
    'settings_title': 'Departments & Settings',
    'general_preferences': 'General Preferences',
    'company_name': 'Company Name',
    'company_name_saved': 'Company name saved',
    'currency': 'Currency',
    'language': 'Language',
    'lang_en': 'English',
    'lang_ar': 'العربية (Arabic)',
    'dark_mode': 'Dark Mode',
    'departments': 'Departments',
    'add_department': 'Add Department',
    'department_name': 'Department Name',
    'department_manager': 'Department Manager',
    'monthly_budget': 'Monthly Budget',
    'manager': 'Manager',
    'budget': 'Budget',
    'delete_department': 'Delete department',
    'local_db_title': 'Local SQLite Database',
    'export_employees_csv': 'Export Employees CSV',
    'employees_csv_saved': 'Employees CSV saved',
    'clear_all_data': 'Clear All Data',
    'clear_all_data_q': 'Clear All Data?',
    'clear_all_data_msg': 'This permanently deletes all employees, departments, attendance, payroll, and leave records.',
    'data_cleared': 'All records cleared',
  };

  static const Map<String, String> _ar = {
    // App & Nav
    'app_title': 'لوحة تحكم الموارد البشرية',
    'hr_dashboard': 'لوحة الموارد البشرية',
    'local_sqlite_suite': 'نظام الموارد البشرية المحلي (SQLite)',
    'loading_db': 'جاري تحميل قاعدة البيانات المحلية...',
    'db_init_failed': 'فشل تهيئة قاعدة البيانات',
    'retry': 'إعادة المحاولة',
    'nav_dashboard': 'لوحة التحكم',
    'nav_employees': 'الموظفون',
    'nav_attendance': 'الحضور',
    'nav_payroll': 'الرواتب',
    'nav_leaves': 'الإجازات',
    'nav_settings': 'الإعدادات',
    'toggle_theme': 'تبديل المظهر',
    'switch_to_light': 'التبديل إلى الوضع الفاتح',
    'switch_to_dark': 'التبديل إلى الوضع الداكن',

    // Common
    'all': 'الكل',
    'add': 'إضافة',
    'edit': 'تعديل',
    'delete': 'حذف',
    'save': 'حفظ',
    'update': 'تحديث',
    'cancel': 'إلغاء',
    'close': 'إغلاق',
    'submit': 'إرسال',
    'prev': 'السابق',
    'next': 'التالي',
    'view_all': 'عرض الكل',
    'view_profile': 'عرض الملف',
    'required': 'مطلوب',
    'enter_valid_amount': 'أدخل مبلغاً صحيحاً',
    'unknown_employee': 'موظف غير معروف',
    'unknown': 'غير معروف',
    'unassigned': 'غير معين',
    'actions': 'إجراءات',
    'status': 'الحالة',
    'department': 'القسم',
    'notes_optional': 'ملاحظات (اختياري)',
    'note_optional': 'ملاحظة (اختياري)',
    'days_short': 'ي',
    'days': 'أيام',
    'to': 'إلى',
    'export_csv': 'تصدير CSV',
    'staff': 'موظف',

    // Statuses
    'status_active': 'نشط',
    'status_on_leave': 'في إجازة',
    'status_probation': 'فترة تجربة',
    'status_terminated': 'منتهي الخدمة',
    'status_present': 'حاضر',
    'status_remote': 'عن بُعد',
    'status_late': 'متأخر',
    'status_absent': 'غائب',
    'status_unmarked': 'غير مسجل',
    'status_pending': 'قيد الانتظار',
    'status_approved': 'مقبول',
    'status_rejected': 'مرفوض',
    'status_paid': 'مدفوع',

    // Leave Types
    'leave_annual': 'سنوية',
    'leave_sick': 'مرضية',
    'leave_remote': 'عمل عن بُعد',
    'leave_unpaid': 'بدون راتب',
    'leave_emergency': 'طارئة',

    // Dashboard
    'dashboard_title': 'نظرة عامة',
    'add_employee': 'إضافة موظف',
    'total_employees': 'إجمالي الموظفين',
    'active_departments': 'أقسام فعّالة',
    'present_today': 'الحضور اليوم',
    'attendance_rate': 'نسبة الحضور',
    'monthly_payroll': 'إجمالي الرواتب الشهرية',
    'period': 'الفترة',
    'pending_leaves': 'إجازات قيد الانتظار',
    'away_today': 'غائب/إجازة اليوم',
    'presence_breakdown': 'توزيع الحضور اليوم',
    'present_in_office': 'حاضر (في المكتب)',
    'late_arrival': 'تأخر عن الدوام',
    'headcount_by_dept': 'عدد الموظفين حسب القسم',
    'no_departments_yet': 'لم تتم إضافة أقسام أو موظفين بعد.',
    'recent_leave_requests': 'أحدث طلبات الإجازة',
    'no_leave_requests': 'لا توجد طلبات إجازة مسجلة بعد.',

    // Employees
    'employees_title': 'دليل الموظفين',
    'team_members_of': 'من',
    'team_members': 'موظف',
    'search_employees': 'بحث بالاسم، الرقم، الوظيفة، القسم...',
    'no_employees_found': 'لا يوجد موظفون بعد. أضف أول موظف للبدء.',
    'no_matching_employees': 'لم يتم العثور على موظفين مطابقين.',
    'employee': 'الموظف',
    'role': 'الوظيفة',
    'job_title': 'المسمى الوظيفي',
    'salary': 'الراتب',
    'monthly_salary': 'الراتب الشهري',
    'hire_date': 'تاريخ التعيين',
    'employee_id': 'الرقم الوظيفي',
    'full_name': 'الاسم الكامل',
    'email_address': 'البريد الإلكتروني',
    'email': 'البريد الإلكتروني',
    'phone_number': 'رقم الهاتف',
    'phone': 'الهاتف',
    'notes': 'ملاحظات',
    'edit_employee': 'تعديل بيانات الموظف',
    'save_employee': 'حفظ الموظف',
    'delete_employee_q': 'حذف الموظف؟',
    'delete_employee_msg': 'هل تريد حذف هذا الموظف مع كافة سجلات الحضور والرواتب والإجازات الخاصة به؟',
    'per_month': '/شهر',

    // Attendance
    'attendance_title': 'الحضور والانصراف',
    'mark_all_present': 'تحضير الكل',
    'log_presence': 'تسجيل الحضور',
    'check_in': 'وقت الدخول (HH:mm)',
    'check_out': 'وقت الخروج (HH:mm)',
    'in_label': 'دخول',
    'out_label': 'خروج',
    'edit_times_tooltip': 'تعديل وقت الدخول والخروج',
    'no_active_employees': 'لا يوجد موظفون نشطون لتسجيل الحضور.',

    // Payroll
    'payroll_title': 'الرواتب والمستحقات',
    'paid_label': 'مدفوع',
    'generate_payroll': 'إنشاء مسير الرواتب',
    'generate_from_active': 'إنشاء من الموظفين النشطين',
    'mark_all_paid': 'تحديد الكل كمدفوع',
    'total_net_payroll': 'صافي الرواتب الإجمالي',
    'total_bonuses': 'إجمالي المكافآت',
    'total_deductions': 'إجمالي الاستقطاعات',
    'no_payroll_for_month': 'لا توجد سجلات رواتب لهذه الفترة بعد.',
    'base': 'الأساسي',
    'base_salary': 'الراتب الأساسي',
    'bonus': 'المكافأة',
    'deductions': 'الاستقطاعات',
    'net_salary': 'صافي الراتب',
    'payslip': 'قسيمة راتب',
    'update_payslip': 'تحديث القسيمة',
    'payroll_csv_exported': 'تم تصدير ملف الرواتب إلى',

    // Leaves
    'leaves_title': 'إدارة الإجازات',
    'pending_approval': 'بانتظار الموافقة',
    'new_request': 'طلب جديد',
    'new_leave_request': 'طلب إجازة جديد',
    'leave_type': 'نوع الإجازة',
    'start_date': 'تاريخ البداية',
    'end_date': 'تاريخ النهاية',
    'reason': 'السبب',
    'approve': 'موافقة',
    'reject': 'رفض',
    'delete_request': 'حذف الطلب',
    'no_employees_for_leave': 'أضف موظفاً أولاً قبل إنشاء طلب إجازة.',

    // Settings
    'settings_title': 'الأقسام والإعدادات',
    'general_preferences': 'التفضيلات العامة',
    'company_name': 'اسم الشركة',
    'company_name_saved': 'تم حفظ اسم الشركة',
    'currency': 'العملة',
    'language': 'اللغة',
    'lang_en': 'English',
    'lang_ar': 'العربية',
    'dark_mode': 'الوضع الداكن',
    'departments': 'الأقسام',
    'add_department': 'إضافة قسم',
    'department_name': 'اسم القسم',
    'department_manager': 'مدير القسم',
    'monthly_budget': 'الميزانية الشهرية',
    'manager': 'المدير',
    'budget': 'الميزانية',
    'delete_department': 'حذف القسم',
    'local_db_title': 'قاعدة البيانات المحلية (SQLite)',
    'export_employees_csv': 'تصدير بيانات الموظفين CSV',
    'employees_csv_saved': 'تم حفظ ملف الموظفين في',
    'clear_all_data': 'مسح جميع البيانات',
    'clear_all_data_q': 'مسح جميع البيانات؟',
    'clear_all_data_msg': 'سيؤدي هذا إلى حذف جميع بيانات الموظفين والأقسام والحضور والرواتب والإجازات نهائياً.',
    'data_cleared': 'تم مسح جميع السجلات',
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
