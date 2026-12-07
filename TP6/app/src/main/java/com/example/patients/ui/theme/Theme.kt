package com.example.patients.ui.theme

import android.os.Build
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext

@Composable
fun PatientsTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    dynamicColor: Boolean = false,
    content: @Composable () -> Unit
) {
    val colorScheme = when {
        dynamicColor && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
            val context = LocalContext.current
            if (darkTheme) {
                androidx.compose.material3.dynamicDarkColorScheme(context)
            } else {
                androidx.compose.material3.dynamicLightColorScheme(context)
            }
        }
        darkTheme -> darkColorScheme(
            primary = androidx.compose.ui.graphics.Color(0xFF8FD9CF),
            onPrimary = androidx.compose.ui.graphics.Color(0xFF003735),
            secondary = androidx.compose.ui.graphics.Color(0xFFFFB59F),
            onSecondary = androidx.compose.ui.graphics.Color(0xFF5B1907),
            tertiaryContainer = androidx.compose.ui.graphics.Color(0xFF503B13),
            onTertiaryContainer = androidx.compose.ui.graphics.Color(0xFFF3D99B),
            background = androidx.compose.ui.graphics.Color(0xFF101A19),
            surface = androidx.compose.ui.graphics.Color(0xFF172321),
            onSurface = androidx.compose.ui.graphics.Color(0xFFE0E9E6),
            surfaceVariant = androidx.compose.ui.graphics.Color(0xFF293936),
            onSurfaceVariant = androidx.compose.ui.graphics.Color(0xFFB7C9C4),
            outline = androidx.compose.ui.graphics.Color(0xFF829792),
            outlineVariant = androidx.compose.ui.graphics.Color(0xFF3B4D49)
        )
        else -> lightColorScheme(
            primary = androidx.compose.ui.graphics.Color(0xFF155E63),
            onPrimary = androidx.compose.ui.graphics.Color(0xFFFFFFFF),
            secondary = androidx.compose.ui.graphics.Color(0xFFB85235),
            onSecondary = androidx.compose.ui.graphics.Color(0xFFFFFFFF),
            secondaryContainer = androidx.compose.ui.graphics.Color(0xFFF9DED4),
            onSecondaryContainer = androidx.compose.ui.graphics.Color(0xFF4A1A0B),
            tertiaryContainer = androidx.compose.ui.graphics.Color(0xFFFFE6B5),
            onTertiaryContainer = androidx.compose.ui.graphics.Color(0xFF382400),
            background = androidx.compose.ui.graphics.Color(0xFFF3F6F2),
            surface = androidx.compose.ui.graphics.Color(0xFFFFFFFF),
            onSurface = androidx.compose.ui.graphics.Color(0xFF1A2C2B),
            surfaceVariant = androidx.compose.ui.graphics.Color(0xFFE4ECE8),
            onSurfaceVariant = androidx.compose.ui.graphics.Color(0xFF475E5B),
            outline = androidx.compose.ui.graphics.Color(0xFF7C928D),
            outlineVariant = androidx.compose.ui.graphics.Color(0xFFCAD7D2)
        )
    }

    MaterialTheme(
        colorScheme = colorScheme,
        content = content
    )
}
