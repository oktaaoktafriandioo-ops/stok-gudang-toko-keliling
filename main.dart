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
  // ==========================================
  // FITUR MANAJEMEN BARANG
  // ANGGOTA 2
  // ==========================================

  void _productDialog([Product? old]) {
    final name = TextEditingController(text: old?.name ?? '');
    final brand = TextEditingController(text: old?.brand ?? '');
    final unit = TextEditingController(text: old?.unit ?? 'Dus');
    final stock = TextEditingController(
      text: old?.stock.toString() ?? '0',
    );
    final min = TextEditingController(
      text: old?.minimum.toString() ?? '5',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(old == null ? 'Tambah Barang' : 'Ubah Barang'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(name, 'Nama barang'),
              _field(brand, 'Merek'),
              _field(unit, 'Satuan'),
              _field(stock, 'Stok awal', number: true),
              _field(min, 'Batas minimum', number: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  brand.text.trim().isEmpty) {
                return;
              }

              final s = int.tryParse(stock.text) ?? 0;
              final m = int.tryParse(min.text) ?? 0;

              if (s < 0 || m < 0) return;

              setState(() {
                if (old == null) {
                  products.add(
                    Product(
                      id: DateTime.now()
                          .microsecondsSinceEpoch
                          .toString(),
                      name: name.text.trim(),
                      brand: brand.text.trim(),
                      unit: unit.text.trim().isEmpty
                          ? 'Unit'
                          : unit.text.trim(),
                      stock: s,
                      minimum: m,
                    ),
                  );
                } else {
                  old.name = name.text.trim();
                  old.brand = brand.text.trim();
                  old.unit = unit.text.trim();
                  old.stock = s;
                  old.minimum = m;
                }
              });

              _save();
              Navigator.pop(ctx);
              _snack('Data barang disimpan');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FORM INPUT BARANG
  // ==========================================

  Widget _field(
    TextEditingController c,
    String label, {
    bool number = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: number
              ? TextInputType.number
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );

  // ==========================================
  // HALAMAN DATA BARANG
  // ==========================================

  Widget _products() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Data Barang',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: navy,
                ),
              ),
            ),
            Text(
              '${products.length} item',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
      Expanded(
        child: products.isEmpty
            ? const Center(child: Text('Belum ada barang'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                children: products.map(_productTile).toList(),
              ),
      ),
    ],
  );

  // ==========================================
  // KARTU DATA BARANG
  // ==========================================

  Widget _productTile(Product p) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    child: ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1FC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.local_drink_outlined,
          color: blue,
        ),
      ),
      title: Text(
        p.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${p.brand} • ${p.unit}\nBatas minimum: ${p.minimum}',
        style: const TextStyle(height: 1.5),
      ),
      isThreeLine: true,
      trailing: PopupMenuButton<String>(
        onSelected: (v) {
          if (v == 'edit') {
            _productDialog(p);
          } else {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Hapus barang?'),
                content: Text('Data ${p.name} akan dihapus.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () {
                      setState(() => products.remove(p));
                      _save();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            );
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'edit',
            child: Text('Ubah'),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Text('Hapus'),
          ),
        ],
      ),
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(p.name),
          content: Text(
            'Merek: ${p.brand}\n'
            'Stok tersedia: ${p.stock} ${p.unit}\n'
            'Batas minimum: ${p.minimum} ${p.unit}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    ),
  );

  // ==========================================
  // FITUR TRANSAKSI
  // ANGGOTA 3
  // ==========================================

  void _transactionDialog(String type) {
    if (products.isEmpty) {
      _snack('Tambahkan barang terlebih dahulu');
      return;
    }

    Product selected = products.first;

    final qty = TextEditingController(text: '1');
    final note = TextEditingController();

    DateTime date = DateTime.now();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(
                type == 'Masuk'
                    ? 'Catat Barang Masuk'
                    : 'Catat Barang Keluar',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pilih barang'),
                    const SizedBox(height: 6),

                    DropdownButtonFormField<Product>(
                      initialValue: selected,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Pilih barang',
                      ),
                      items: products.map((product) {
                        return DropdownMenuItem<Product>(
                          value: product,
                          child: Text(
                            '${product.name} • Stok ${product.stock}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selected = value);
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    _field(qty, 'Jumlah', number: true),
                    _field(note, 'Keterangan (opsional)'),

                    TextButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          setDialogState(() => date = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(dateFmt.format(date)),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),

                FilledButton(
                  onPressed: () async {
                    final quantity =
                        int.tryParse(qty.text.trim()) ?? 0;

                    if (quantity <= 0) {
                      _snack('Jumlah harus lebih dari 0');
                      return;
                    }

                    if (type == 'Keluar' &&
                        quantity > selected.stock) {
                      _snack(
                        'Stok tidak mencukupi. '
                        'Stok tersedia ${selected.stock} ${selected.unit}.',
                      );
                      return;
                    }

                    setState(() {
                      selected.stock +=
                          type == 'Masuk' ? quantity : -quantity;

                      transactions.insert(
                        0,
                        StockTx(
                          id: DateTime.now()
                              .microsecondsSinceEpoch
                              .toString(),
                          productId: selected.id,
                          productName: selected.name,
                          type: type,
                          quantity: quantity,
                          date: date,
                          note: note.text.trim(),
                        ),
                      );
                    });

                    await _save();

                    if (!mounted) return;

                    Navigator.of(dialogContext).pop();

                    _snack(
                      'Transaksi barang $type berhasil disimpan',
                    );
                  },
                  child: const Text('Simpan Transaksi'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      qty.dispose();
      note.dispose();
    });
  }
