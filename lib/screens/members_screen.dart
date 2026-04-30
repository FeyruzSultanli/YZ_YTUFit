import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../theme/app_theme.dart';
import '../models/member.dart';
import '../models/payment.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({Key? key}) : super(key: key);

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  bool _showOnlyExpired = false;

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<DataProvider>(context);
    final members = _showOnlyExpired
        ? data.members.where((m) => !m.isHealthReportValid).toList()
        : data.members;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Üyeler', style: Theme.of(context).textTheme.displayLarge),
              ElevatedButton.icon(
                onPressed: () => _showAddMemberDialog(context, data),
                icon: const Icon(Icons.add),
                label: const Text('Yeni Üye'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Switch(
                value: _showOnlyExpired,
                onChanged: (val) {
                  setState(() {
                    _showOnlyExpired = val;
                  });
                },
                activeColor: AppTheme.errorColor,
              ),
              const Text('Sadece Sağlık Raporu Bitenleri/Olmayanları Göster'),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: ListView.builder(
                itemCount: members.length,
                itemBuilder: (context, index) {
                  final member = members[index];
                  final isReportValid = member.isHealthReportValid;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                      child: Text(member.firstName[0], style: const TextStyle(color: AppTheme.primaryColor)),
                    ),
                    title: Text(member.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("K.Adı: ${member.username} | Şifre: ${member.password}\nKayıt: ${DateFormat('dd/MM/yyyy').format(member.registrationDate)}"),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (isReportValid ? AppTheme.primaryColor : AppTheme.errorColor).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isReportValid ? 'Rapor Geçerli' : 'Rapor Geçersiz',
                            style: TextStyle(
                              color: isReportValid ? AppTheme.primaryColor : AppTheme.errorColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          icon: const Icon(Icons.edit, color: AppTheme.secondaryColor),
                          onPressed: () => _showEditMemberDialog(context, data, member),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                          onPressed: () {
                            data.deleteMember(member.id);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context, DataProvider data) {
    _showMemberFormDialog(context, data, null);
  }

  void _showEditMemberDialog(BuildContext context, DataProvider data, Member member) {
    _showMemberFormDialog(context, data, member);
  }

  void _showMemberFormDialog(BuildContext context, DataProvider data, Member? existingMember) {
    final _formKey = GlobalKey<FormState>();
    String firstName = existingMember?.firstName ?? '';
    String lastName = existingMember?.lastName ?? '';
    String phone = existingMember?.phoneNumber ?? '';
    String username = existingMember?.username ?? '';
    String password = existingMember?.password ?? '';
    String? selectedPackageId = existingMember?.activePackageId ?? (data.packages.isNotEmpty ? data.packages.first.id : null);
    
    bool hasHealthReport = existingMember?.hasHealthReport ?? false;
    DateTime? startDate = existingMember?.healthReportStartDate;
    DateTime? endDate = existingMember?.healthReportEndDate;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(existingMember == null ? 'Yeni Üye Ekle' : 'Üye Düzenle'),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          initialValue: firstName,
                          decoration: const InputDecoration(labelText: 'Ad'),
                          validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                          onSaved: (v) => firstName = v!,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: lastName,
                          decoration: const InputDecoration(labelText: 'Soyad'),
                          validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                          onSaved: (v) => lastName = v!,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: phone,
                          decoration: const InputDecoration(labelText: 'Telefon'),
                          validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                          onSaved: (v) => phone = v!,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: username,
                          decoration: const InputDecoration(labelText: 'Kullanıcı Adı'),
                          validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                          onSaved: (v) => username = v!,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: password,
                          decoration: const InputDecoration(labelText: 'Şifre'),
                          validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
                          onSaved: (v) => password = v!,
                        ),
                        const SizedBox(height: 16),
                        if (data.packages.isNotEmpty)
                          DropdownButtonFormField<String>(
                            value: selectedPackageId,
                            decoration: const InputDecoration(labelText: 'Paket'),
                            items: data.packages.map((p) {
                              return DropdownMenuItem(value: p.id, child: Text(p.name));
                            }).toList(),
                            onChanged: (val) => setModalState(() => selectedPackageId = val),
                          )
                        else
                          const Text('Lütfen önce paket ekleyin!', style: TextStyle(color: Colors.red)),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Checkbox(
                              value: hasHealthReport,
                              onChanged: (val) {
                                setModalState(() {
                                  hasHealthReport = val ?? false;
                                  if (hasHealthReport && startDate == null) {
                                    startDate = DateTime.now();
                                    endDate = DateTime.now().add(const Duration(days: 365));
                                  }
                                });
                              },
                            ),
                            const Text('Sağlık Raporu Var'),
                          ],
                        ),
                        if (hasHealthReport) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  icon: const Icon(Icons.calendar_today),
                                  label: Text(startDate == null ? 'Başlangıç' : DateFormat('dd/MM/yyyy').format(startDate!)),
                                  onPressed: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: startDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2030),
                                    );
                                    if (date != null) {
                                      setModalState(() {
                                        startDate = date;
                                        endDate ??= date.add(const Duration(days: 365));
                                      });
                                    }
                                  },
                                ),
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  icon: const Icon(Icons.calendar_today),
                                  label: Text(endDate == null ? 'Bitiş' : DateFormat('dd/MM/yyyy').format(endDate!)),
                                  onPressed: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: endDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2030),
                                    );
                                    if (date != null) setModalState(() => endDate = date);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      
                      final newMember = Member(
                        id: existingMember?.id,
                        firstName: firstName,
                        lastName: lastName,
                        phoneNumber: phone,
                        username: username,
                        password: password,
                        registrationDate: existingMember?.registrationDate ?? DateTime.now(),
                        hasHealthReport: hasHealthReport,
                        healthReportStartDate: startDate,
                        healthReportEndDate: endDate,
                        activePackageId: selectedPackageId,
                      );

                      if (existingMember == null) {
                        data.addMember(newMember);
                        if (selectedPackageId != null) {
                          final pkg = data.packages.firstWhere((p) => p.id == selectedPackageId);
                          data.addTransaction(FinancialTransaction(
                            description: '$firstName $lastName - Yeni Üyelik',
                            amount: pkg.price,
                            date: DateTime.now(),
                            type: TransactionType.income,
                          ));
                        }
                      } else {
                        data.updateMember(newMember);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: Text(existingMember == null ? 'Ekle' : 'Güncelle'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
