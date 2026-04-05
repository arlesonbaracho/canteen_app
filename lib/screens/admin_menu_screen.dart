import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminMenuScreen extends StatelessWidget {
  final _fs = FirebaseFirestore.instance;
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Menu Management')),
      body: Column(children: [
        Padding(
          padding: EdgeInsets.all(8),
          child: Row(children: [
            Expanded(child: TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Name'))),
            SizedBox(width: 8),
            SizedBox(width: 100, child: TextField(controller: _priceCtrl, decoration: InputDecoration(labelText: 'Price'))),
            ElevatedButton(child: Text('Add'), onPressed: () async {
              final name = _nameCtrl.text.trim();
              final price = double.tryParse(_priceCtrl.text) ?? 0;
              if (name.isEmpty) return;
              await _fs.collection('menu').add({'name': name, 'price': price, 'available': true, 'createdAt': FieldValue.serverTimestamp()});
              _nameCtrl.clear(); _priceCtrl.clear();
            })
          ]),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _fs.collection('menu').orderBy('createdAt', descending: true).snapshots(),
            builder: (ctx, snap) {
              if (!snap.hasData) return Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs;
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (ctx, i) {
                  final d = docs[i];
                  return ListTile(
                    title: Text(d['name']),
                    subtitle: Text('\$${d['price']}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: Icon(Icons.edit), onPressed: () async {
                        final newName = await _showEditDialog(context, d['name']);
                        if (newName != null) await _fs.collection('menu').doc(d.id).update({'name': newName});
                      }),
                      IconButton(icon: Icon(Icons.delete), onPressed: () async { await _fs.collection('menu').doc(d.id).delete(); }),
                    ]),
                  );
                },
              );
            },
          ),
        )
      ]),
    );
  }

  Future<String?> _showEditDialog(BuildContext ctx, String current) {
    final ctl = TextEditingController(text: current);
    return showDialog<String>(context: ctx, builder: (c) => AlertDialog(title: Text('Edit Name'), content: TextField(controller: ctl), actions: [TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(c)), TextButton(child: Text('Save'), onPressed: () => Navigator.pop(c, ctl.text))]));
  }
}
