import 'package:anilist/data/models/anime_content.dart';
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

  // Rich content, loaded after the core payload so the page paints fast.
  bool _contentLoading = true;
  bool _charactersLoading = true;
  List<AnimeCharacter> _characters = const [];
  AnimeThemes? _themes;
  List<AnimeRelationGroup> _relations = const [];
  List<AnimePicture> _pictures = const [];

  AnimeDetailBundle? get bundle => _bundle;
  bool get loading => _loading;
  String? get error => _error;

  bool get contentLoading => _contentLoading;
  bool get charactersLoading => _charactersLoading;
  List<AnimeCharacter> get characters => _characters;
  AnimeThemes? get themes => _themes;
  List<AnimeRelationGroup> get relations => _relations;
  List<AnimePicture> get pictures => _pictures;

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
      _contentLoading = true;
      _charactersLoading = true;
      _loadContent();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Small endpoints first (themes, relations, pictures), then characters —
  /// the last one is the biggest payload. Each block fails quietly so one dead
  /// endpoint never hides the whole detail page.
  Future<void> _loadContent() async {
    final small = await Future.wait<Object?>([
      _repository.themes(animeId).catchError((_) => null),
      _repository.relations(animeId).catchError((_) => <AnimeRelationGroup>[]),
      _repository.pictures(animeId).catchError((_) => <AnimePicture>[]),
    ]);
    if (_disposed) return;

    _themes = small[0] as AnimeThemes?;
    _relations = small[1] as List<AnimeRelationGroup>;
    _pictures = small[2] as List<AnimePicture>;
    _contentLoading = false;
    notifyListeners();

    final characters = await _repository
        .characters(animeId)
        .catchError((_) => <AnimeCharacter>[]);
    if (_disposed) return;
    _characters = characters;
    _charactersLoading = false;
    notifyListeners();
  }
}
