@echo off
REM ============================================================================
REM Script de création de la structure du projet Flutter - Application Messagerie
REM ============================================================================
REM Ce script crée automatiquement tous les dossiers et fichiers nécessaires
REM ============================================================================

setlocal enabledelayedexpansion

REM Définir le répertoire du projet
set PROJECT_DIR=c:\Users\user\AndroidStudioProjects\projet1

REM Vérifier si le répertoire du projet existe
if not exist "%PROJECT_DIR%" (
    echo ❌ ERREUR: Le répertoire "%PROJECT_DIR%" n'existe pas!
    pause
    exit /b 1
)

echo ============================================================================
echo  🚀 Création de la structure du projet Flutter
echo ============================================================================
echo.
echo 📁 Répertoire cible: %PROJECT_DIR%
echo.

REM Changer vers le répertoire du projet
cd /d "%PROJECT_DIR%"

REM ============================================================================
REM CRÉER LES DOSSIERS
REM ============================================================================
echo ⏳ Création des dossiers...
echo.

mkdir lib\models 2>nul
echo ✓ Dossier créé: lib\models

mkdir lib\screens 2>nul
echo ✓ Dossier créé: lib\screens

mkdir lib\widgets 2>nul
echo ✓ Dossier créé: lib\widgets

mkdir lib\services 2>nul
echo ✓ Dossier créé: lib\services

mkdir lib\constants 2>nul
echo ✓ Dossier créé: lib\constants

mkdir lib\providers 2>nul
echo ✓ Dossier créé: lib\providers

mkdir lib\utils 2>nul
echo ✓ Dossier créé: lib\utils

mkdir lib\theme 2>nul
echo ✓ Dossier créé: lib\theme

mkdir assets\images 2>nul
echo ✓ Dossier créé: assets\images

mkdir assets\icons 2>nul
echo ✓ Dossier créé: assets\icons

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - MODELS (6 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers MODELS...
echo.

type nul > lib\models\user_model.dart
echo ✓ Fichier créé: lib\models\user_model.dart

type nul > lib\models\message_model.dart
echo ✓ Fichier créé: lib\models\message_model.dart

type nul > lib\models\conversation_model.dart
echo ✓ Fichier créé: lib\models\conversation_model.dart

type nul > lib\models\call_model.dart
echo ✓ Fichier créé: lib\models\call_model.dart

type nul > lib\models\status_model.dart
echo ✓ Fichier créé: lib\models\status_model.dart

type nul > lib\models\group_model.dart
echo ✓ Fichier créé: lib\models\group_model.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - SCREENS (9 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers SCREENS...
echo.

type nul > lib\screens\splash_screen.dart
echo ✓ Fichier créé: lib\screens\splash_screen.dart

type nul > lib\screens\auth_screen.dart
echo ✓ Fichier créé: lib\screens\auth_screen.dart

type nul > lib\screens\otp_screen.dart
echo ✓ Fichier créé: lib\screens\otp_screen.dart

type nul > lib\screens\home_screen.dart
echo ✓ Fichier créé: lib\screens\home_screen.dart

type nul > lib\screens\chat_screen.dart
echo ✓ Fichier créé: lib\screens\chat_screen.dart

type nul > lib\screens\calls_screen.dart
echo ✓ Fichier créé: lib\screens\calls_screen.dart

type nul > lib\screens\status_screen.dart
echo ✓ Fichier créé: lib\screens\status_screen.dart

type nul > lib\screens\profile_screen.dart
echo ✓ Fichier créé: lib\screens\profile_screen.dart

type nul > lib\screens\call_screen.dart
echo ✓ Fichier créé: lib\screens\call_screen.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - WIDGETS (8 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers WIDGETS...
echo.

type nul > lib\widgets\chat_bubble.dart
echo ✓ Fichier créé: lib\widgets\chat_bubble.dart

type nul > lib\widgets\user_avatar.dart
echo ✓ Fichier créé: lib\widgets\user_avatar.dart

type nul > lib\widgets\message_input_field.dart
echo ✓ Fichier créé: lib\widgets\message_input_field.dart

type nul > lib\widgets\conversation_tile.dart
echo ✓ Fichier créé: lib\widgets\conversation_tile.dart

type nul > lib\widgets\call_tile.dart
echo ✓ Fichier créé: lib\widgets\call_tile.dart

type nul > lib\widgets\status_tile.dart
echo ✓ Fichier créé: lib\widgets\status_tile.dart

type nul > lib\widgets\bottom_nav_bar.dart
echo ✓ Fichier créé: lib\widgets\bottom_nav_bar.dart

type nul > lib\widgets\custom_app_bar.dart
echo ✓ Fichier créé: lib\widgets\custom_app_bar.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - SERVICES (5 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers SERVICES...
echo.

type nul > lib\services\auth_service.dart
echo ✓ Fichier créé: lib\services\auth_service.dart

type nul > lib\services\chat_service.dart
echo ✓ Fichier créé: lib\services\chat_service.dart

type nul > lib\services\call_service.dart
echo ✓ Fichier créé: lib\services\call_service.dart

type nul > lib\services\user_service.dart
echo ✓ Fichier créé: lib\services\user_service.dart

type nul > lib\services\storage_service.dart
echo ✓ Fichier créé: lib\services\storage_service.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - CONSTANTS (3 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers CONSTANTS...
echo.

type nul > lib\constants\app_colors.dart
echo ✓ Fichier créé: lib\constants\app_colors.dart

type nul > lib\constants\app_strings.dart
echo ✓ Fichier créé: lib\constants\app_strings.dart

type nul > lib\constants\app_constants.dart
echo ✓ Fichier créé: lib\constants\app_constants.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - PROVIDERS (4 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers PROVIDERS...
echo.

type nul > lib\providers\auth_provider.dart
echo ✓ Fichier créé: lib\providers\auth_provider.dart

type nul > lib\providers\chat_provider.dart
echo ✓ Fichier créé: lib\providers\chat_provider.dart

type nul > lib\providers\call_provider.dart
echo ✓ Fichier créé: lib\providers\call_provider.dart

type nul > lib\providers\user_provider.dart
echo ✓ Fichier créé: lib\providers\user_provider.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - UTILS (3 fichiers)
REM ============================================================================
echo ⏳ Création des fichiers UTILS...
echo.

type nul > lib\utils\validators.dart
echo ✓ Fichier créé: lib\utils\validators.dart

type nul > lib\utils\formatters.dart
echo ✓ Fichier créé: lib\utils\formatters.dart

type nul > lib\utils\extensions.dart
echo ✓ Fichier créé: lib\utils\extensions.dart

echo.
echo ============================================================================
REM CRÉER LES FICHIERS DART - THEME (1 fichier)
REM ============================================================================
echo ⏳ Création des fichiers THEME...
echo.

type nul > lib\theme\app_theme.dart
echo ✓ Fichier créé: lib\theme\app_theme.dart

echo.
echo ============================================================================
REM RÉSUMÉ FINAL
REM ============================================================================
echo.
echo ✅ ✅ ✅ STRUCTURE CRÉÉE AVEC SUCCÈS! ✅ ✅ ✅
echo.
echo 📊 RÉSUMÉ:
echo    • 10 dossiers créés
echo    • 41 fichiers Dart vides créés
echo.
echo 📁 Structure:
echo    - 6 modèles (models)
echo    - 9 écrans (screens)
echo    - 8 widgets
echo    - 5 services
echo    - 3 constantes
echo    - 4 providers
echo    - 3 utilitaires
echo    - 1 thème
echo.
echo 📂 Tous les fichiers sont maintenant vides et prêts à être remplis!
echo.
echo ============================================================================
pause
