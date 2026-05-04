# Mi Pokédex Personal

Flutter app que consume la PokéAPI, guarda favoritos localmente y usa Firebase Firestore en tiempo real.

---

## Jerarquía de Widgets — PokemonDetailScreen

```
PokemonDetailScreen (StatelessWidget)
│
└── FutureBuilder<PokemonModel>               ← espera la respuesta de la API
    │
    └── Scaffold
        │
        └── CustomScrollView
            │
            ├── SliverAppBar (_HeroSliverAppBar)
            │   │
            │   └── FlexibleSpaceBar
            │       │
            │       └── Stack                 ← imagen + overlays superpuestos
            │           ├── Container         (gradiente de fondo por tipo)
            │           ├── Positioned        (círculo decorativo)
            │           └── Column
            │               └── Stack         ← sprite + badge "Ver shiny"
            │                   ├── Container (halo circular)
            │                   ├── Image.network (sprite oficial)
            │                   └── Positioned
            │                       └── Container (badge negro translúcido)
            │
            └── SliverToBoxAdapter (_DetailBody)
                │
                └── Padding
                    └── Column
                        │
                        ├── _SectionTitle "Tipos"
                        ├── Row
                        │   └── _TypeChip × N         ← chips coloreados por tipo
                        │
                        ├── _SectionTitle "Info Física"
                        ├── Row
                        │   ├── Expanded → _InfoCard "Altura"
                        │   ├── Expanded → _InfoCard "Peso"
                        │   └── Expanded → _InfoCard "Exp. Base"
                        │
                        ├── _SectionTitle "Estadísticas Base"
                        └── _StatBar × 6              ← barra de progreso por stat
                            └── Row
                                ├── SizedBox (nombre stat)
                                ├── SizedBox (valor numérico)
                                └── Expanded
                                    └── Stack
                                        ├── Container (fondo gris)
                                        └── FractionallySizedBox (barra coloreada)
                        │
                        ├── _SectionTitle "Habilidades"
                        └── _AbilityRow × N
                            └── Container
                                └── Row
                                    ├── Icon (oculta / visible)
                                    ├── Expanded → Text (nombre)
                                    └── Text? "Oculta" (condicional)
                        │
                        └── _AddToTeamButton
                            └── FutureBuilder<bool>   ← consulta Firestore
                                └── GestureDetector
                                    └── Container (botón con gradiente)
                                        └── Row
                                            ├── Icon (add/remove)
                                            └── Text
```

### Por qué esta estructura

| Decisión | Razón |
|---|---|
| `FutureBuilder` en la raíz | Sin `StatefulWidget` ni `setState`; el widget se reconstruye solo cuando la API responde |
| `CustomScrollView + SliverAppBar` | Permite que la imagen heroica colapse al hacer scroll sin código imperativo |
| `Stack` para imagen + overlay | Superpone el badge "Ver shiny" sobre el sprite sin afectar el layout circundante |
| `FractionallySizedBox` en stats | Ancho porcentual del stat (0–255) sin cálculos de píxeles ni `LayoutBuilder` |
| `_AddToTeamButton` con `FutureBuilder` | Consulta el estado de Firestore de forma declarativa al construir, sin estado local |

---

## Configuración de Firebase (pasos manuales)

### 1. Crear proyecto Firebase

1. Ve a [console.firebase.google.com](https://console.firebase.google.com)
2. Clic en **Añadir proyecto** → ponle nombre (ej. `pokedex-personal`)
3. Desactiva Google Analytics si no lo necesitas → **Crear proyecto**

### 2. Registrar la app Android

1. En el panel del proyecto → **Añadir app** → icono Android
2. **Nombre del paquete**: `com.example.pokedex_personal`
   (debe coincidir con `applicationId` en `android/app/build.gradle`)
3. Descarga `google-services.json`
4. Colócalo en **`android/app/google-services.json`**

### 3. Registrar la app iOS (si aplica)

1. **Añadir app** → icono Apple
2. **Bundle ID**: `com.example.pokedexPersonal`
3. Descarga `GoogleService-Info.plist`
4. Colócalo en **`ios/Runner/GoogleService-Info.plist`** (desde Xcode, arrastrando)

### 4. Habilitar Cloud Firestore

1. En el panel → **Firestore Database** → **Crear base de datos**
2. Elige **Modo de prueba** (para desarrollo)
3. Selecciona la región más cercana (ej. `us-central1`)

### 5. Instalar FlutterFire CLI y generar `firebase_options.dart`

```bash
# Instalar FlutterFire CLI (una sola vez)
dart pub global activate flutterfire_cli

# Autenticarse en Firebase
firebase login

# Generar el archivo (dentro de la carpeta del proyecto)
flutterfire configure --project=TU-PROJECT-ID
```

Esto **sobreescribe** `lib/firebase_options.dart` con los valores reales.

### 6. Añadir google-services plugin (Android)

En `android/build.gradle` (nivel proyecto):
```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.4.2'
  }
}
```

En `android/app/build.gradle` (nivel app), al final:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### 7. Ejecutar la app

```bash
flutter pub get
flutter run
```

---

## Estructura de archivos

```
lib/
├── main.dart
├── firebase_options.dart        ← generado por flutterfire configure
├── models/
│   └── pokemon_model.dart       ← PokemonModel, PokemonListItem, Stats, Types, Abilities
├── services/
│   ├── api_service.dart         ← http + PokéAPI
│   ├── favorites_service.dart   ← shared_preferences
│   └── firestore_service.dart   ← Cloud Firestore (visto + equipo + seeder)
├── screens/
│   ├── home_screen.dart         ← Stack hero + botones de navegación
│   ├── pokedex_screen.dart      ← FutureBuilder + ListView
│   ├── pokemon_detail_screen.dart ← SliverAppBar + stats + habilidades
│   ├── favorites_screen.dart    ← FutureBuilder anidados + shared_preferences
│   └── team_screen.dart         ← StreamBuilder en tiempo real con Firestore
├── utils/
│   └── type_colors.dart         ← mapa tipo → Color
└── widgets/
    └── pokemon_card.dart        ← tarjeta reutilizable en lista
```

## Colecciones Firestore

| Colección | Documento | Campos |
|---|---|---|
| `pokemons_vistos` | `{pokemonId}` | id, name, primaryType, spriteUrl, visitedAt |
| `equipo` | `{pokemonId}` | id, name, primaryType, spriteUrl, slot, addedAt |
