import 'package:flutter/material.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/models/constants.dart';
import 'package:projekuas_skycast/ui/animations.dart';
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

        // Angka jumlah kota terpilih berganti dengan geser dan pudar
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            '${selectedCities.length} selected',
            key: ValueKey<int>(selectedCities.length),
          ),
        ),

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
          FadeSlideIn(
            offset: const Offset(0, -0.3),
            child: Pressable(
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
          ),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: cities.length,
              itemBuilder: (BuildContext context, int index) {
                final city = cities[index];
                final selected = city.isSelected;

                // Setiap kota muncul berurutan, lalu bisa ditekan
                return FadeSlideIn(
                  index: index,
                  child: Pressable(
                    onTap: () {
                      setState(() {
                        city.isSelected = !city.isSelected;
                      });
                    },

                    // Bingkai dan bayangan berubah halus saat dipilih
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      margin:
                          const EdgeInsets.only(left: 10, top: 20, right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      height: size.height * .08,
                      width: size.width,
                      decoration: BoxDecoration(
                        border: selected
                            ? Border.all(
                                color:
                                    myConstants.secondaryColor.withOpacity(.6),
                                width: 2,
                              )
                            : Border.all(color: Colors.white),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                        boxShadow: [
                          BoxShadow(
                            color: myConstants.primaryColor
                                .withOpacity(selected ? .3 : .15),
                            spreadRadius: 5,
                            blurRadius: 7,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          // Tanda centang muncul membesar
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: child,
                              );
                            },
                            child: Image.asset(
                              selected
                                  ? 'assets/checked.png'
                                  : 'assets/unchecked.png',
                              key: ValueKey<bool>(selected),
                              width: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 250),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: selected
                                        ? myConstants.primaryColor
                                        : Colors.black54,
                                  ),
                                  child: Text(
                                    city.city,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  city.subtitle,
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
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Tombol muncul memantul
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: FloatingActionButton(
          backgroundColor: myConstants.secondaryColor,
          child: const Icon(Icons.pin_drop),
          onPressed: () async {
            await Navigator.push(
              context,
              appRoute(const Home()),
            );

            // Kota yang ditambah dari beranda ikut tampil saat kembali
            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }
}