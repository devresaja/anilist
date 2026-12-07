import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

class DetailViewModel extends ChangeNotifier {
  DetailViewModel(this._repository, this.animeId);

  final AnimeRepository _repository;
  final int animeId;

  AnimeDetailBundle? _bundle;
  bool _loading = true;
  bool _disposed = false;
  String? _error;

  AnimeDetailBundle? get bundle => _bundle;
  bool get loading => _loading;
  String? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _bundle = await _repository.detail(animeId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }
}
