import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  final double maxPrice;
  final ValueChanged<double> onPriceChanged;
  final ValueChanged<double> onRatingChanged;
  final double rating;
  final double price;

  const FilterBar({
    super.key,
    required this.maxPrice,
    required this.onPriceChanged,
    required this.onRatingChanged,
    required this.rating,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          child: Row(
            children: [
              const Icon(Icons.filter_list),
              const SizedBox(width: 8),
              const Text('Filters', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('Price < ₹${price.toInt()}', style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Slider(
            value: price,
            min: 0,
            max: maxPrice > 0 ? maxPrice : 1000,
            divisions: 20,
            label: '₹${price.toInt()}',
            onChanged: onPriceChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              const Text('Min Rating', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: rating,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: rating.toStringAsFixed(1),
                  onChanged: onRatingChanged,
                ),
              ),
              Text(rating.toStringAsFixed(1)),
            ],
          ),
        ),
      ],
    );
  }
}
