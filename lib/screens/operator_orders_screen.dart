import 'package:canteen_app/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'operator_order_detail_screen.dart';

class OperatorOrdersScreen extends StatelessWidget {
  const OperatorOrdersScreen({super.key});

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
        // filtra apenas pedidos marcados como isPaid = true (mude se quiser ver todos)
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('isPaid', isEqualTo: true)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // Erro de stream (ex: index necessário, problema de rede)
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Erro ao carregar pedidos:\n${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum pedido pago encontrado.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];

              // Proteção contra dados inesperados
              Map<String, dynamic> data;
              try {
                final raw = doc.data();
                if (raw is Map<String, dynamic>) {
                  data = raw;
                } else {
                  // pode ser DocumentSnapshotLegacy etc. tenta converter
                  data = Map<String, dynamic>.from(raw as dynamic);
                }
              } catch (e) {
                // Se não der pra converter, mostra um card indicando problema (não quebra o app)
                return Card(
                  color: Colors.red[50],
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text('Documento inválido: ${doc.id}'),
                    subtitle: Text('Erro ao ler dados: $e'),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_red_eye),
                      onPressed: () =>
                          debugPrint('Documento ${doc.id}: ${doc.data()}'),
                    ),
                  ),
                );
              }

              // Extrai campos de forma segura
              final customer = (data['customer'] ??
                      data['client'] ??
                      data['clientName'] ??
                      data['name'] ??
                      'Cliente não informado')
                  .toString();

              double total = 0.0;
              try {
                final t = data['total'];
                if (t is num)
                  total = t.toDouble();
                else if (t is String) total = double.tryParse(t) ?? 0.0;
              } catch (_) {
                total = 0.0;
              }

              final isPaid = data['isPaid'] == true;

              // Parse seguro dos items: pode ser List<Map> ou um Map único
              List<Map<String, dynamic>> items = [];
              try {
                final rawItems = data['items'];
                if (rawItems == null) {
                  items = [];
                } else if (rawItems is List) {
                  for (var e in rawItems) {
                    if (e is Map<String, dynamic>) {
                      items.add(e);
                    } else {
                      try {
                        items.add(Map<String, dynamic>.from(e as dynamic));
                      } catch (_) {
                        // ignora elemento inválido
                      }
                    }
                  }
                } else if (rawItems is Map<String, dynamic>) {
                  items = [rawItems];
                } else {
                  // tenta converter se for um único element
                  try {
                    items = [Map<String, dynamic>.from(rawItems as dynamic)];
                  } catch (_) {
                    items = [];
                  }
                }
              } catch (_) {
                items = [];
              }

              // createdAt seguro
              String createdText = '';
              try {
                final created = data['createdAt'];
                if (created is Timestamp) {
                  final d = created.toDate();
                  createdText =
                      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
                } else if (created is int) {
                  final d = DateTime.fromMillisecondsSinceEpoch(created);
                  createdText =
                      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
                } else if (created is String) {
                  createdText = created;
                }
              } catch (_) {
                createdText = '';
              }

              // Renderiza o card do pedido
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    // abre detalhe passando orderId e dados (detail screen deve aceitar ambos)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OperatorOrderDetailScreen(
                          orderId: doc.id,
                          orderData: data,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // linha principal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                customer,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isPaid
                                    ? Colors.green[100]
                                    : Colors.red[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isPaid ? 'Pago' : 'Não Pago',
                                style: TextStyle(
                                  color: isPaid
                                      ? Colors.green[800]
                                      : Colors.red[800],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // itens (mostra até 3)
                        if (items.isEmpty)
                          const Text('Sem itens listados',
                              style: TextStyle(color: Colors.grey))
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: items.take(5).map((it) {
                              final name = it['name'] ?? 'Produto';
                              final qty = it['quantity'] ?? 1;
                              final price = (it['price'] is num)
                                  ? (it['price'] as num).toDouble()
                                  : (double.tryParse('${it['price'] ?? 0}') ??
                                      0.0);
                              return Text(
                                  '$name x$qty — R\$ ${(price * (qty as num)).toStringAsFixed(2)}');
                            }).toList(),
                          ),

                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total: R\$ ${total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF122B9E))),
                            Text(createdText,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
