class PayrollComponentModel {
  final String id;
  final String componentName;
  final double amount;

  const PayrollComponentModel({
    required this.id,
    required this.componentName,
    required this.amount,
  });

  factory PayrollComponentModel.fromJson(Map<String, dynamic> json) {
    return PayrollComponentModel(
      id: json['id'] as String? ?? '',
      componentName: json['component_name'] as String? ?? 'Component',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'component_name': componentName,
      'amount': amount,
    };
  }
}
