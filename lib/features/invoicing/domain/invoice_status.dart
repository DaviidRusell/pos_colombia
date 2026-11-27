enum InvoiceStatus {
  pending('Pendiente'),
  issued('Emitida'),
  error('Con error');

  const InvoiceStatus(this.label);
  final String label;
}
