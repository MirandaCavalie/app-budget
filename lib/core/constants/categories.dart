class AppCategory {
  final String id;
  final String nameEs;
  final String nameEn;
  final String icon;
  final String color;

  const AppCategory({
    required this.id,
    required this.nameEs,
    required this.nameEn,
    required this.icon,
    required this.color,
  });
}

const List<AppCategory> defaultCategories = [
  AppCategory(
    id: 'food',
    nameEs: 'Alimentacion',
    nameEn: 'Food',
    icon: 'restaurant',
    color: '#FF6B6B',
  ),
  AppCategory(
    id: 'transport',
    nameEs: 'Transporte',
    nameEn: 'Transport',
    icon: 'directions_car',
    color: '#4ECDC4',
  ),
  AppCategory(
    id: 'entertainment',
    nameEs: 'Entretenimiento',
    nameEn: 'Entertainment',
    icon: 'movie',
    color: '#45B7D1',
  ),
  AppCategory(
    id: 'health',
    nameEs: 'Salud',
    nameEn: 'Health',
    icon: 'local_hospital',
    color: '#96CEB4',
  ),
  AppCategory(
    id: 'education',
    nameEs: 'Educacion',
    nameEn: 'Education',
    icon: 'school',
    color: '#FFEAA7',
  ),
  AppCategory(
    id: 'shopping',
    nameEs: 'Compras',
    nameEn: 'Shopping',
    icon: 'shopping_bag',
    color: '#DDA0DD',
  ),
  AppCategory(
    id: 'services',
    nameEs: 'Servicios',
    nameEn: 'Services',
    icon: 'build',
    color: '#98D8C8',
  ),
  AppCategory(
    id: 'housing',
    nameEs: 'Vivienda',
    nameEn: 'Housing',
    icon: 'home',
    color: '#F7DC6F',
  ),
  AppCategory(
    id: 'personal',
    nameEs: 'Personal',
    nameEn: 'Personal',
    icon: 'person',
    color: '#BB8FCE',
  ),
  AppCategory(
    id: 'savings',
    nameEs: 'Ahorro',
    nameEn: 'Savings',
    icon: 'savings',
    color: '#82E0AA',
  ),
  AppCategory(
    id: 'income',
    nameEs: 'Ingresos',
    nameEn: 'Income',
    icon: 'attach_money',
    color: '#58D68D',
  ),
  AppCategory(
    id: 'yape_plin',
    nameEs: 'Yape/Plin',
    nameEn: 'Yape/Plin',
    icon: 'phone_android',
    color: '#7B2D8E',
  ),
  AppCategory(
    id: 'subscriptions',
    nameEs: 'Suscripciones',
    nameEn: 'Subscriptions',
    icon: 'autorenew',
    color: '#E74C3C',
  ),
];
