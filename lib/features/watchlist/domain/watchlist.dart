/// A named, ordered set of symbols. Duplicate names are allowed — each
/// watchlist is identified by [id], not by [name].
class Watchlist {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  final String id;
  final String name;
  final List<String> symbols;

  Watchlist copyWith({String? name, List<String>? symbols}) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  factory Watchlist.fromJson(Map<String, dynamic> json) {
    return Watchlist(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: (json['symbols'] as List).cast<String>(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Watchlist &&
        other.id == id &&
        other.name == name &&
        _listEquals(other.symbols, symbols);
  }

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(symbols));
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
