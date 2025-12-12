// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/theme/app_pallete.dart';

class CoffeeDetailPage extends StatefulWidget {
  static route(Coffee coffee) =>
      MaterialPageRoute(builder: (context) => CoffeeDetailPage(coffee: coffee));
  final Coffee coffee;

  const CoffeeDetailPage({Key? key, required this.coffee}) : super(key: key);

  @override
  State<CoffeeDetailPage> createState() => _CoffeeDetailPageState();
}

class _CoffeeDetailPageState extends State<CoffeeDetailPage> {
  final List<String> coffeeSizes = ['S', 'M', 'L', 'XL'];
  String _size = 'L';
  int quantity = 1;
  double sizeMultiplier = 1.0;

  @override
  Widget build(BuildContext context) {
    double price = widget.coffee.price * quantity * sizeMultiplier;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 35,
                // width: 30,
                margin: EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppPallete.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      spreadRadius: 0.3,
                      color: AppPallete.grey,
                      // blurRadius: 0.5,
                    ),
                  ],
                ),
                child: Icon(Icons.chevron_left),
              ),
            ),
            Text(widget.coffee.coffeeType),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Column(
              children: [
                SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: coffeeSizes
                            .map(
                              (coffeeSize) => GestureDetector(
                                onTap: () {
                                  setState(() {
                                    sizeMultiplier = coffeeSize == 'S'
                                        ? 0.6
                                        : coffeeSize == 'M'
                                        ? 0.8
                                        : coffeeSize == 'L'
                                        ? 1
                                        : 1.2;
                                    _size = coffeeSize;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  margin: EdgeInsets.only(bottom: 15),
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: coffeeSize == _size
                                        ? AppPallete.bgYellow
                                        : AppPallete.lightGrey,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    coffeeSize,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      Image.asset(widget.coffee.imagePath, width: 180),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Quantity Component
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (quantity > 1) {
                          setState(() {
                            quantity--;
                          });
                        }
                      },
                      child: Container(
                        // padding: EdgeInsets.only(left: 20),
                        width: 70,
                        height: 70,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppPallete.lightGrey,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(35),
                            bottomRight: Radius.circular(35),
                          ),
                        ),
                        child: Text('-', style: TextStyle(fontSize: 40)),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(10),
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPallete.bgYellow,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        quantity.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() => quantity++);
                      },
                      child: Container(
                        // padding: EdgeInsets.only(left: 20),
                        width: 70,
                        height: 70,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppPallete.lightGrey,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(35),
                            bottomLeft: Radius.circular(35),
                          ),
                        ),
                        child: Text('+', style: TextStyle(fontSize: 30)),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                // Add to cart
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Container(
              padding: EdgeInsets.only(left: 20, right: 5, top: 5, bottom: 5),
              decoration: BoxDecoration(
                color: AppPallete.lightGrey,
                borderRadius: BorderRadius.circular(35),
              ),
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add to Cart',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    height: double.infinity,
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 40),
                    decoration: BoxDecoration(
                      color: AppPallete.bgYellow,
                      borderRadius: BorderRadius.circular(35),
                    ),
                    child: Text(
                      "\$$price",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
