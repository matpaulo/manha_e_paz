enum Period { manha, tarde, noite, madrugada }

/// manhã 5h–12h, tarde 12h–18h, noite 18h–0h, madrugada 0h–5h (hora local).
Period periodOf(DateTime time) {
  final h = time.hour;
  if (h < 5) return Period.madrugada;
  if (h < 12) return Period.manha;
  if (h < 18) return Period.tarde;
  return Period.noite;
}
