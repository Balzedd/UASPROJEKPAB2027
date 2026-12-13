import 'package:flutter/material.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/models/constants.dart';
import 'package:projekuas_skycast/ui/city_search.dart';
import 'package:projekuas_skycast/ui/home.dart';


class Welcome extends StatefulWidget {
  const Welcome({Key? key}) : super(key: key);

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  // Mencari kota di seluruh dunia lalu langsung memilihnya
  Future<void> _searchCity() async {
    final picked = await showCitySearch(context);

    if (picked == null || !mounted) return;

    setState(() {
      City.register(picked).isSelected = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<City> cities =
        City.citiesList.where((city) => city.isDefault == false).toList();

    List<City> selectedCities = City.getSelectedCities();

    Constants myConstants = Constants();
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: myConstants.secondaryColor,
        title: Text('${selectedCities.length} selected'),
        actions: [
          IconButton(
            tooltip: 'Cari kota di seluruh dunia',
            icon: const Icon(Icons.search),
            onPressed: _searchCity,
          ),
        ],
      ),
      body: Column(
        children: [
          // Kolom pencarian kota seluruh dunia
          GestureDetector(
            onTap: _searchCity,
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 52,
              width: size.width,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: myConstants.secondaryColor.withOpacity(.6),
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: myConstants.primaryColor),
                  const SizedBox(width: 10),
                  const Text(
                    'Cari kota di seluruh dunia',
                    style: TextStyle(color: Colors.black45, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: cities.length,
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      cities[index].isSelected = !cities[index].isSelected;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(left: 10, top: 20, right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    height: size.height * .08,
                    width: size.width,
                    decoration: BoxDecoration(
                      border: cities[index].isSelected
                          ? Border.all(
                              color: myConstants.secondaryColor.withOpacity(.6),
                              width: 2,
                            )
                          : Border.all(color: Colors.white),
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      boxShadow: [
                        BoxShadow(
                          color: myConstants.primaryColor.withOpacity(.2),
                          spreadRadius: 5,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          cities[index].isSelected
                              ? 'assets/checked.png'
                              : 'assets/unchecked.png',
                          width: 30,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cities[index].city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: cities[index].isSelected
                                      ? myConstants.primaryColor
                                      : Colors.black54,
                                ),
                              ),
                              Text(
                                cities[index].subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: myConstants.secondaryColor,
        child: const Icon(Icons.pin_drop),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const Home(),
            ),
          );

          // Kota yang ditambah dari beranda ikut tampil saat kembali
          if (mounted) {
            setState(() {});
          }
        },
      ),
    );
  }
}
