import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final AnimeRepository _repository;

  bool _loading = true;
  bool _disposed = false;
  String? _error;
  List<Anime> _airing = const [];
  List<Anime> _top = const [];

  bool get loading => _loading;
  String? get error => _error;
  List<Anime> get airing => _airing;
  List<Anime> get top => _top;

  /// The hero shows the first few currently airing shows.
  List<Anime> get heroes => _airing.take(3).toList(growable: false);

  /// Airing shows that actually have art for the wide hero slot.
  List<Anime> get episodes => _airing.take(10).toList(growable: false);

  List<Anime> get becauseYouWatch => _top.skip(4).take(10).toList(growable: false);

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
      final results = await Future.wait([
        _repository.seasonNow(limit: 20),
        _repository.topAnime(limit: 20),
      ]);
      _airing = results[0] as List<Anime>;
      _top = (results[1] as PagedAnime).items;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> refresh() => load();
}
