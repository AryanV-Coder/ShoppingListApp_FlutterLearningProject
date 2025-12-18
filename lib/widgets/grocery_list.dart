import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/widgets/new_item.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  List<GroceryItem> _groceryItemList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  void loadItems() async {
    final List<GroceryItem> loadedList = [];

    final url = Uri.https(
      "flutter-prep-49aac-default-rtdb.firebaseio.com",
      "shopping-list.json",
    );

    final response = await http.get(url);

    if (response.body == 'null'){
      setState(() {
        isLoading = false;
      });
      return;
    }

    final Map<String, dynamic> itemsList = json.decode(response.body);

    for (final item in itemsList.entries) {
      final Category category = categories.entries
          .firstWhere(
            (catItem) => catItem.value.title == item.value['category'],
          )
          .value;
      loadedList.add(
        GroceryItem(
          id: item.key,
          name: item.value['name'],
          quantity: item.value['quantity'],
          category: category,
        ),
      );
    }

    setState(() {
      _groceryItemList = loadedList;
      isLoading = false;
    });
  }

  void addNewItem() async {
    final newItem = await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItem()));

    if (newItem == null){
      return;
    }

    setState(() {
      _groceryItemList.add(newItem);
    });
  }

  void deleteItem(GroceryItem item) async {
    final index = _groceryItemList.indexOf(item);
    setState(() {
      _groceryItemList.remove(item);
    });

    final url = Uri.https(
      "flutter-prep-49aac-default-rtdb.firebaseio.com",
      "shopping-list/${item.id}.json",
    );

    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      setState(() {
        _groceryItemList.insert(index,item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = ListView.builder(
      itemCount: _groceryItemList.length,
      itemBuilder: (ctx, index) => Dismissible(
        key: ValueKey(_groceryItemList[index].id),
        child: ListTile(
          title: Text(_groceryItemList[index].name),
          leading: Container(
            width: 24,
            height: 24,
            color: _groceryItemList[index].category.color,
          ),
          trailing: Text(_groceryItemList[index].quantity.toString()),
        ),
        onDismissed: (direction) {
          deleteItem(_groceryItemList[index]);
        },
      ),
    );

    if (_groceryItemList.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "OOPS !!",
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontSize: 35,
                color: const Color.fromARGB(148, 255, 255, 255),
              ),
            ),
            SizedBox(height: 5),
            Text(
              "No items yet !",
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontSize: 20,
                color: const Color.fromARGB(148, 255, 255, 255),
              ),
            ),
            SizedBox(height: 5),
            Text(
              "Try adding some",
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                fontSize: 20,
                color: const Color.fromARGB(148, 255, 255, 255),
              ),
            ),
            SizedBox(height: 100),
          ],
        ),
      );
    }

    if (isLoading){
      content = Center(child: CircularProgressIndicator(),);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Groceries'),
        actions: [IconButton(onPressed: addNewItem, icon: Icon(Icons.add))],
      ),
      body: content,
    );
  }
}
