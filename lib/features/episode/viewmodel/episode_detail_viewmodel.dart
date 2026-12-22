import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:flutter/foundation.dart';

class EpisodeDetailViewModel extends ChangeNotifier {
  EpisodeDetailViewModel(this._repository, this.animeId, this.episode);

  final AnimeRepository _repository;
  final int animeId;
  final int episode;

  AnimeEpisodeDetail? _detail;
  bool _loading = true;
  bool _disposed = false;
  String? _error;

  AnimeEpisodeDetail? get detail => _detail;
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
      _detail = await _repository.episodeDetail(animeId, episode);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }
}
