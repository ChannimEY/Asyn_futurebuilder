import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const AsyncPracticeApp());
}

class AsyncPracticeApp extends StatelessWidget {
  const AsyncPracticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Async Practice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PracticeHomePage(),
    );
  }
}

class PracticeHomePage extends StatelessWidget {
  const PracticeHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Async Practice'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.article_outlined), text: 'Posts'),
              Tab(icon: Icon(Icons.timer_outlined), text: 'Countdown'),
              Tab(icon: Icon(Icons.photo_library_outlined), text: 'Isolate'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PostsExercisePage(),
            CountdownExercisePage(),
            PhotosExercisePage(),
          ],
        ),
      ),
    );
  }
}

class Post {
  final int id;
  final String title;
  final String body;

  const Post({required this.id, required this.title, required this.body});

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
  );
}

Future<List<Post>> getPosts() async {
  final response = await http.get(
    Uri.https('jsonplaceholder.typicode.com', 'posts'),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to load posts (${response.statusCode})');
  }

  final jsonList = jsonDecode(response.body) as List<dynamic>;
  return jsonList
      .map((json) => Post.fromJson(json as Map<String, dynamic>))
      .toList();
}

class PostsExercisePage extends StatefulWidget {
  const PostsExercisePage({super.key});

  @override
  State<PostsExercisePage> createState() => _PostsExercisePageState();
}

class _PostsExercisePageState extends State<PostsExercisePage> {
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = getPosts();
  }

  void _retry() {
    setState(() {
      _postsFuture = getPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Loading posts...'),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 12),
                  const Text('Could not load posts.'),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final posts = snapshot.data ?? [];
        if (posts.isEmpty) {
          return const Center(child: Text('No posts found.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final post = posts[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${post.id}')),
                title: Text(post.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(post.body),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
}

Stream<int> countdownFromTen() async* {
  for (var seconds = 10; seconds >= 0; seconds--) {
    yield seconds;
    if (seconds > 0) {
      await Future.delayed(const Duration(seconds: 1));
    }
  }
}

class CountdownExercisePage extends StatefulWidget {
  const CountdownExercisePage({super.key});

  @override
  State<CountdownExercisePage> createState() => _CountdownExercisePageState();
}

class _CountdownExercisePageState extends State<CountdownExercisePage> {
  late Stream<int> _countdownStream;

  @override
  void initState() {
    super.initState();
    _countdownStream = countdownFromTen();
  }

  void _restart() {
    setState(() {
      _countdownStream = countdownFromTen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('10-second countdown'),
              const SizedBox(height: 24),
              StreamBuilder<int>(
                stream: _countdownStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  return Text(
                    snapshot.data == 0 &&
                            snapshot.connectionState == ConnectionState.done
                        ? 'Done!'
                        : '${snapshot.data}',
                    style: Theme.of(context).textTheme.displayLarge,
                  );
                },
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Photo {
  final int id;
  final String title;
  final String url;
  final String thumbnailUrl;

  const Photo({
    required this.id,
    required this.title,
    required this.url,
    required this.thumbnailUrl,
  });

  factory Photo.fromJson(Map<String, dynamic> json) => Photo(
    id: json['id'] as int,
    title: json['title'] as String,
    url: json['url'] as String,
    thumbnailUrl: json['thumbnailUrl'] as String,
  );
}

List<Photo> parsePhotos(String body) {
  final jsonList = jsonDecode(body) as List<dynamic>;
  return jsonList
      .map((json) => Photo.fromJson(json as Map<String, dynamic>))
      .toList();
}

class PhotoLoadResult {
  final List<Photo> photos;
  final Duration parseTime;
  final bool usedIsolate;

  const PhotoLoadResult({
    required this.photos,
    required this.parseTime,
    required this.usedIsolate,
  });
}

Future<PhotoLoadResult> getPhotos({required bool useIsolate}) async {
  final response = await http.get(
    Uri.https('jsonplaceholder.typicode.com', 'photos'),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to load photos (${response.statusCode})');
  }

  final runInIsolate = useIsolate && !kIsWeb;
  final body = response.body;
  final stopwatch = Stopwatch()..start();
  final photos = runInIsolate
      ? await Isolate.run(() => parsePhotos(body))
      : parsePhotos(body);
  stopwatch.stop();

  return PhotoLoadResult(
    photos: photos,
    parseTime: stopwatch.elapsed,
    usedIsolate: runInIsolate,
  );
}

class PhotosExercisePage extends StatefulWidget {
  const PhotosExercisePage({super.key});

  @override
  State<PhotosExercisePage> createState() => _PhotosExercisePageState();
}

class _PhotosExercisePageState extends State<PhotosExercisePage> {
  Future<PhotoLoadResult>? _photosFuture;
  bool _useIsolate = true;

  void _loadPhotos() {
    setState(() {
      _photosFuture = getPhotos(useIsolate: _useIsolate);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Parse with Isolate.run()'),
          subtitle: Text(
            kIsWeb
                ? 'Isolates are unavailable on web.'
                : 'Compare background parsing with main-isolate parsing.',
          ),
          value: _useIsolate,
          onChanged: kIsWeb
              ? null
              : (value) => setState(() => _useIsolate = value),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _loadPhotos,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Load 5,000 photos'),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _photosFuture == null
              ? const Center(child: Text('Load the photos to compare parsing.'))
              : FutureBuilder<PhotoLoadResult>(
                  future: _photosFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Downloading and parsing photos...'),
                          ],
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${snapshot.error}',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _loadPhotos,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final result = snapshot.data!;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            '${result.photos.length} photos parsed in '
                            '${result.parseTime.inMilliseconds} ms '
                            '(${result.usedIsolate ? 'background' : 'main'} isolate)',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: result.photos.length,
                            itemBuilder: (context, index) {
                              final photo = result.photos[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text('${photo.id}'),
                                ),
                                title: Text(photo.title),
                                subtitle: Text(
                                  'Image: ${photo.url}\n'
                                  'Thumbnail: ${photo.thumbnailUrl}',
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
