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
  // ==========================================
  // BUILD UTAMA APLIKASI
  // ANGGOTA 1
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STOK GUDANG',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                  Text(
                    'Toko Keliling.Id',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: IndexedStack(
        index: tab,
        children: [
          _dashboard(),
          _products(),
          _history(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) {
          setState(() => tab = v);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Barang',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
        ],
      ),

      floatingActionButton: tab == 1
          ? FloatingActionButton.extended(
              onPressed: () => _productDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Barang'),
            )
          : null,
    );
  }

  // ==========================================
  // DASHBOARD
  // ANGGOTA 1
  // ==========================================

  Widget _dashboard() => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),

        const Text(
          'Ringkasan persediaan gudang minuman',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 18),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _stat(
              'Jenis Barang',
              products.length.toString(),
              Icons.category,
              blue,
            ),

            _stat(
              'Total Stok',
              totalStock.toString(),
              Icons.warehouse,
              Colors.teal,
            ),

            _stat(
              'Barang Masuk',
              transactions
                  .where((t) => t.type == 'Masuk')
                  .fold(0, (a, b) => a + b.quantity)
                  .toString(),
              Icons.south_west,
              Colors.green,
            ),

            _stat(
              'Barang Keluar',
              transactions
                  .where((t) => t.type == 'Keluar')
                  .fold(0, (a, b) => a + b.quantity)
                  .toString(),
              Icons.north_east,
              Colors.deepOrange,
            ),
          ],
        ),

        const SizedBox(height: 16),

        if (lowStock > 0)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.deepOrange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$lowStock barang mencapai batas stok minimum',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8A4300),
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aksi Cepat',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            TextButton(
              onPressed: () => setState(() => tab = 1),
              child: const Text('Lihat barang'),
            ),
          ],
        ),

        Row(
          children: [
            Expanded(
              child: _action(
                'Barang Masuk',
                Icons.add_circle_outline,
                Colors.green,
                () => _transactionDialog('Masuk'),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _action(
                'Barang Keluar',
                Icons.remove_circle_outline,
                Colors.deepOrange,
                () => _transactionDialog('Keluar'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const Text(
          'Stok Barang',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),

        const SizedBox(height: 8),

        ...products.take(5).map(_productTile),

        if (products.isEmpty)
          const Text('Belum ada data barang.'),
      ],
    ),
  );

  // ==========================================
  // KARTU RINGKASAN DASHBOARD
  // ANGGOTA 1
  // ==========================================

  Widget _stat(
    String title,
    String value,
    IconData icon,
    Color color,
  ) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),

            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),

            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      );

  // ==========================================
  // TOMBOL AKSI CEPAT
  // ANGGOTA 1
  // ==========================================

  Widget _action(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 7),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );

  // ==========================================
  // RIWAYAT TRANSAKSI
  // ANGGOTA 3
  // ==========================================

  Widget _history() => Column(
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Riwayat Transaksi',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: navy,
            ),
          ),
        ),
      ),

      Expanded(
        child: transactions.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 54,
                      color: Colors.black26,
                    ),

                    SizedBox(height: 10),

                    Text(
                      'Belum ada transaksi',
                      style: TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: transactions.length,

                itemBuilder: (ctx, i) {
                  final t = transactions[i];
                  final masuk = t.type == 'Masuk';

                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: masuk
                            ? const Color(0xFFE5F5EB)
                            : const Color(0xFFFFEDE5),

                        child: Icon(
                          masuk
                              ? Icons.south_west
                              : Icons.north_east,

                          color: masuk
                              ? Colors.green
                              : Colors.deepOrange,
                        ),
                      ),

                      title: Text(
                        t.productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Text(
                        '${t.type} • ${dateFmt.format(t.date)}'
                        '${t.note.isNotEmpty ? '\n${t.note}' : ''}',
                      ),

                      isThreeLine: t.note.isNotEmpty,

                      trailing: Text(
                        '${masuk ? '+' : '−'}${t.quantity}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: masuk
                              ? Colors.green
                              : Colors.deepOrange,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    ],
  );
}
