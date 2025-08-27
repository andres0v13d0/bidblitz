import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'agregarProductos.dart';
import 'interfaz.dart';

class EliminarProducto extends StatefulWidget {
  const EliminarProducto({super.key});

  @override
  State<EliminarProducto> createState() => _EliminarProductoState();
}

class _EliminarProductoState extends State<EliminarProducto> {
  late Stream<List<Map<String, dynamic>>> datosS;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    datosS = getProductos();
  }

  Stream<List<Map<String, dynamic>>> getProductos() {
    try {
      CollectionReference coleccion =
          FirebaseFirestore.instance.collection('producto');
      return coleccion.limit(1).snapshots().map((QuerySnapshot querySnapshot) {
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

  void _EliminarDato(String nuevoValor) async {
    try {
      CollectionReference coleccion =
          FirebaseFirestore.instance.collection('producto');

      QuerySnapshot consulta =
          await coleccion.where('nombre', isEqualTo: nuevoValor).get();

      CollectionReference coleccion2 =
          FirebaseFirestore.instance.collection('subasta');

      QuerySnapshot consulta2 =
          await coleccion2.where('nombre', isEqualTo: nuevoValor).get();

      if (consulta.docs.isNotEmpty && consulta2.docs.isNotEmpty) {
        DocumentSnapshot documento = consulta.docs.first;

        String idDocumento = documento.id;

        DocumentSnapshot documento2 = consulta2.docs.first;

        String idDocumento2 = documento2.id;

        DocumentReference doc =
            FirebaseFirestore.instance.collection('producto').doc(idDocumento);

        await doc.delete();

        DocumentReference doc2 =
            FirebaseFirestore.instance.collection('subasta').doc(idDocumento2);

        await doc2.delete();
      } else {
        print('No se encontró ningún documento con nombre igual a $nuevoValor');
      }
    } catch (e) {
      print('Error al actualizar datos: $e');
    }
  }

  bool mostrarBoton = false;

  @override
  Widget build(BuildContext context) {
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
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => interfazPrincipal()));
                    },
                    icon: Icon(
                      Icons.list,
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
                      onPressed: () {},
                      icon: Icon(
                        Icons.person,
                        color: Colors.black,
                      )),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.only(top: 25, bottom: 25, left: 75, right: 75),
            height: 250,
            child: Center(
              child: Icon(
                Icons.person,
                size: 200,
                color: Color(0xFFF2F2F6),
              ),
            ),
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: Colors.black),
          ),
          Align(
            child: Container(
              child: Text(
                'Mis productos',
                style: TextStyle(fontSize: 25, fontFamily: 'Baloo'),
              ),
              padding: EdgeInsets.only(bottom: 20, left: 20),
            ),
            alignment: Alignment.centerLeft,
          ),
          Container(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: datosS,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  List<Map<String, dynamic>> productos = snapshot.data!;
                  if (productos.isNotEmpty) {
                    return Column(children: [
                      Container(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              mostrarBoton = !mostrarBoton;
                            });
                          },
                          child: ListTile(
                            leading: Image.asset(
                              'assets/producto.png',
                              fit: BoxFit.fitHeight,
                            ),
                            title: Text(
                              productos[0]['nombre'].toUpperCase(),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                            subtitle: Text(
                                capitalizeFirstLetter(productos[0]['descr'])),
                            trailing: Visibility(
                              child: Container(
                                child: IconButton(
                                  onPressed: () {
                                    _EliminarDato(productos[0]['nombre']);
                                    print(productos[0]['nombre']);
                                  },
                                  icon: Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                color: Colors.red,
                                height: 100,
                                key: Key('IconButton'),
                              ),
                              key: Key('IconButton'),
                              visible: mostrarBoton,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            primary: Colors.white,
                            padding: EdgeInsets.all(0),
                          ),
                        ),
                        margin:
                            EdgeInsets.only(bottom: 10, right: 25, left: 10),
                        height: 100,
                        color: Colors.white,
                      ),
                    ]);
                  } else {
                    return Align(
                      child: Container(
                        child: Text(
                          'No hay productos disponibles.',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        margin: EdgeInsets.only(left: 25),
                      ),
                      alignment: Alignment.centerLeft,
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
      ),
    );
  }
}

String capitalizeFirstLetter(String text) {
  if (text == null || text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1);
}
