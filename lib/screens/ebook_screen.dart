import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import '../services/ebook_service.dart';
import '../widgets/ipod_layout.dart';
import '../widgets/click_wheel.dart';

class EbookScreen extends StatefulWidget {
  const EbookScreen({super.key});

  @override
  State<EbookScreen> createState() => _EbookScreenState();
}

class _EbookScreenState extends State<EbookScreen> {
  List<EbookItem> _books = const [];
  bool _loading = true;
  String? _message;
  int _selectedIndex = 0;
  String _folderPath = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await EbookService.ensureStoragePermission();
      final dir = await EbookService.ensureEbookDir();
      final books = await EbookService.listEbooks();
      if (!mounted) return;
      setState(() {
        _books = books;
        _folderPath = dir.path;
        _loading = false;
        _message = books.isEmpty ? 'No ebooks found' : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = 'Could not load ebooks';
      });
    }
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  int get _itemCount {
    // actions: Refresh, Import, Open Folder Info, then books
    final base = 3;
    return base + (_books.isEmpty ? 1 : _books.length);
  }

  List<MenuItem> _buildItems() {
    final items = <MenuItem>[
      const MenuItem(id: 'refresh', label: 'Refresh library'),
      const MenuItem(id: 'import', label: 'Import ebook'),
      MenuItem(id: 'folder', label: 'Folder: mpop/ipod/ebook'),
    ];
    if (_loading) {
      items.add(const MenuItem(id: 'loading', label: 'Loading...'));
    } else if (_books.isEmpty) {
      items.add(MenuItem(id: 'empty', label: _message ?? 'No ebooks found'));
    } else {
      for (int i = 0; i < _books.length; i++) {
        final b = _books[i];
        items.add(MenuItem(id: 'book_$i', label: b.name));
      }
    }
    return items;
  }

  void _rotate(int delta) {
    final count = _itemCount;
    if (count <= 0) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta) % count;
      if (_selectedIndex < 0) _selectedIndex += count;
    });
    _tick();
  }

  Future<void> _import() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: const ['epub', 'pdf', 'txt'],
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;
      final imported = await EbookService.importFile(path);
      if (!mounted) return;
      if (imported != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported ${imported.name}')),
        );
        await _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not import file')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import failed')),
      );
    }
  }

  Future<void> _select() async {
    if (_loading) return;
    _tick();
    final idx = _selectedIndex.clamp(0, _itemCount - 1);
    if (idx == 0) {
      await _load();
      return;
    }
    if (idx == 1) {
      await _import();
      return;
    }
    if (idx == 2) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Folder: $_folderPath')),
      );
      return;
    }

    final bookIndex = idx - 3;
    if (_books.isEmpty) {
      await _load();
      return;
    }
    if (bookIndex < 0 || bookIndex >= _books.length) return;
    final book = _books[bookIndex];
    if (!mounted) return;

    final ext = book.extension.toLowerCase();
    Widget page;
    if (ext == '.txt') {
      page = TxtReaderScreen(book: book);
    } else if (ext == '.pdf') {
      page = PdfReaderScreen(book: book);
    } else if (ext == '.epub') {
      page = EpubInfoScreen(book: book);
    } else {
      page = TxtReaderScreen(book: book);
    }

    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      _tick();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildItems();
    final safeIndex = items.isEmpty ? 0 : _selectedIndex.clamp(0, items.length - 1);
    return IpodLayout(
      title: 'Ebook',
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

class TxtReaderScreen extends StatefulWidget {
  const TxtReaderScreen({super.key, required this.book});

  final EbookItem book;

  @override
  State<TxtReaderScreen> createState() => _TxtReaderScreenState();
}

class _TxtReaderScreenState extends State<TxtReaderScreen> {
  String _text = '';
  bool _loading = true;
  int _page = 0;
  int _totalPages = 1;

  // Layout constants used for pagination.
  static const double _fontSize = 13;
  static const double _lineHeight = 1.35;
  static const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(12, 10, 12, 10);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = File(widget.book.path);
      final text = await file.readAsString();
      final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
      if (!mounted) return;
      setState(() {
        _text = normalized.isEmpty ? '(Empty file)' : normalized;
        _loading = false;
        _page = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _text = 'Could not open file.';
        _loading = false;
        _page = 0;
      });
    }
  }

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  void _goBack() {
    _tick();
    Navigator.of(context).maybePop();
  }

  void _nextPage() {
    if (_page < _totalPages - 1) {
      setState(() => _page += 1);
      _tick();
    } else {
      _tick();
    }
  }

  void _prevPage() {
    if (_page > 0) {
      setState(() => _page -= 1);
      _tick();
    } else {
      _tick();
    }
  }

  List<String> _paginate(String text, TextStyle style, double maxWidth, double maxHeight) {
    if (maxWidth <= 0 || maxHeight <= 0) return [text];
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(text: text, style: style),
    );
    painter.layout(maxWidth: maxWidth);

    final lineHeight = painter.preferredLineHeight;
    final linesPerPage = (maxHeight / lineHeight).floor().clamp(1, 9999);
    final lineMetrics = painter.computeLineMetrics();
    if (lineMetrics.isEmpty) {
      painter.dispose();
      return [text];
    }

    final pages = <String>[];
    int startOffset = 0;
    int lineIndex = 0;
    while (lineIndex < lineMetrics.length && startOffset < text.length) {
      final endLineIndex = (lineIndex + linesPerPage - 1).clamp(0, lineMetrics.length - 1);
      final endLine = lineMetrics[endLineIndex];
      int endOffset = painter
          .getPositionForOffset(Offset(maxWidth, endLine.baseline + endLine.descent))
          .offset
          .clamp(startOffset, text.length);

      // Don't split words across pages (e.g. "eboo" | "k").
      if (endOffset < text.length) {
        final charAtEnd = text[endOffset];
        final prevIsWhitespace = endOffset > startOffset &&
            (text[endOffset - 1] == ' ' ||
                text[endOffset - 1] == '\n' ||
                text[endOffset - 1] == '\t' ||
                text[endOffset - 1] == '\r');
        final atBoundary = prevIsWhitespace || _isBoundaryChar(charAtEnd);
        if (!atBoundary) {
          int safe = endOffset;
          while (safe > startOffset && !_isBoundaryChar(text[safe - 1])) {
            safe--;
          }
          // Only use the safe boundary if it doesn't leave the page empty.
          if (safe > startOffset) {
            endOffset = safe;
          }
        }
      }

      var pageText = text.substring(startOffset, endOffset);
      if (pageText.trim().isEmpty && endOffset < text.length) {
        // Avoid infinite loop on whitespace-only slices.
        endOffset = (startOffset + 1).clamp(0, text.length);
        pageText = text.substring(startOffset, endOffset);
      }
      pages.add(pageText.trimRight());

      startOffset = endOffset;
      // Skip leading whitespace on next page.
      while (startOffset < text.length &&
          (text[startOffset] == ' ' || text[startOffset] == '\n' || text[startOffset] == '\r' || text[startOffset] == '\t')) {
        startOffset++;
      }

      // Find the line index that corresponds to the new start offset.
      if (startOffset >= text.length) break;
      int nextLine = endLineIndex + 1;
      while (nextLine < lineMetrics.length) {
        final lm = lineMetrics[nextLine];
        final lineStart = painter
            .getPositionForOffset(Offset(0, lm.baseline - lm.ascent))
            .offset;
        if (lineStart >= startOffset) break;
        nextLine++;
      }
      lineIndex = nextLine.clamp(endLineIndex + 1, lineMetrics.length);
    }

    painter.dispose();
    return pages.isEmpty ? [text] : pages;
  }

  bool _isBoundaryChar(String ch) {
    return ch == ' ' || ch == '\n' || ch == '\r' || ch == '\t';
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final p = settings.palette;
    final onBg = readableTextFor(p.screenBackground);
    final title = widget.book.name;

    return Scaffold(
      backgroundColor: p.deviceBody,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Container(
                        decoration: BoxDecoration(
                          color: p.screenBackground,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF3A3A36), width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              color: p.screenBackground.withValues(alpha: 0.85),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: onBg,
                                        fontFamily: 'monospace',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _loading ? '' : '${_page + 1}/$_totalPages',
                                    style: TextStyle(
                                      color: onBg.withValues(alpha: 0.75),
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1, thickness: 1, color: onBg.withValues(alpha: 0.35)),
                            Expanded(
                              child: Padding(
                                padding: _contentPadding,
                                child: _loading
                                    ? Align(
                                        alignment: Alignment.topLeft,
                                        child: Text(
                                          'Loading...',
                                          style: TextStyle(
                                            color: onBg,
                                            fontFamily: 'monospace',
                                            fontSize: _fontSize,
                                            height: _lineHeight,
                                          ),
                                        ),
                                      )
                                    : LayoutBuilder(
                                        builder: (context, constraints) {
                                          final style = TextStyle(
                                            color: onBg,
                                            fontFamily: 'monospace',
                                            fontSize: _fontSize,
                                            height: _lineHeight,
                                          );
                                          final pages = _paginate(_text, style, constraints.maxWidth, constraints.maxHeight);
                                          final total = pages.length;
                                          final safePage = _page.clamp(0, total - 1);
                                          if (total != _totalPages || safePage != _page) {
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              if (!mounted) return;
                                              setState(() {
                                                _totalPages = total;
                                                _page = safePage;
                                              });
                                            });
                                          }
                                          final pageText = pages[safePage];
                                          return SizedBox.expand(
                                            child: Text(
                                              pageText,
                                              style: style,
                                              softWrap: true,
                                              overflow: TextOverflow.clip,
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    flex: 5,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = constraints.maxWidth < constraints.maxHeight
                            ? constraints.maxWidth
                            : constraints.maxHeight;
                        return Center(
                          child: ClickWheel(
                            palette: p,
                            size: size.clamp(200.0, 320.0),
                            onRotate: (delta) {
                              if (delta > 0) {
                                _nextPage();
                              } else if (delta < 0) {
                                _prevPage();
                              }
                            },
                            onSelect: _nextPage,
                            onMenu: _goBack,
                            onNext: _nextPage,
                            onPrevious: _prevPage,
                            onPlayPause: _nextPage,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PdfReaderScreen extends StatefulWidget {
  const PdfReaderScreen({super.key, required this.book});

  final EbookItem book;

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  int _pages = 0;
  int _current = 0;
  bool _ready = false;
  String? _error;

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final p = settings.palette;

    // For PDF we keep the same outer shell proportions manually so it feels static.
    return Scaffold(
      backgroundColor: p.deviceBody,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Container(
                        decoration: BoxDecoration(
                          color: p.screenBackground,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF3A3A36), width: 2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              color: p.screenBackground,
                              child: Text(
                                _ready ? '${widget.book.name}  ${_current + 1}/$_pages' : widget.book.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: p.screenText,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Divider(height: 1, thickness: 1, color: p.screenText.withValues(alpha: 0.35)),
                            Expanded(
                              child: _error != null
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Text(
                                          _error!,
                                          style: TextStyle(color: p.screenText, fontFamily: 'monospace', fontSize: 12),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  : PDFView(
                                      filePath: widget.book.path,
                                      enableSwipe: true,
                                      swipeHorizontal: false,
                                      autoSpacing: true,
                                      pageFling: true,
                                      onRender: (pages) {
                                        setState(() {
                                          _pages = pages ?? 0;
                                          _ready = true;
                                        });
                                      },
                                      onError: (error) {
                                        setState(() {
                                          _error = 'Could not open PDF.';
                                        });
                                      },
                                      onPageError: (page, error) {
                                        setState(() {
                                          _error = 'PDF page error.';
                                        });
                                      },
                                      onViewCreated: (controller) {},
                                      onPageChanged: (page, total) {
                                        setState(() {
                                          _current = page ?? 0;
                                          _pages = total ?? _pages;
                                        });
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = constraints.maxWidth < constraints.maxHeight
                              ? constraints.maxWidth
                              : constraints.maxHeight;
                          // Use the shared ClickWheel via IpodLayout-like manual build would duplicate;
                          // simpler to show a basic back control using the wheel.
                          return ClickWheel(
                            palette: p,
                            size: size.clamp(200.0, 320.0),
                            onRotate: (_) {},
                            onSelect: () {
                              _tick();
                              Navigator.of(context).maybePop();
                            },
                            onMenu: () {
                              _tick();
                              Navigator.of(context).maybePop();
                            },
                            onNext: () {},
                            onPrevious: () {},
                            onPlayPause: () {
                              _tick();
                              Navigator.of(context).maybePop();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class EpubInfoScreen extends StatefulWidget {
  const EpubInfoScreen({super.key, required this.book});

  final EbookItem book;

  @override
  State<EpubInfoScreen> createState() => _EpubInfoScreenState();
}

class _EpubInfoScreenState extends State<EpubInfoScreen> {
  int _selectedIndex = 0;

  void _tick() {
    final settings = AppSettingsScope.of(context);
    if (settings.clickSounds) SystemSound.play(SystemSoundType.click);
    settings.triggerFeedback();
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      MenuItem(id: 'name', label: widget.book.name),
      MenuItem(id: 'size', label: 'Size: ${widget.book.sizeLabel}'),
      const MenuItem(id: 'msg', label: 'EPUB reader coming soon'),
      const MenuItem(id: 'msg2', label: 'File is saved in library'),
      const MenuItem(id: 'back', label: 'Press MENU to go back'),
    ];
    return IpodLayout(
      title: 'EPUB',
      items: items,
      selectedIndex: _selectedIndex,
      onRotate: (d) {
        setState(() {
          _selectedIndex = (_selectedIndex + d) % items.length;
          if (_selectedIndex < 0) _selectedIndex += items.length;
        });
        _tick();
      },
      onSelect: () {
        _tick();
        Navigator.of(context).maybePop();
      },
      onMenu: () {
        _tick();
        Navigator.of(context).maybePop();
      },
      onNext: () => _tick(),
      onPrevious: () => _tick(),
      onPlayPause: () {
        _tick();
        Navigator.of(context).maybePop();
      },
    );
  }
}
