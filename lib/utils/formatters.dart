/// Utilitaires de formatage pour l'app
import 'dart:math' as math;

class Formatters {
  // ─── Date & Time ──────────────────────────────────────────────────
  /// Formate un DateTime en heure (HH:mm)
  static String formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Formate un DateTime en date avec jour/mois
  static String formatDate(DateTime dateTime) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (dateTime.year == today.year &&
        dateTime.month == today.month &&
        dateTime.day == today.day) {
      return 'Aujourd\'hui';
    }

    if (dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day) {
      return 'Hier';
    }

    // Format: 25 Dec
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = _monthName(dateTime.month);
    return '$day $month';
  }

  /// Formate un DateTime en date/heure complète
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} à ${formatTime(dateTime)}';
  }

  /// Formate la durée d'un appel (mm:ss ou ss)
  static String formatCallDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    }
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  /// Formate la durée en format HH:mm:ss
  static String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    final hStr = hours.toString().padLeft(2, '0');
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = secs.toString().padLeft(2, '0');

    if (hours == 0) {
      return '$mStr:$sStr';
    }
    return '$hStr:$mStr:$sStr';
  }

  /// Calcule les heures restantes pour un statut (48h expiration)
  static double calculateHoursRemaining(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    final hoursElapsed = difference.inHours;
    final remainingMinutes = 60 - (difference.inMinutes % 60);

    const totalHours = 48;
    final hoursRemaining = totalHours - hoursElapsed;
    final fractionRemaining = remainingMinutes / 60;

    return (hoursRemaining + fractionRemaining).clamp(0, 48).toDouble();
  }

  // ─── Numbers ──────────────────────────────────────────────────────
  /// Formate un nombre avec séparateurs de milliers
  static String formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );
  }

  /// Formate un nombre avec un maximum de décimales
  static String formatDecimal(double number, {int decimals = 2}) {
    return number.toStringAsFixed(decimals);
  }

  // ─── Phone & Email ────────────────────────────────────────────────
  /// Formate un numéro de téléphone
  /// Exemple: +237 6XX XXX XXX
  static String formatPhoneNumber(String phone) {
    if (phone.length < 4) return phone;
    // Masquer les chiffres du milieu
    return '${phone.substring(0, 4)} ${phone.substring(4, 7)} ${phone.substring(7)}';
  }

  /// Masque partiellement un email
  /// Exemple: t***@gmail.com
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;

    final username = parts[0];
    final domain = parts[1];

    if (username.length <= 2) {
      return '$username@$domain';
    }

    final masked =
        username[0] + '*' * (username.length - 2) + username[username.length - 1];
    return '$masked@$domain';
  }

  // ─── Text ────────────────────────────────────────────────────────
  /// Tronque un texte avec "..."
  static String truncate(String text, {int length = 50, String ellipsis = '...'}) {
    if (text.length <= length) return text;
    return '${text.substring(0, length)}$ellipsis';
  }

  /// Capitalise la première lettre
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Formate un nom pour l'affichage
  static String formatName(String name) {
    return name
        .split(' ')
        .map((word) => capitalize(word.toLowerCase()))
        .join(' ');
  }

  /// Génère les initiales d'un nom
  static String getInitials(String name) {
    return name
        .split(' ')
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
  }

  // ─── File Size ────────────────────────────────────────────────────
  /// Formate une taille de fichier en format lisible
  static String formatFileSize(int bytes) {
    const List<String> sizes = ['B', 'KB', 'MB', 'GB'];
    if (bytes <= 0) return '0 B';

    final index = (math.log(bytes) / math.log(1024)).floor();
    final value = bytes / math.pow(1024, index).toDouble();

    return '${value.toStringAsFixed(2)} ${sizes[index]}';
  }

  // ─── Helpers ──────────────────────────────────────────────────────
  static String _monthName(int month) {
    const months = [
      'Jan',
      'Fév',
      'Mar',
      'Avr',
      'Mai',
      'Jun',
      'Jul',
      'Aoû',
      'Sep',
      'Oct',
      'Nov',
      'Déc',
    ];
    return months[month - 1];
  }
}
