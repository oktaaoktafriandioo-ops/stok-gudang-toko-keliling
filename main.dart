import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const StokApp());
}

const navy = Color(0xFF163A63);
const blue = Color(0xFF246BCE);
const pale = Color(0xFFF3F6FA);

final money = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

final dateFmt = DateFormat('dd MMM yyyy', 'id_ID');

// ==========================================
// MODEL DATA BARANG
// ==========================================

class Product {
  String id, name, brand, unit;
  int stock, minimum;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.unit,
    required this.stock,
    required this.minimum,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'unit': unit,
    'stock': stock,
    'minimum': minimum,
  };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'],
    name: j['name'],
    brand: j['brand'],
    unit: j['unit'],
    stock: j['stock'],
    minimum: j['minimum'],
  );
}

// ==========================================
// MODEL DATA TRANSAKSI
// ==========================================

class StockTx {
  String id, productId, productName, type, note;
  int quantity;
  DateTime date;

  StockTx({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.date,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'productName': productName,
    'type': type,
    'quantity': quantity,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory StockTx.fromJson(Map<String, dynamic> j) => StockTx(
    id: j['id'],
    productId: j['productId'],
    productName: j['productName'],
    type: j['type'],
    quantity: j['quantity'],
    date: DateTime.parse(j['date']),
    note: j['note'] ?? '',
  );
}

// ==========================================
// APLIKASI UTAMA
// ==========================================

class StokApp extends StatelessWidget {
  const StokApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Stok Gudang Toko Keliling.Id',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: pale,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
      ),
    ),
    home: const StokHome(),
  );
}

// ==========================================
// HALAMAN UTAMA
// ==========================================

class StokHome extends StatefulWidget {
  const StokHome({super.key});

  @override
  State<StokHome> createState() => _StokHomeState();
}

class _StokHomeState extends State<StokHome> {

  int tab = 0;
  bool loading = true;

  List<Product> products = [];
  List<StockTx> transactions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ==========================================
  // MEMUAT DATA
  // ==========================================

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();

    final rawP = p.getString('products');
    final rawT = p.getString('transactions');

    if (rawP != null) {
      products = (jsonDecode(rawP) as List)
          .map((e) => Product.fromJson(e))
          .toList();
    } else {
      products = [
        Product(
          id: 'p1',
          name: 'Le Minerale',
          brand: 'Le Minerale',
          unit: 'Dus',
          stock: 35,
          minimum: 10,
        ),
        Product(
          id: 'p2',
          name: 'Aqua 600 ml',
          brand: 'Aqua',
          unit: 'Dus',
          stock: 22,
          minimum: 8,
        ),
        Product(
          id: 'p3',
          name: 'Vit 600 ml',
          brand: 'Vit',
          unit: 'Dus',
          stock: 18,
          minimum: 8,
        ),
        Product(
          id: 'p4',
          name: 'Teh Pucuk Harum',
          brand: 'Pucuk Harum',
          unit: 'Dus',
          stock: 7,
          minimum: 10,
        ),
        Product(
          id: 'p5',
          name: 'Cleo 600 ml',
          brand: 'Cleo',
          unit: 'Dus',
          stock: 14,
          minimum: 6,
        ),
        Product(
          id: 'p6',
          name: 'Ultra Milk',
          brand: 'Ultra',
          unit: 'Dus',
          stock: 12,
          minimum: 5,
        ),
        Product(
          id: 'p7',
          name: 'Pure Life',
          brand: 'Pure Life',
          unit: 'Dus',
          stock: 9,
          minimum: 5,
        ),
        Product(
          id: 'p8',
          name: 'Nipis Madu',
          brand: 'Nipis Madu',
          unit: 'Dus',
          stock: 16,
          minimum: 6,
        ),
      ];
    }

    if (rawT != null) {
      transactions = (jsonDecode(rawT) as List)
          .map((e) => StockTx.fromJson(e))
          .toList();
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ==========================================
  // MENYIMPAN DATA
  // ==========================================

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();

    await p.setString(
      'products',
      jsonEncode(products.map((e) => e.toJson()).toList()),
    );

    await p.setString(
      'transactions',
      jsonEncode(transactions.map((e) => e.toJson()).toList()),
    );
  }

  // ==========================================
  // NOTIFIKASI
  // ==========================================

  void _snack(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // PERHITUNGAN STOK
  // ==========================================

  int get totalStock =>
      products.fold(0, (a, b) => a + b.stock);

  int get lowStock =>
      products.where((p) => p.stock <= p.minimum).length;