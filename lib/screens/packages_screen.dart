import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';
import '../models/subscription_package.dart';

class PackagesScreen extends StatelessWidget {
  const PackagesScreen({Key? key}) : super(key: key);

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
              Text('Abonelik Paketleri', style: Theme.of(context).textTheme.displayLarge),
              ElevatedButton.icon(
                onPressed: () => _showAddPackageDialog(context, data),
                icon: const Icon(Icons.add),
                label: const Text('Yeni Paket'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
                childAspectRatio: 1.5,
              ),
              itemCount: data.packages.length,
              itemBuilder: (context, index) {
                final pkg = data.packages[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(pkg.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor), overflow: TextOverflow.ellipsis)),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AppTheme.secondaryColor, size: 20),
                                  onPressed: () => _showEditPackageDialog(context, data, pkg),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: AppTheme.errorColor, size: 20),
                                  onPressed: () => data.deletePackage(pkg.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(pkg.description, style: Theme.of(context).textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₺ ${pkg.price.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text('${pkg.durationInMonths} Ay', style: Theme.of(context).textTheme.bodyLarge),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddPackageDialog(BuildContext context, DataProvider data) {
    _showPackageFormDialog(context, data, null);
  }

  void _showEditPackageDialog(BuildContext context, DataProvider data, SubscriptionPackage pkg) {
    _showPackageFormDialog(context, data, pkg);
  }

  void _showPackageFormDialog(BuildContext context, DataProvider data, SubscriptionPackage? existingPackage) {
    final _formKey = GlobalKey<FormState>();
    String name = existingPackage?.name ?? '';
    String description = existingPackage?.description ?? '';
    double price = existingPackage?.price ?? 0.0;
    int duration = existingPackage?.durationInMonths ?? 1;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingPackage == null ? 'Yeni Paket Ekle' : 'Paket Düzenle'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Paket Adı'),
                  validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                  onSaved: (v) => name = v!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: description,
                  decoration: const InputDecoration(labelText: 'Açıklama'),
                  validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                  onSaved: (v) => description = v!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: existingPackage == null ? '' : price.toString(),
                  decoration: const InputDecoration(labelText: 'Fiyat (₺)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty || double.tryParse(v) == null ? 'Geçerli bir fiyat girin' : null,
                  onSaved: (v) => price = double.parse(v!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: duration.toString(),
                  decoration: const InputDecoration(labelText: 'Süre (Ay)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty || int.tryParse(v) == null ? 'Geçerli bir ay girin' : null,
                  onSaved: (v) => duration = int.parse(v!),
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
                  final newPkg = SubscriptionPackage(
                    id: existingPackage?.id,
                    name: name,
                    description: description,
                    price: price,
                    type: existingPackage?.type ?? PackageType.unlimited,
                    durationInMonths: duration,
                  );
                  
                  if (existingPackage == null) {
                    data.addPackage(newPkg);
                  } else {
                    data.updatePackage(newPkg);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(existingPackage == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        );
      },
    );
  }
}
