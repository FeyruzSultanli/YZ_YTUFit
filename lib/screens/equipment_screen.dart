import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';
import '../models/equipment.dart';

class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Aletler ve Bakım Yönetimi', style: Theme.of(context).textTheme.displayLarge),
              ElevatedButton.icon(
                onPressed: () => _showEquipmentDialog(context, data, null),
                icon: const Icon(Icons.add),
                label: const Text('Yeni Alet Ekle'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: data.equipments.length,
              itemBuilder: (context, index) {
                final eq = data.equipments[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: const Icon(Icons.fitness_center, color: Colors.orangeAccent),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(eq.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.secondaryColor, size: 20),
                              onPressed: () => _showEquipmentDialog(context, data, eq),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: AppTheme.errorColor, size: 20),
                              onPressed: () => data.deleteEquipment(eq.id),
                            ),
                          ],
                        )
                      ],
                    ),
                    subtitle: Text('Tür: ${eq.type} | Toplam Bakım Masrafı: ₺ ${eq.totalMaintenanceCost.toStringAsFixed(2)}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bakım Geçmişi', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            if (eq.maintenanceHistory.isEmpty)
                              const Text('Henüz bakım kaydı bulunmuyor.', style: TextStyle(color: AppTheme.textSecondary))
                            else
                              ...eq.maintenanceHistory.map((m) {
                                return ListTile(
                                  title: Text(m.description),
                                  subtitle: Text("${DateFormat('dd/MM/yyyy').format(m.date)} - ${m.location.name}"),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('₺ ${m.cost.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () => _showMaintenanceDialog(context, data, eq.id, m),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _showMaintenanceDialog(context, data, eq.id, null),
                                icon: const Icon(Icons.build),
                                label: const Text('Bakım Kaydı Ekle'),
                                style: TextButton.styleFrom(foregroundColor: AppTheme.secondaryColor),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showEquipmentDialog(BuildContext context, DataProvider data, Equipment? existingEq) {
    final _formKey = GlobalKey<FormState>();
    String name = existingEq?.name ?? '';
    String type = existingEq?.type ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingEq == null ? 'Yeni Alet Ekle' : 'Alet Düzenle'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Alet Adı (örn: Eliptik Bisiklet)'),
                  validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                  onSaved: (v) => name = v!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Türü (örn: Kardiyo)'),
                  validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                  onSaved: (v) => type = v!,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  
                  final newEq = Equipment(
                    id: existingEq?.id,
                    name: name,
                    type: type,
                    purchaseDate: existingEq?.purchaseDate ?? DateTime.now(),
                  );
                  // Preserve history if editing
                  if (existingEq != null) {
                    newEq.maintenanceHistory.addAll(existingEq.maintenanceHistory);
                    data.updateEquipment(newEq);
                  } else {
                    data.addEquipment(newEq);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(existingEq == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        );
      },
    );
  }

  void _showMaintenanceDialog(BuildContext context, DataProvider data, String equipmentId, MaintenanceRecord? existingRecord) {
    final _formKey = GlobalKey<FormState>();
    String description = existingRecord?.description ?? '';
    double cost = existingRecord?.cost ?? 0.0;
    MaintenanceLocation location = existingRecord?.location ?? MaintenanceLocation.technicalService;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingRecord == null ? 'Bakım Kaydı Ekle' : 'Bakım Kaydı Düzenle'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: description,
                  decoration: const InputDecoration(labelText: 'Açıklama (örn: Motor Değişimi)'),
                  validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                  onSaved: (v) => description = v!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: existingRecord == null ? '' : cost.toString(),
                  decoration: const InputDecoration(labelText: 'Maliyet (₺)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty || double.tryParse(v) == null ? 'Geçerli bir maliyet girin' : null,
                  onSaved: (v) => cost = double.parse(v!),
                ),
              ],
            ),
          ),
          actions: [
            if (existingRecord != null)
              TextButton(
                onPressed: () {
                  data.deleteMaintenanceRecord(equipmentId, existingRecord.id);
                  Navigator.pop(context);
                },
                child: const Text('Sil', style: TextStyle(color: AppTheme.errorColor)),
              ),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  final record = MaintenanceRecord(
                    id: existingRecord?.id,
                    date: existingRecord?.date ?? DateTime.now(),
                    description: description,
                    cost: cost,
                    location: location,
                  );

                  if (existingRecord == null) {
                    data.addMaintenanceRecord(equipmentId, record);
                  } else {
                    data.updateMaintenanceRecord(equipmentId, record);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(existingRecord == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        );
      },
    );
  }
}
