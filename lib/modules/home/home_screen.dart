import 'package:flutter/material.dart';
import 'package:happy_click/view/home_page_maker.dart';
import '../../view/category_container.dart';
import '../../view/coupon_container.dart';
import '../../view/promo_container.dart';
import 'components/home_header.dart';


class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Home Header
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(height: 20,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child:  HomeHeader(),
                  ),
                ],
              ),
            ),
            // Discount Section
            // SliverToBoxAdapter(
            //   child: Container(
            //     margin: const EdgeInsets.symmetric(vertical: 8),
            //     height: 180, // Fixed height for the banner
            //     child: CouponContainer(),
            //   ),
            // ),

            SliverToBoxAdapter(
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal: 8),
                child:  CategoryContainer(),
              ),
            ),

            // Promo Banner Container
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                height: 180, // Fixed height for the banner
                child: PromoContainer(),
              ),
            ),
            SliverToBoxAdapter(

                child:  HomePageMakerContainer(),
              // child: HomePageMakerContainer(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
  }
}