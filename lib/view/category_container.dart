import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/category_controller.dart';

class CategoryContainer extends StatelessWidget {
  CategoryContainer({super.key});

  final CategoryController _controller = Get.put(CategoryController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_controller.isLoading.value) {
        return SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(10.0),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Column(
                    children: [
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 12,
                        color: Colors.white,
                      )
                    ],
                  ),
                ).animate(
                  delay: (100 * index).ms,
                  effects: [
                    FadeEffect(duration: 500.ms),
                    SlideEffect(
                      begin: const Offset(0.2, 0),
                      curve: Curves.easeOutQuad,
                    )
                  ],
                ),
              );
            },
          ),
        );
      }

      if (_controller.categories.isEmpty) {
        return SizedBox(
          height: 110,
          child: Center(
            child: Text(
              'No categories found',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ).animate().fadeIn().shake(),
          ),
        );
      }

      return SizedBox(
        height: 110,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _controller.categories.length,
          itemBuilder: (context, index) {
            final category = _controller.categories[index];
            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: AnimatedCategoryButton(
                imagepath: category.image,
                name: category.name,
                index: index,
                onTap: () {
                  Get.toNamed(
                    AppRoutes.specificScreen,
                    arguments: {"name": category.name.trim()},
                  )?.then((_) {
                    // Optional: Add any post-navigation logic
                  });
                },
              ),
            );
          },
        ),
      );
    });
  }
}

class AnimatedCategoryButton extends StatefulWidget {
  final String imagepath, name;
  final VoidCallback onTap;
  final int index;

  const AnimatedCategoryButton({
    super.key,
    required this.imagepath,
    required this.name,
    required this.onTap,
    required this.index,
  });

  @override
  State<AnimatedCategoryButton> createState() => _AnimatedCategoryButtonState();
}

class _AnimatedCategoryButtonState extends State<AnimatedCategoryButton> {
  bool _isHovered = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _isTapped = true);
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _isTapped = false);
          widget.onTap();
        });
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          transform: Matrix4.identity()
            ..scale(_isTapped ? 0.95 : _isHovered ? 1.05 : 1.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECDF),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _isHovered
                      ? [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 3),
                    )
                  ]
                      : [],
                ),
                child: Hero(
                  tag: 'category-${widget.name}',
                  child: Image.network(
                    widget.imagepath,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Iconsax.category,
                      color: Colors.orange.shade400,
                    ),
                  ).animate(
                    delay: (100 + (widget.index * 50)).ms,
                    effects: [
                      ScaleEffect(
                        begin: const Offset(0.5, 0.5),
                        curve: Curves.elasticOut,
                      ),
                      FadeEffect(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.name.substring(0, 1).toUpperCase()}${widget.name.substring(1)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: _isHovered ? Colors.orange : Colors.black87,
                  fontWeight: _isHovered ? FontWeight.bold : FontWeight.normal,
                ),
              ).animate(
                delay: (150 + (widget.index * 50)).ms,
                effects: [
                  FadeEffect(),
                  SlideEffect(
                    begin: const Offset(0, 0.2),
                    curve: Curves.easeOutQuad,
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}