import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../l10n/active_locale.dart';
import '../auth/auth_controller.dart';

class InvoiceItem {
  const InvoiceItem({required this.description, required this.quantity, required this.unitPrice, required this.lineTotal});

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
    description: json['description'] as String,
    quantity: json['quantity'] as String,
    unitPrice: json['unitPrice'] as String,
    lineTotal: json['lineTotal'] as String,
  );

  final String description;
  final String quantity;
  final String unitPrice;
  final String lineTotal;
}

class Invoice {
  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.status,
    required this.issueDate,
    required this.total,
    required this.items,
    this.dueDate,
    this.contactId,
    this.contactName,
    this.notes,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] as Map<String, dynamic>?;
    return Invoice(
      id: json['id'] as String,
      invoiceNumber: json['invoiceNumber'] as String,
      status: json['status'] as String,
      issueDate: DateTime.parse(json['issueDate'] as String),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
      contactId: contact?['id'] as String?,
      contactName: contact?['name'] as String?,
      notes: json['notes'] as String?,
      total: json['total'] as String,
      items: (json['items'] as List).map((i) => InvoiceItem.fromJson(i as Map<String, dynamic>)).toList(),
    );
  }

  final String id;
  final String invoiceNumber;
  /// DRAFT | ISSUED | PAID
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final String? contactId;
  final String? contactName;
  final String? notes;
  final String total;
  final List<InvoiceItem> items;
}

class InvoiceLineInput {
  const InvoiceLineInput({required this.description, required this.quantity, required this.unitPrice});
  final String description;
  final String quantity;
  final String unitPrice;

  Map<String, String> toJson() => {'description': description, 'quantity': quantity, 'unitPrice': unitPrice};
}

class InvoicesRepository {
  InvoicesRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/invoices';

  Future<List<Invoice>> list(String workspaceId, {String? status}) async {
    final response = await _apiClient.raw.get(_base(workspaceId), queryParameters: {'status': ?status});
    return (response.data as List).map((json) => Invoice.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<Invoice> create(
    String workspaceId, {
    String? contactId,
    required DateTime issueDate,
    DateTime? dueDate,
    String? notes,
    required List<InvoiceLineInput> items,
    bool issueNow = false,
    String? incomeAccountId,
  }) async {
    final response = await _apiClient.raw.post(
      _base(workspaceId),
      data: {
        'contactId': ?contactId,
        'issueDate': issueDate.toUtc().toIso8601String(),
        'dueDate': ?dueDate?.toUtc().toIso8601String(),
        'notes': ?notes,
        'items': items.map((i) => i.toJson()).toList(),
        'issueNow': issueNow,
        'incomeAccountId': ?incomeAccountId,
      },
    );
    return Invoice.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> issue(String workspaceId, String invoiceId, String incomeAccountId) async {
    await _apiClient.raw.post('${_base(workspaceId)}/$invoiceId/issue', data: {'incomeAccountId': incomeAccountId});
  }

  Future<void> markPaid(String workspaceId, String invoiceId, String toAccountId) async {
    await _apiClient.raw.post('${_base(workspaceId)}/$invoiceId/mark-paid', data: {'toAccountId': toAccountId});
  }

  Future<void> delete(String workspaceId, String invoiceId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/$invoiceId');
  }

  Future<Uint8List> downloadPdf(String workspaceId, String invoiceId) async {
    final response = await _apiClient.raw.get<List<int>>('${_base(workspaceId)}/$invoiceId/pdf', queryParameters: {'lang': activeLanguageCode}, options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(response.data!);
  }
}

final invoicesRepositoryProvider = Provider<InvoicesRepository>((ref) => InvoicesRepository(ref.watch(apiClientProvider)));

final invoicesProvider = FutureProvider.family<List<Invoice>, String?>((ref, status) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(invoicesRepositoryProvider).list(workspaceId, status: status);
});
