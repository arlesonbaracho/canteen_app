import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'cart_screen.dart';
import 'login_screen.dart'; // 👈 menu principal

class VendorOrderScreen extends StatefulWidget {
  const VendorOrderScreen({super.key});

  @override
  State<VendorOrderScreen> createState() => _VendorOrderScreenState();
}

class _VendorOrderScreenState extends State<VendorOrderScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  Future<void> _showAddItemSheet({String? id, String? name, double? price}) async {
    _nameController.text = name ?? '';
    _priceController.text = price?.toString() ?? '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            id == null ? 'Adicionar Produto' : 'Editar Produto',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF122B9E),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Nome do produto',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.fastfood, color: Color(0xFF122B9E)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Preço (R\$)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.attach_money, color: Color(0xFF122B9E)),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(id == null ? 'Salvar Produto' : 'Atualizar Produto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF122B9E),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final name = _nameController.text.trim();
                final price = double.tryParse(_priceController.text.trim()) ?? 0;

                if (name.isEmpty || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preencha os campos corretamente')),
                  );
                  return;
                }

                if (id == null) {
                  await _firestore.collection('products').add({
                    'name': name,
                    'price': price,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                } else {
                  await _firestore.collection('products').doc(id).update({
                    'name': name,
                    'price': price,
                  });
                }

                _nameController.clear();
                _priceController.clear();
                if (mounted) Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  void _goToCart(List<Map<String, dynamic>> products) {
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum produto adicionado')),
      );
      return;
    }

    final cartItems = products.map<Map<String, dynamic>>((p) {
      return {
        'id': p['id'],
        'name': p['name'],
        'price': p['price'],
        'quantity': 1,
      };
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CartScreen(cartItems: cartItems)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF122B9E);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: blue,
        centerTitle: true,
        title: const Text('Produtos do Vendedor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('products').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fastfood, size: 80, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text(
                    'Nenhum produto cadastrado ainda',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => _showAddItemSheet(),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar Produto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ],
              ),
            );
          }

          final products = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'name': data['name'] ?? '',
              'price': data['price'] ?? 0,
            };
          }).toList();

          return Padding(
            padding: const EdgeInsets.only(bottom: 80),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                return Dismissible(
                  key: ValueKey(item['id']),
                  background: Container(
                    color: Colors.blueAccent,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    child: const Icon(Icons.edit, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.redAccent,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      _showAddItemSheet(
                        id: item['id'],
                        name: item['name'],
                        price: (item['price'] as num).toDouble(),
                      );
                      return false;
                    } else {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirmar exclusão'),
                          content: Text('Remover "${item['name']}"?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Remover'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await _firestore.collection('products').doc(item['id']).delete();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item['name']} removido')));
                        return true;
                      } else {
                        return false;
                      }
                    }
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: blue.withOpacity(0.15),
                        child: const Icon(Icons.fastfood, color: blue),
                      ),
                      title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('R\$ ${(item['price'] as num).toStringAsFixed(2)}'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      // Só mostra os botões flutuantes quando há produtos cadastrados
      floatingActionButton: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('products').snapshots(),
        builder: (context, snapshot) {
          final hasProducts = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
          if (!hasProducts) return const SizedBox.shrink();

          return Wrap(
            spacing: 12,
            children: [
              FloatingActionButton(
                heroTag: 'add',
                backgroundColor: blue,
                onPressed: () => _showAddItemSheet(),
                child: const Icon(Icons.add),
              ),
              FloatingActionButton(
                heroTag: 'cart',
                backgroundColor: Colors.orange,
                onPressed: () async {
                  final snapshot = await _firestore.collection('products').get();
                  final products = snapshot.docs.map((d) {
                    final data = d.data();
                    return {
                      'id': d.id,
                      'name': data['name'],
                      'price': data['price'],
                    };
                  }).toList();
                  _goToCart(products);
                },
                child: const Icon(Icons.shopping_cart),
              ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
