// lib/utils/date_helper.dart
// Date formatting and calculation utilities for the cervical cancer diagnosis app

import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class DateHelper {
  // ==========================================================================
  // DATE FORMATTERS (Uganda/East Africa formats)
  // ==========================================================================

  // Standard date formats for display
  static final DateFormat _displayDateFormat = DateFormat(AppConstants.dateFormat); // dd/MM/yyyy
  static final DateFormat _displayTimeFormat = DateFormat(AppConstants.timeFormat); // HH:mm
  static final DateFormat _displayDateTimeFormat = DateFormat(AppConstants.dateTimeFormat); // dd/MM/yyyy HH:mm
  
  // Additional useful formats
  static final DateFormat _shortDateFormat = DateFormat('dd/MM/yy');
  static final DateFormat _longDateFormat = DateFormat('EEEE, dd MMMM yyyy');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM');
  static final DateFormat _timeWithSecondsFormat = DateFormat('HH:mm:ss');
  static final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _medicalDateFormat = DateFormat('dd-MMM-yyyy');

  // ==========================================================================
  // DATE FORMATTING METHODS
  // ==========================================================================

  /// Format date for display (dd/MM/yyyy)
  static String formatDate(DateTime? date) {
    if (date == null) return '';
    return _displayDateFormat.format(date);
  }

  /// Format time for display (HH:mm)
  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _displayTimeFormat.format(dateTime);
  }

  /// Format date and time for display (dd/MM/yyyy HH:mm)
  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _displayDateTimeFormat.format(dateTime);
  }

  /// Format date in short format (dd/MM/yy)
  static String formatShortDate(DateTime? date) {
    if (date == null) return '';
    return _shortDateFormat.format(date);
  }

  /// Format date in long format (Wednesday, 15 March 2024)
  static String formatLongDate(DateTime? date) {
    if (date == null) return '';
    return _longDateFormat.format(date);
  }

  /// Format month and year (March 2024)
  static String formatMonthYear(DateTime? date) {
    if (date == null) return '';
    return _monthYearFormat.format(date);
  }

  /// Format day and month (15 Mar)
  static String formatDayMonth(DateTime? date) {
    if (date == null) return '';
    return _dayMonthFormat.format(date);
  }

  /// Format time with seconds (HH:mm:ss)
  static String formatTimeWithSeconds(DateTime? dateTime) {
    if (dateTime == null) return '';
    return _timeWithSecondsFormat.format(dateTime);
  }

  /// Format date for medical records (15-Mar-2024)
  static String formatMedicalDate(DateTime? date) {
    if (date == null) return '';
    return _medicalDateFormat.format(date);
  }

  /// Format date for ISO standard (yyyy-MM-dd)
  static String formatISODate(DateTime? date) {
    if (date == null) return '';
    return _isoDateFormat.format(date);
  }

  // ==========================================================================
  // AGE CALCULATION METHODS
  // ==========================================================================

  /// Calculate current age from date of birth
  static int calculateAge(DateTime dateOfBirth) {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    
    // Adjust if birthday hasn't occurred this year
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    
    return age;
  }

  /// Calculate age at a specific date
  static int calculateAgeAtDate(DateTime dateOfBirth, DateTime referenceDate) {
    int age = referenceDate.year - dateOfBirth.year;
    
    if (referenceDate.month < dateOfBirth.month || 
        (referenceDate.month == dateOfBirth.month && referenceDate.day < dateOfBirth.day)) {
      age--;
    }
    
    return age;
  }

  /// Get age with descriptive text
  static String getAgeDescription(DateTime dateOfBirth) {
    final age = calculateAge(dateOfBirth);
    
    if (age == 0) {
      final months = DateTime.now().month - dateOfBirth.month;
      if (months <= 0) {
        final days = DateTime.now().difference(dateOfBirth).inDays;
        return '$days days old';
      }
      return '$months months old';
    }
    
    return '$age years old';
  }

  /// Calculate exact age in years, months, and days
  static Map<String, int> calculateExactAge(DateTime dateOfBirth) {
    final now = DateTime.now();
    
    int years = now.year - dateOfBirth.year;
    int months = now.month - dateOfBirth.month;
    int days = now.day - dateOfBirth.day;
    
    // Adjust for negative days
    if (days < 0) {
      months--;
      final lastDayOfPreviousMonth = DateTime(now.year, now.month, 0).day;
      days += lastDayOfPreviousMonth;
    }
    
    // Adjust for negative months
    if (months < 0) {
      years--;
      months += 12;
    }
    
    return {
      'years': years,
      'months': months,
      'days': days,
    };
  }

  // ==========================================================================
  // DATE COMPARISON METHODS
  // ==========================================================================

  /// Check if date is today
  static bool isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime? date) {
    if (date == null) return false;
    final yesterday = DateTime.now().subtract(Duration(days: 1));
    return date.year == yesterday.year &&
           date.month == yesterday.month &&
           date.day == yesterday.day;
  }

  /// Check if date is this week
  static bool isThisWeek(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(Duration(days: 6));
    
    return date.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
           date.isBefore(endOfWeek.add(Duration(days: 1)));
  }

  /// Check if date is this month
  static bool isThisMonth(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// Check if date is this year
  static bool isThisYear(DateTime? date) {
    if (date == null) return false;
    return date.year == DateTime.now().year;
  }

  // ==========================================================================
  // RELATIVE TIME METHODS
  // ==========================================================================

  /// Get relative time string (e.g., "2 hours ago", "3 days ago")
  static String getRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return 'Unknown';
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    // Future dates
    if (difference.isNegative) {
      final futureDifference = dateTime.difference(now);
      if (futureDifference.inDays > 7) {
        return formatDate(dateTime);
      } else if (futureDifference.inDays > 0) {
        return 'in ${futureDifference.inDays} day${futureDifference.inDays > 1 ? 's' : ''}';
      } else if (futureDifference.inHours > 0) {
        return 'in ${futureDifference.inHours} hour${futureDifference.inHours > 1 ? 's' : ''}';
      } else {
        return 'in ${futureDifference.inMinutes} minute${futureDifference.inMinutes > 1 ? 's' : ''}';
      }
    }

    // Past dates
    if (difference.inDays > 30) {
      return formatDate(dateTime);
    } else if (difference.inDays > 7) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get smart relative time (combines relative and absolute)
  static String getSmartRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return 'Unknown';
    
    if (isToday(dateTime)) {
      return 'Today at ${formatTime(dateTime)}';
    } else if (isYesterday(dateTime)) {
      return 'Yesterday at ${formatTime(dateTime)}';
    } else if (isThisWeek(dateTime)) {
      return '${DateFormat('EEEE').format(dateTime)} at ${formatTime(dateTime)}';
    } else if (isThisYear(dateTime)) {
      return formatDateTime(dateTime);
    } else {
      return formatDateTime(dateTime);
    }
  }

  // ==========================================================================
  // TIME RANGE METHODS
  // ==========================================================================

  /// Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Get start of week (Monday)
  static DateTime startOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return startOfDay(date.subtract(Duration(days: daysFromMonday)));
  }

  /// Get end of week (Sunday)
  static DateTime endOfWeek(DateTime date) {
    final daysToSunday = 7 - date.weekday;
    return endOfDay(date.add(Duration(days: daysToSunday)));
  }

  /// Get start of month
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Get end of month
  static DateTime endOfMonth(DateTime date) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    return nextMonth.subtract(Duration(microseconds: 1));
  }

  /// Get start of year
  static DateTime startOfYear(DateTime date) {
    return DateTime(date.year, 1, 1);
  }

  /// Get end of year
  static DateTime endOfYear(DateTime date) {
    return DateTime(date.year, 12, 31, 23, 59, 59, 999);
  }

  // ==========================================================================
  // MEDICAL/HOSPITAL SPECIFIC METHODS
  // ==========================================================================

  /// Calculate specimen age (time since collection)
  static String getSpecimenAge(DateTime collectionDate) {
    final age = DateTime.now().difference(collectionDate);
    
    if (age.inDays > 0) {
      return '${age.inDays} day${age.inDays > 1 ? 's' : ''} old';
    } else if (age.inHours > 0) {
      return '${age.inHours} hour${age.inHours > 1 ? 's' : ''} old';
    } else {
      return '${age.inMinutes} minute${age.inMinutes > 1 ? 's' : ''} old';
    }
  }

  /// Check if specimen is fresh (collected within specified hours)
  static bool isSpecimenFresh(DateTime collectionDate, {int maxHours = 24}) {
    final age = DateTime.now().difference(collectionDate);
    return age.inHours <= maxHours;
  }

  /// Get processing time duration
  static String getProcessingDuration(DateTime startTime, DateTime? endTime) {
    final end = endTime ?? DateTime.now();
    final duration = end.difference(startTime);
    
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h ${duration.inMinutes % 60}m';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  /// Calculate turnaround time for specimens
  static Map<String, dynamic> calculateTurnaroundTime(DateTime receivedAt, DateTime? reportedAt) {
    final reported = reportedAt ?? DateTime.now();
    final duration = reported.difference(receivedAt);
    
    return {
      'duration': duration,
      'hours': duration.inHours,
      'days': duration.inDays,
      'formatted': getProcessingDuration(receivedAt, reportedAt),
      'isWithinTarget': duration.inHours <= 48, // 48 hours target for results
    };
  }

  // ==========================================================================
  // BUSINESS HOURS AND WORKING DAYS (UGANDA CONTEXT)
  // ==========================================================================

  /// Check if date falls on a working day (Monday-Friday, Uganda context)
  static bool isWorkingDay(DateTime date) {
    // Monday = 1, Sunday = 7
    return date.weekday >= 1 && date.weekday <= 5;
  }

  /// Check if date falls on a weekend
  static bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }

  /// Get next working day from given date
  static DateTime getNextWorkingDay(DateTime date) {
    DateTime nextDay = date.add(Duration(days: 1));
    while (!isWorkingDay(nextDay)) {
      nextDay = nextDay.add(Duration(days: 1));
    }
    return nextDay;
  }

  /// Calculate working days between two dates
  static int getWorkingDaysBetween(DateTime start, DateTime end) {
    if (end.isBefore(start)) return 0;
    
    int workingDays = 0;
    DateTime current = startOfDay(start);
    final endDay = startOfDay(end);
    
    while (current.isBefore(endDay) || current.isAtSameMomentAs(endDay)) {
      if (isWorkingDay(current)) {
        workingDays++;
      }
      current = current.add(Duration(days: 1));
    }
    
    return workingDays;
  }

  /// Check if time is within business hours (8 AM - 5 PM)
  static bool isBusinessHours(DateTime dateTime) {
    final hour = dateTime.hour;
    return hour >= 8 && hour < 17; // 8 AM to 5 PM
  }

  // ==========================================================================
  // DATE PARSING AND VALIDATION
  // ==========================================================================

  /// Parse date from string with multiple format support
  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.trim().isEmpty) return null;
    
    final trimmed = dateString.trim();
    
    // Try different formats commonly used in Uganda
    final formats = [
      'dd/MM/yyyy',
      'dd-MM-yyyy',
      'yyyy-MM-dd',
      'dd/MM/yy',
      'dd-MM-yy',
      'dd MMM yyyy',
      'dd-MMM-yyyy',
      'yyyy/MM/dd',
    ];
    
    for (final format in formats) {
      try {
        final formatter = DateFormat(format);
        return formatter.parse(trimmed);
      } catch (e) {
        // Continue to next format
      }
    }
    
    // Try ISO format as fallback
    try {
      return DateTime.parse(trimmed);
    } catch (e) {
      return null;
    }
  }

  /// Validate date string format
  static bool isValidDateString(String? dateString) {
    return parseDate(dateString) != null;
  }

  /// Get user-friendly date format example
  static String getDateFormatExample() {
    return 'DD/MM/YYYY (e.g., 15/03/2024)';
  }

  // ==========================================================================
  // REPORTING AND ANALYTICS TIME PERIODS
  // ==========================================================================

  /// Get date ranges for common reporting periods
  static Map<String, DateTime> getReportingPeriod(String period) {
    final now = DateTime.now();
    
    switch (period.toLowerCase()) {
      case 'today':
        return {
          'start': startOfDay(now),
          'end': endOfDay(now),
        };
      
      case 'yesterday':
        final yesterday = now.subtract(Duration(days: 1));
        return {
          'start': startOfDay(yesterday),
          'end': endOfDay(yesterday),
        };
      
      case 'this_week':
        return {
          'start': startOfWeek(now),
          'end': endOfWeek(now),
        };
      
      case 'last_week':
        final lastWeek = now.subtract(Duration(days: 7));
        return {
          'start': startOfWeek(lastWeek),
          'end': endOfWeek(lastWeek),
        };
      
      case 'this_month':
        return {
          'start': startOfMonth(now),
          'end': endOfMonth(now),
        };
      
      case 'last_month':
        final lastMonth = DateTime(now.year, now.month - 1, now.day);
        return {
          'start': startOfMonth(lastMonth),
          'end': endOfMonth(lastMonth),
        };
      
      case 'this_year':
        return {
          'start': startOfYear(now),
          'end': endOfYear(now),
        };
      
      case 'last_30_days':
        return {
          'start': startOfDay(now.subtract(Duration(days: 30))),
          'end': endOfDay(now),
        };
      
      case 'last_90_days':
        return {
          'start': startOfDay(now.subtract(Duration(days: 90))),
          'end': endOfDay(now),
        };
      
      default:
        return {
          'start': startOfDay(now),
          'end': endOfDay(now),
        };
    }
  }

  // ==========================================================================
  // TIMEZONE HELPERS (UGANDA - EAT)
  // ==========================================================================

  /// Convert DateTime to Uganda timezone (East Africa Time - EAT)
  static DateTime toUgandaTime(DateTime dateTime) {
    // Uganda is UTC+3 (EAT)
    if (dateTime.isUtc) {
      return dateTime.add(Duration(hours: 3));
    }
    return dateTime; // Assume local time is already EAT
  }

  /// Convert to UTC from Uganda time
  static DateTime toUTC(DateTime ugandaTime) {
    return ugandaTime.subtract(Duration(hours: 3)).toUtc();
  }

  /// Get current Uganda time
  static DateTime nowInUganda() {
    return toUgandaTime(DateTime.now().toUtc());
  }

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================

  /// Create date from individual components with validation
  static DateTime? createDate(int? year, int? month, int? day) {
    if (year == null || month == null || day == null) return null;
    
    try {
      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

  /// Get days in month for a given year
  static int getDaysInMonth(int year, int month) {
    if (month < 1 || month > 12) return 0;
    return DateTime(year, month + 1, 0).day;
  }

  /// Check if year is leap year
  static bool isLeapYear(int year) {
    return (year % 4 == 0) && (year % 100 != 0 || year % 400 == 0);
  }

  /// Get age range category for analytics
  static String getAgeCategory(int age) {
    if (age < 18) return 'Under 18';
    if (age < 25) return '18-24';
    if (age < 35) return '25-34';
    if (age < 45) return '35-44';
    if (age < 55) return '45-54';
    if (age < 65) return '55-64';
    return '65+';
  }

  /// Format duration in human readable format
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }
}