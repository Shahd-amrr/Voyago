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
      physics: const NeverScrollableScrollPhysics(),
      itemCount: DummyData.dummyPackages.length,
      itemBuilder:
          (context, index) => PackageCard(
            travelPackage: DummyData.dummyPackages[index],
            onTap: () {
              context.push('/details/${DummyData.dummyPackages[index].id}');
            },
          ),
    );
  }
}
