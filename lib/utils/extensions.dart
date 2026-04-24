import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'formatters.dart';
import 'validators.dart';

// ─── String Extensions ────────────────────────────────────────────
extension StringExtension on String {
  /// Capitalise la première lettre
  String get capitalize => isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : this;

  /// Convertit en titre (première lettre de chaque mot)
  String get toTitle =>
      split(' ').map((word) => word.capitalize).join(' ');

  /// Supprime les espaces inutiles
  String get cleanWhitespace => replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Inverse la chaîne
  String get reverse => split('').reversed.join();

  /// Vérifie si c'est un nombre
  bool get isNumeric => Validators.isNumeric(this);

  /// Vérifie si c'est un email valide
  bool get isValidEmail => Validators.isValidEmail(this);

  /// Vérifie si c'est un téléphone camerounais valide
  bool get isValidCameroonPhone => Validators.isValidCameroonPhone(this);

  /// Vérifie si c'est une URL valide
  bool get isValidUrl => Validators.isValidUrl(this);

  /// Tronque la chaîne
  String truncate(int length) => Formatters.truncate(this, length: length);

  /// Formate comme nom complet
  String get formatAsName => Formatters.formatName(this);

  /// Obtient les initiales
  String get getInitials => Formatters.getInitials(this);

  /// Masque un email
  String get maskEmail => Formatters.maskEmail(this);

  /// Formate comme numéro de téléphone
  String get formatAsPhoneNumber => Formatters.formatPhoneNumber(this);
}

// ─── DateTime Extensions ──────────────────────────────────────────
extension DateTimeExtension on DateTime {
  /// Vérifie si c'est aujourd'hui
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Vérifie si c'est hier
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Vérifie si c'est dans le passé
  bool get isPast => isBefore(DateTime.now());

  /// Vérifie si c'est dans le futur
  bool get isFuture => isAfter(DateTime.now());

  /// Formate l'heure (HH:mm)
  String get formattedTime => Formatters.formatTime(this);

  /// Formate la date
  String get formattedDate => Formatters.formatDate(this);

  /// Formate la date/heure complète
  String get formattedDateTime => Formatters.formatDateTime(this);

  /// Obtient l'âge
  int get age {
    final now = DateTime.now();
    var age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }

  /// Obtient le jour de la semaine en français
  String get dayOfWeekFr {
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche'
    ];
    return days[weekday - 1];
  }

  /// Obtient le mois en français
  String get monthNameFr {
    const months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];
    return months[month - 1];
  }

  /// Différence en jours avec maintenant
  int get daysAgo {
    final diff = DateTime.now().difference(this).inDays;
    return diff.abs();
  }

  /// Différence en heures avec maintenant
  int get hoursAgo {
    final diff = DateTime.now().difference(this).inHours;
    return diff.abs();
  }

  /// Différence en minutes avec maintenant
  int get minutesAgo {
    final diff = DateTime.now().difference(this).inMinutes;
    return diff.abs();
  }
}

// ─── Duration Extensions ──────────────────────────────────────────
extension DurationExtension on Duration {
  /// Formate la durée (mm:ss)
  String get formatted => Formatters.formatDuration(inSeconds);

  /// Formate pour les appels (mm:ss ou ss)
  String get formattedForCall => Formatters.formatCallDuration(inSeconds);

  /// Vérifie si la durée est plus de X minutes
  bool isMoreThan(int minutes) => inMinutes > minutes;

  /// Vérifie si la durée est moins de X minutes
  bool isLessThan(int minutes) => inMinutes < minutes;
}

// ─── int Extensions ───────────────────────────────────────────────
extension IntExtension on int {
  /// Formate le nombre avec séparateurs
  String get formatted => Formatters.formatNumber(this);

  /// Formate une durée en secondes (HH:mm:ss)
  String get formattedDuration => Formatters.formatDuration(this);

  /// Formate une durée d'appel (mm:ss ou ss)
  String get formattedCallDuration => Formatters.formatCallDuration(this);

  /// Formate une taille de fichier
  String get formattedFileSize => Formatters.formatFileSize(this);

  /// Crée une Duration
  Duration get duration => Duration(seconds: this);

  /// Vérifie si c'est pair
  bool get isEven => this % 2 == 0;

  /// Vérifie si c'est impair
  bool get isOdd => this % 2 != 0;
}

// ─── double Extensions ────────────────────────────────────────────
extension DoubleExtension on double {
  /// Formate le nombre avec X décimales
  String formatted({int decimals = 2}) =>
      Formatters.formatDecimal(this, decimals: decimals);

  /// Arrondit à X décimales
  double roundTo(int decimals) {
    final factor = math.pow(10.0, decimals).toInt();
    return (this * factor).round() / factor;
  }
}

// ─── List Extensions ──────────────────────────────────────────────
extension ListExtension<T> on List<T> {
  /// Obtient l'élément ou null
  T? getOrNull(int index) => index >= 0 && index < length ? this[index] : null;

  /// Crée des chunks
  List<List<T>> chunks(int size) {
    final List<List<T>> chunks = [];
    for (var i = 0; i < length; i += size) {
      chunks.add(sublist(i, i + size > length ? length : i + size));
    }
    return chunks;
  }

  /// Vérifie si deux listes sont identiques
  bool deepEquals(List<T> other) {
    if (length != other.length) return false;
    for (int i = 0; i < length; i++) {
      if (this[i] != other[i]) return false;
    }
    return true;
  }
}

// ─── BuildContext Extensions ──────────────────────────────────────
extension BuildContextExtension on BuildContext {
  /// Affiche un SnackBar
  void showSnackBar(String message, {Duration duration = const Duration(seconds: 2)}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
      ),
    );
  }

  /// Affiche une alerte
  Future<void> showAlert(
    String title,
    String message, {
    String buttonText = 'OK',
  }) {
    return showDialog(
      context: this,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  /// Obtient la taille de l'écran
  Size get screenSize => MediaQuery.of(this).size;

  /// Obtient la largeur de l'écran
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Obtient la hauteur de l'écran
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Vérifie si l'écran est en mode portrait
  bool get isPortrait => MediaQuery.of(this).orientation == Orientation.portrait;

  /// Vérifie si l'écran est en mode paysage
  bool get isLandscape =>
      MediaQuery.of(this).orientation == Orientation.landscape;

  /// Obtient le padding du clavier
  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;

  /// Obtient le device pixel ratio
  double get devicePixelRatio => MediaQuery.of(this).devicePixelRatio;
}
