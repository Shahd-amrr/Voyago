import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../cards/packageCard.dart';
import '../database/supabase_service.dart';
import '../models/package.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Package>>(
      future: SupabaseService().getPackages(),
      builder: (context, AsyncSnapshot<List<Package>> snapshot) {
        // Show loading indicator while waiting for data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No packages found at the moment'));
        }

        final packages = snapshot.data!;

        return ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: packages.length,
          itemBuilder:
              (context, index) => PackageCard(
                id: packages[index].id,
                image: packages[index].mainImage,
                title: packages[index].name,
                top: packages[index].provider,
                buttom: packages[index].duration,
                onTap: () {
                  context.push('/details/${packages[index].id}/Package');
                },
              ),
        );
      },
    );
  }
}
