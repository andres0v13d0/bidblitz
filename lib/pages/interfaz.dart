import 'eliminar.dart';

import 'agregarProductos.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'producto.dart';
import 'package:flutter/material.dart';

class interfazPrincipal extends StatefulWidget {
  const interfazPrincipal({super.key});

  @override
  State<interfazPrincipal> createState() => _interfazPrincipalState();
}

class _interfazPrincipalState extends State<interfazPrincipal> {
  late Stream<List<Map<String, dynamic>>> datos;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    datos = getProductos();
  }

  @override
  Widget build(BuildContext context) {
    var idButon = 0;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          Center(
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 40, right: 40),
                  child: IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.list,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 40, right: 40),
                  child: IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AgregarProductos()));
                      },
                      icon: Icon(Icons.add)),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 40, right: 40),
                  child: IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => EliminarProducto()));
                      },
                      icon: Icon(Icons.person)),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Color(0xFFF2F2F6),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(
                  'Productos',
                  style: TextStyle(fontSize: 25, fontFamily: 'Baloo'),
                ),
                padding: EdgeInsets.only(top: 20, bottom: 20, left: 20),
              ),
              Container(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: datos,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      List<Map<String, dynamic>> productos = snapshot.data!;
                      if (productos.isNotEmpty) {
                        return Column(
                          children: [
                            for (var producto in productos)
                              Container(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => infProducto(
                                                valor: producto['nombre'])));
                                  },
                                  child: ListTile(
                                    leading: Image.asset(
                                      'assets/producto.png',
                                      fit: BoxFit.fitHeight,
                                    ),
                                    title: Text(
                                      producto['nombre'].toUpperCase(),
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20),
                                    ),
                                    subtitle: Text(capitalizeFirstLetter(
                                        producto['descr'])),
                                    trailing: Text(
                                      capitalizeFirstLetter(producto['estado']),
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                      primary: Colors.white,
                                      padding: EdgeInsets.all(0),
                                      onPrimary:
                                          Color.fromARGB(157, 73, 73, 73)),
                                ),
                                margin: EdgeInsets.only(
                                    bottom: 10, right: 25, left: 10),
                                height: 100,
                                color: Colors.white,
                              ),
                          ],
                        );
                      } else {
                        return Container(
                          child: Text(
                            'No hay productos disponibles.',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          margin: EdgeInsets.only(left: 25),
                        );
                      }
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else {
                      return CircularProgressIndicator();
                    }
                  },
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Stream<List<Map<String, dynamic>>> getProductos() {
    try {
      CollectionReference coleccion =
          FirebaseFirestore.instance.collection("producto");
      return coleccion.snapshots().map((QuerySnapshot querySnapshot) {
        List<Map<String, dynamic>> datos = [];
        for (var doc in querySnapshot.docs) {
          datos.add(doc.data() as Map<String, dynamic>);
        }
        return datos;
      });
    } catch (e) {
      print('Error');
      throw e;
    }
  }
}

String capitalizeFirstLetter(String text) {
  if (text == null || text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1);
}
