import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../cards/packageCard.dart';
import '../database/dummyData.dart';

class PackagesScreen extends StatelessWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 16),
      // Remove NeverScrollableScrollPhysics to enable scrolling
      itemCount: DummyData.dummyPackages.length,
      itemBuilder:
          (context, index) => PackageCard(
            id: DummyData.dummyPackages[index].id,
            image: DummyData.dummyPackages[index].mainImage,
            title: DummyData.dummyPackages[index].name,
            top: DummyData.dummyPackages[index].provider,
            buttom: DummyData.dummyPackages[index].duration,
            onTap: () {
              context.push(
                '/details/${DummyData.dummyPackages[index].id}/Package',
              );
            },
          ),
    );
  }
}
