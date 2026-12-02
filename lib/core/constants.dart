import 'package:flutter/material.dart';

const int reminderHour = 18;
const int budgetWarningPercent = 80;
const int budgetExceededPercent = 100;
const int categoryNameMaxLength = 20;
const int transactionNoteMaxLength = 200;
const List<String> receiptTotalKeywords = [
  'GRAND TOTAL',
  'TOTAL BAYAR',
  'TOTAL BELANJA',
  'TOTAL',
  'JUMLAH',
  'TAGIHAN',
];
const List<String> receiptExcludedKeywords = [
  'SUBTOTAL',
  'SUB TOTAL',
  'TOTAL ITEM',
  'TOTAL QTY',
  'TOTAL HEMAT',
];
const int receiptContinuationLineLimit = 2;
const int receiptMinimumAmount = 1;
const int receiptMaximumAmount = 999999999;

const List<String> categoryIcons = [
  'restaurant',
  'directions_car',
  'shopping_bag',
  'receipt',
  'movie',
  'more_horiz',
  'payments',
  'card_giftcard',
  'school',
  'home',
  'local_hospital',
  'flight',
  'sports_soccer',
  'pets',
  'phone_android',
  'wifi',
  'fitness_center',
  'coffee',
  'local_grocery_store',
  'savings',
];

const Map<String, Color> categoryColors = {
  'orange': Colors.orange,
  'blue': Colors.blue,
  'pink': Colors.pink,
  'red': Colors.red,
  'purple': Colors.purple,
  'grey': Colors.grey,
  'green': Colors.green,
  'teal': Colors.teal,
};

const Map<String, String> categoryIconLabels = {
  'restaurant': 'Makanan',
  'directions_car': 'Mobil',
  'shopping_bag': 'Belanja',
  'receipt': 'Tagihan',
  'movie': 'Hiburan',
  'more_horiz': 'Lainnya',
  'payments': 'Pembayaran',
  'card_giftcard': 'Hadiah',
  'school': 'Pendidikan',
  'home': 'Rumah',
  'local_hospital': 'Kesehatan',
  'flight': 'Perjalanan',
  'sports_soccer': 'Olahraga',
  'pets': 'Hewan peliharaan',
  'phone_android': 'Ponsel',
  'wifi': 'Internet',
  'fitness_center': 'Kebugaran',
  'coffee': 'Kopi',
  'local_grocery_store': 'Belanja bahan pangan',
  'savings': 'Tabungan',
};

const Map<String, String> categoryColorLabels = {
  'orange': 'Jingga',
  'blue': 'Biru',
  'pink': 'Merah muda',
  'red': 'Merah',
  'purple': 'Ungu',
  'grey': 'Abu-abu',
  'green': 'Hijau',
  'teal': 'Toska',
};

const Map<String, IconData> categoryIconData = {
  'restaurant': Icons.restaurant,
  'directions_car': Icons.directions_car,
  'shopping_bag': Icons.shopping_bag,
  'receipt': Icons.receipt,
  'movie': Icons.movie,
  'more_horiz': Icons.more_horiz,
  'payments': Icons.payments,
  'card_giftcard': Icons.card_giftcard,
  'school': Icons.school,
  'home': Icons.home,
  'local_hospital': Icons.local_hospital,
  'flight': Icons.flight,
  'sports_soccer': Icons.sports_soccer,
  'pets': Icons.pets,
  'phone_android': Icons.phone_android,
  'wifi': Icons.wifi,
  'fitness_center': Icons.fitness_center,
  'coffee': Icons.coffee,
  'local_grocery_store': Icons.local_grocery_store,
  'savings': Icons.savings,
};
