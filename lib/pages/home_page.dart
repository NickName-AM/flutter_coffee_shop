import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/coffee_data.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/pages/coffee_detail_page.dart';
import 'package:flutter_coffee_shop/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/widgets/coffee_card.dart';
import 'package:flutter_coffee_shop/widgets/search_box.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> coffeeFlavors = ["Frappuccino", "Cappuccino", "Latte"];

  String selectedChip = "Frappuccino";

  // List<Coffee?> data = CoffeeData().filterByType("Frappuccino");

  @override
  Widget build(BuildContext context) {
    final searchController = TextEditingController();

    List<Coffee> coffees = CoffeeData().filterByType(selectedChip);

    return SafeArea(
      child: Scaffold(
        body: Container(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.waving_hand,
                            color: AppPallete.yellow,
                            size: 18,
                          ),
                          SizedBox(width: 5),
                          Text("Hi Abik"),
                        ],
                      ),
                      Text(
                        "Let's do order.",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  ClipOval(
                    child: Image.asset(
                      "assets/images/profile.jpg",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15),

              SearchBox(controller: searchController, hintText: "Search"),

              SizedBox(height: 25),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: coffeeFlavors
                      .map(
                        (flavor) => Container(
                          margin: EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (!(selectedChip == flavor)) {
                                  selectedChip = flavor;
                                }
                              });
                            },
                            child: Chip(
                              label: Text(
                                flavor,
                                style: TextStyle(
                                  color: selectedChip == flavor
                                      ? AppPallete.white
                                      : Colors.grey.shade600,
                                ),
                              ),
                              backgroundColor: selectedChip == flavor
                                  ? Colors.black
                                  : AppPallete.lightGrey,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              SizedBox(height: 15),

              Expanded(
                child: SingleChildScrollView(
                  // scrollDirection: Axis.vertical,
                  child: Column(
                    children: coffees
                        .map(
                          (coffee) => GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                CoffeeDetailPage.route(coffee),
                              );
                            },
                            child: CoffeeCard(coffee: coffee),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
