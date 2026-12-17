import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/settings/app_settings.dart';
import '../models/menu_item.dart';
import '../services/ebook_download_service.dart';
import '../widgets/ipod_layout.dart';

/// iPod-style catalog for downloading public-domain ebooks.
class EbookDownloadScreen extends StatefulWidget {
  const EbookDownloadScreen({super.key});

  @override
  State<EbookDownloadScreen> createState() => _EbookDownloadScreenState();
}

class _EbookDownloadScreenState extends State<EbookDownloadScreen> {
  int _selectedIndex = 0;
  bool _downloading = false;
  String _status = 'Project Gutenberg';

  List<DownloadableEbook> get _books => EbookDownloadService.catalog;

  int get _itemCount => _books.length + 1; // status + books

  List<MenuItem> _buildItems() {
    return <MenuItem>[
      MenuItem(id: 'status', label: _status),
      for (int i = 0; i < _books.length; i++)
        MenuItem(id: 'download_$i', label: _books[i].title),
    ];
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  void _rotate(int delta) {
    if (_itemCount <= 0) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % _itemCount;
      if (_selectedIndex < 0) _selectedIndex += _itemCount;
    });
    _tick();
  }

  Future<void> _download(int index) async {
    if (_downloading) return;
    if (index < 0 || index >= _books.length) return;

    final book = _books[index];
    _tick();
    setState(() {
      _downloading = true;
      _status = 'Downloading ${book.title}...';
    });

    try {
      final saved = await EbookDownloadService.download(
        book,
        onProgress: (received, total) {
          if (!mounted) return;
          final percent = (total != null && total > 0)
              ? ' ${(received * 100 ~/ total)}%'
              : '';
          setState(() => _status = 'Downloading$percent');
        },
      );
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _status = 'Saved: ${saved.name}';
      });
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _status = 'Download failed';
      });
    }
  }

  Future<void> _select() async {
    final items = _buildItems();
    if (items.isEmpty) return;
    final idx = _selectedIndex.clamp(0, items.length - 1);
    final id = items[idx].id;
    if (id == 'status') {
      _tick();
      return;
    }
    if (_downloading) {
      _tick();
      return;
    }
    final bookIndex = idx - 1;
    await _download(bookIndex);
  }

  void _goBack() {
    if (!Navigator.of(context).canPop()) return;
    _tick();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildItems();
    final safeIndex = items.isEmpty ? 0 : _selectedIndex.clamp(0, items.length - 1);
    return IpodLayout(
      title: 'Download Ebook',
      items: items,
      selectedIndex: safeIndex,
      onRotate: _rotate,
      onSelect: _select,
      onMenu: _goBack,
      onNext: () => _rotate(1),
      onPrevious: () => _rotate(-1),
      onPlayPause: _select,
    );
  }
}
