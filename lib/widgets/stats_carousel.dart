import 'package:flutter/material.dart';
import 'circular_stat.dart';

class StatsCarousel extends StatefulWidget {
  final List<CircularStat> stats;
  const StatsCarousel({super.key, required this.stats});

  @override
  State<StatsCarousel> createState() => _StatsCarouselState();
}

class _StatsCarouselState extends State<StatsCarousel> {
  late final PageController _controller;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  Widget build(BuildContext context) {
    final int pageCount = (widget.stats.length / 3).ceil();

    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _controller,
            physics: const ClampingScrollPhysics(),
            itemCount: pageCount,
            onPageChanged: (index) => setState(() => currentPage = index),
            itemBuilder: (_, pageIndex) {
              final int start = pageIndex * 3;
              final int end = (start + 3) > widget.stats.length
                  ? widget.stats.length
                  : start + 3;
              final List<CircularStat> pageStats =
                  widget.stats.sublist(start, end);

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: pageStats.map((stat) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: stat.value / stat.goal),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return CircularStat(
                        label: stat.label,
                        value: stat.value * value, // animate value
                        goal: stat.goal,
                        unit: stat.unit,
                        color: stat.color,
                        size: stat.size,
                      );
                    },
                  );
                }).toList(),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(pageCount, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == currentPage ? 12 : 8,
              height: i == currentPage ? 12 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == currentPage ? Colors.greenAccent : Colors.white38,
              ),
            );
          }),
        ),
      ],
    );
  }
}
