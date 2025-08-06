import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/controller/coupon_controller.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/promo_controller.dart';

class CouponContainer extends StatelessWidget {
  CouponContainer({super.key});

  final CouponController _promoController = Get.put(CouponController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_promoController.isLoading.value) {
        return Shimmer(
          child: Container(height: 200, width: double.infinity),
          gradient: LinearGradient(colors: [Colors.grey.shade200, Colors.white]),
        );
      }

      if (_promoController.coupons.isEmpty) {
        return const SizedBox();
      }

      return CarouselSlider(
        items: _promoController.coupons.map((promo) => Container(
          margin: EdgeInsets.all(5.0),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(5),
            padding: const EdgeInsets.symmetric(
              horizontal: 25,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF4A3298),
              borderRadius: BorderRadius.circular(20),
            ),
            child:  Text.rich(
              TextSpan(
                style: TextStyle(color: Colors.white),
                children: [
                  TextSpan(text: promo.desc,style: TextStyle(fontSize: 15)),
                  TextSpan(text: ' '),
                  TextSpan(
                    text: "${promo.code}  ${promo.discount}%",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          )
        )).toList(),
        options: CarouselOptions(
          aspectRatio: 25/7,
          // autoPlay: true,
          // enlargeCenterPage: true,
          viewportFraction: 0.9, // Gives a peek at next/previous items
          scrollDirection: Axis.horizontal,
        ),
      );
    });
  }
}