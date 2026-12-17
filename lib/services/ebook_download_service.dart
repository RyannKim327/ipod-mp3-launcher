import 'dart:io';

import 'ebook_service.dart';

class DownloadableEbook {
  const DownloadableEbook({
    required this.id,
    required this.title,
    required this.author,
    required this.url,
    this.extension = '.txt',
  });

  final String id;
  final String title;
  final String author;
  final String url;
  final String extension;

  String get fileName {
    final safeTitle = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${safeTitle}_gutenberg_$id$extension';
  }
}

/// Downloads ebooks from legitimate public-domain sources into the same
/// folder used by [EbookService].
class EbookDownloadService {
  static const sourceName = 'Project Gutenberg';

  static const List<DownloadableEbook> catalog = [
    DownloadableEbook(
      id: '11',
      title: "Alice's Adventures in Wonderland",
      author: 'Lewis Carroll',
      url: 'https://www.gutenberg.org/cache/epub/11/pg11.txt',
    ),
    DownloadableEbook(
      id: '1342',
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      url: 'https://www.gutenberg.org/cache/epub/1342/pg1342.txt',
    ),
    DownloadableEbook(
      id: '84',
      title: 'Frankenstein',
      author: 'Mary Shelley',
      url: 'https://www.gutenberg.org/cache/epub/84/pg84.txt',
    ),
    DownloadableEbook(
      id: '2701',
      title: 'Moby Dick',
      author: 'Herman Melville',
      url: 'https://www.gutenberg.org/cache/epub/2701/pg2701.txt',
    ),
    DownloadableEbook(
      id: '345',
      title: 'Dracula',
      author: 'Bram Stoker',
      url: 'https://www.gutenberg.org/cache/epub/345/pg345.txt',
    ),
    DownloadableEbook(
      id: '1661',
      title: 'The Adventures of Sherlock Holmes',
      author: 'Arthur Conan Doyle',
      url: 'https://www.gutenberg.org/cache/epub/1661/pg1661.txt',
    ),
    DownloadableEbook(
      id: '74',
      title: 'The Adventures of Tom Sawyer',
      author: 'Mark Twain',
      url: 'https://www.gutenberg.org/cache/epub/74/pg74.txt',
    ),
    DownloadableEbook(
      id: '76',
      title: 'Adventures of Huckleberry Finn',
      author: 'Mark Twain',
      url: 'https://www.gutenberg.org/cache/epub/76/pg76.txt',
    ),
    DownloadableEbook(
      id: '1400',
      title: 'A Tale of Two Cities',
      author: 'Charles Dickens',
      url: 'https://www.gutenberg.org/cache/epub/1400/pg1400.txt',
    ),
    DownloadableEbook(
      id: '5200',
      title: 'The Metamorphosis',
      author: 'Franz Kafka',
      url: 'https://www.gutenberg.org/cache/epub/5200/pg5200.txt',
    ),
  ];

  static Future<EbookItem> download(
    DownloadableEbook book, {
    void Function(int received, int? total)? onProgress,
  }) async {
    await EbookService.ensureStoragePermission();
    final dir = await EbookService.ensureEbookDir();
    final target = File('${dir.path}/${book.fileName}');
    final temp = File('${dir.path}/${book.fileName}.part');

    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(book.url));
      request.followRedirects = true;
      request.maxRedirects = 5;
      request.headers.set('user-agent', 'RetroPodLauncher/1.0');

      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Download failed (${response.statusCode})',
          uri: Uri.parse(book.url),
        );
      }

      final contentLength = response.contentLength;
      final total = contentLength > 0 ? contentLength : null;
      int received = 0;

      final sink = temp.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.close();

      if (await target.exists()) {
        await target.delete();
      }
      await temp.rename(target.path);

      final stat = await target.stat();
      return EbookItem(
        path: target.path,
        name: book.fileName,
        extension: book.extension,
        sizeBytes: stat.size,
      );
    } catch (e) {
      if (await temp.exists()) {
        try {
          await temp.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close();
    }
  }
}
