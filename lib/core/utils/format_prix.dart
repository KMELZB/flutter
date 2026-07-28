String prixFormate(double prix) {
  if (prix == 0) {
    return 'Gratuit';
  }

  return '${prix.toStringAsFixed(2).replaceAll('.', ',')} €';
}
