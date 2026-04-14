Write-Host "Creating Flutter Feature-Based MVC Structure..."

$paths = @(
    "lib/core/theme",
    "lib/core/localization",
    "lib/core/widgets",

    "lib/features/auth/model",
    "lib/features/auth/controller",
    "lib/features/auth/view",

    "lib/features/coming_soon/controller",
    "lib/features/coming_soon/view"
)

$files = @(
    "lib/main.dart",

    "lib/core/theme/app_theme.dart",
    "lib/core/localization/translation_service.dart",
    "lib/core/localization/en.dart",
    "lib/core/localization/ar.dart",

    "lib/features/auth/model/login_response.dart",
    "lib/features/auth/controller/login_controller.dart",
    "lib/features/auth/view/login_page.dart",

    "lib/features/coming_soon/controller/coming_soon_controller.dart",
    "lib/features/coming_soon/view/coming_soon_page.dart"
)

# Create folders
foreach ($path in $paths) {
    if (!(Test-Path $path)) {
        New-Item -ItemType Directory -Path $path | Out-Null
        Write-Host "Created folder: $path"
    }
}

# Create empty files
foreach ($file in $files) {
    if (!(Test-Path $file)) {
        New-Item -ItemType File -Path $file | Out-Null
        Write-Host "Created file: $file"
    }
}

Write-Host "Structure creation completed successfully."
Write-Host "You can now paste the Flutter code step by step."
