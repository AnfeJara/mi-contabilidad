# Mi Contabilidad 💰

App móvil de control de finanzas personales desarrollada en Flutter con Firebase como backend. Permite registrar ingresos, gastos y deudas, visualizar el balance mensual y llevar un seguimiento del presupuesto por categoría.

---

## Funcionalidades

- **Dashboard** — Balance neto del mes, totales de ingresos y gastos, gráfica de torta por categoría y barras de los últimos 6 meses
- **Transacciones** — Lista en tiempo real con filtros por fecha y categoría, agregar y eliminar transacciones
- **Presupuesto** — Seguimiento del gasto por categoría con barra de progreso y edición de límites
- **Categorías** — Gestión de categorías de ingresos y gastos con ícono y color personalizados

---

## Tech Stack

| Tecnología | Uso |
|---|---|
| Flutter + Dart | Framework principal |
| Firebase Firestore | Base de datos en tiempo real |
| Firebase Auth (Anónimo) | Identificación del usuario sin login |
| Provider | Manejo de estado |
| fl_chart | Gráficas (pie chart y bar chart) |
| Material Design 3 | UI y componentes visuales |

---

## Estructura del proyecto

```
lib/
├── main.dart
├── firebase_options.dart
├── models/
│   ├── category.dart
│   └── transaction_model.dart
├── repositories/
│   ├── category_repository.dart
│   └── transaction_repository.dart
├── providers/
│   └── finance_provider.dart
├── screens/
│   ├── dashboard_screen.dart
│   ├── transactions_screen.dart
│   ├── budget_screen.dart
│   └── categories_screen.dart
├── widgets/
│   ├── transaction_card.dart
│   ├── add_transaction_sheet.dart
│   └── budget_progress_card.dart
└── utils/
    └── formatters.dart
```

---

## Conceptos aplicados

- `StatelessWidget` en todas las pantallas y widgets
- `StreamBuilder` para datos en tiempo real desde Firestore
- `FutureBuilder` para cálculos y resúmenes asincrónicos
- `Provider` + `ChangeNotifier` para manejo de estado global
- Patrón Repository para separar la lógica de acceso a datos

---

## Configuración

1. Clona el repositorio
2. Crea un proyecto en [Firebase Console](https://console.firebase.google.com) con Firestore y Authentication (Anónimo) habilitados
3. Ejecuta `flutterfire configure` para generar `firebase_options.dart`
4. Corre la app con `flutter run`

> La app inserta datos de ejemplo automáticamente en el primer inicio.

---

## Autor

**Andrés Felipe** — Proyecto Final Flutter
