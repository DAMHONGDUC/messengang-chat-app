import 'package:chat_app/core/widgets/loading_indicator.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/directory/presentation/providers/user_directory_providers.dart';
import 'package:chat_app/features/directory/presentation/widgets/user_result_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(userSearchControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Find people')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (query) =>
                  ref.read(userSearchControllerProvider.notifier).search(query),
              decoration: InputDecoration(
                hintText: 'Search by name',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => ref
                      .read(userSearchControllerProvider.notifier)
                      .search(_searchController.text),
                ),
              ),
            ),
          ),
          Expanded(child: _buildResults(searchState)),
        ],
      ),
    );
  }

  Widget _buildResults(AsyncValue<List<AppUser>?> state) {
    return state.when(
      loading: () => const LoadingIndicator(),
      error: (error, _) => Center(child: Text('Search failed: $error')),
      data: (results) {
        if (results == null) {
          return const Center(child: Text('Search for people to chat with'));
        }
        if (results.isEmpty) {
          return const Center(child: Text('No result'));
        }
        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) => UserResultTile(user: results[index]),
        );
      },
    );
  }
}
