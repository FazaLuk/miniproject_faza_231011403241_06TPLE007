// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/post_model.dart';
import '../../widgets/post_card.dart';
import '../detail_post/detail_post_page.dart';
import '../../cubit/post/post_cubit.dart';
import '../../cubit/post/post_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int activeFilter = 0;

  @override
  void initState() {
    super.initState();
    context.read<PostCubit>().loadPosts();
  }

  List<Post> _filteredPosts(List<Post> posts) {
    if (activeFilter == 0) return posts;
    final filter = activeFilter == 1 ? 'Hilang' : 'Ditemukan';
    return posts.where((post) => post.status == filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TEMUIN'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari barang atau stasiun...',
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Semua', 0),
                    const SizedBox(width: 10),
                    _buildFilterChip('Hilang', 1),
                    const SizedBox(width: 10),
                    _buildFilterChip('Ditemukan', 2),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: BlocBuilder<PostCubit, PostState>(
                  builder: (context, state) {
                    if (state is PostLoading || state is PostInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is PostLoaded) {
                      final posts = _filteredPosts(state.posts);
                      if (posts.isEmpty) {
                        return const Center(
                          child: Text('Belum ada laporan barang'),
                        );
                      }

                      return ListView.separated(
                        itemCount: posts.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          return PostCard(
                            post: post,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailPostPage(post: post),
                                ),
                              );
                            },
                            onDelete: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Hapus Laporan'),
                                  content: const Text(
                                    'Apakah Anda yakin ingin menghapus laporan ini?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Batal'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed == true) {
                                if (post.id != null) {
                                  await context.read<PostCubit>().deletePost(
                                    post.id!,
                                  );
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Laporan berhasil dihapus'),
                                    ),
                                  );
                                }
                              }
                            },
                          );
                        },
                      );
                    }

                    if (state is PostError) {
                      return Center(child: Text(state.message));
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6D4C41),
        unselectedItemColor: Colors.black54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            label: 'Tambah',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/search');
          }
          if (index == 2) {
            Navigator.pushNamed(context, '/add_post');
          }
          if (index == 3) {
            Navigator.pushNamed(context, '/profile');
          }
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = activeFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFFFFE082),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.black87 : Colors.black54,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: isSelected ? const Color(0xFFFFC107) : Colors.transparent,
      ),
      onSelected: (_) {
        setState(() {
          activeFilter = index;
        });
      },
    );
  }
}
