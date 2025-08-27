import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class infProducto extends StatefulWidget {
  final String valor;
  const infProducto({Key? keys, required this.valor});

  @override
  State<infProducto> createState() => _infProductoState();
}

class _infProductoState extends State<infProducto> {
  late Stream<List<Map<String, dynamic>>> Sdatos;
  final TextEditingController _precioController = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Sdatos = getNombreProducto(widget.valor);
  }

  Stream<List<Map<String, dynamic>>> getNombreProducto(String nombre) {
    try {
      CollectionReference coleccion =
          FirebaseFirestore.instance.collection('subasta');
      return coleccion
          .where('nombre', isEqualTo: nombre)
          .snapshots()
          .map((QuerySnapshot querySnapshot) {
        List<Map<String, dynamic>> productos = [];
        for (var doc in querySnapshot.docs) {
          productos.add(doc.data() as Map<String, dynamic>);
        }
        return productos;
      });
    } catch (e) {
      print('Error: $e');
      throw e;
    }
  }

  void _actualizarDatos(double nuevoPrecio, String nombre) async {
    try {
      String resultado = nuevoPrecio.toStringAsFixed(2);
      nuevoPrecio = double.parse(resultado);
      CollectionReference coleccion =
          FirebaseFirestore.instance.collection('subasta');
      QuerySnapshot consulta =
          await coleccion.where('nombre', isEqualTo: nombre).get();
      if (consulta.docs.isNotEmpty) {
        DocumentSnapshot documento = consulta.docs.first;
        String idDoc = documento.id;
        coleccion.doc(idDoc).update({
          'puja': nuevoPrecio,
        });
      }
    } catch (e) {
      print('Error al actualizar datos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Sdatos,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List<Map<String, dynamic>> datos = snapshot.data!;
            if (datos.isNotEmpty) {
              return ListView.builder(
                itemCount: datos.length,
                itemBuilder: (context, index) {
                  if (datos[index]['nombre'] == widget.valor) {
                    return Container(
                      child: Column(children: [
                        Container(
                          child: Center(
                            child: Text(
                              capitalizeFirstLetter(datos[index]['nombre']),
                              style:
                                  TextStyle(fontFamily: 'Baloo', fontSize: 40),
                            ),
                          ),
                          margin: EdgeInsets.only(top: 25, bottom: 25),
                        ),
                        Container(
                          child: Center(
                            child: Image.asset(
                              'assets/producto.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                          height: 300,
                          color: Colors.white,
                        ),
                        Row(
                          children: [
                            Container(
                              child: Padding(
                                padding: EdgeInsets.only(left: 15),
                                child: Align(
                                  child: Text(
                                    capitalizeFirstLetter(
                                        datos[index]['estado']),
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20),
                                  ),
                                  alignment: Alignment.centerLeft,
                                ),
                              ),
                              margin: EdgeInsets.only(top: 15, left: 10),
                              color: Colors.white,
                              height: 50,
                              width: 250,
                            ),
                            Container(
                              child: Column(
                                children: [
                                  Text(
                                    ' \$ ' + datos[index]['puja'].toString(),
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2096F3)),
                                  ),
                                  Text(
                                    'Puja Actual',
                                    style: TextStyle(fontSize: 13),
                                  )
                                ],
                              ),
                              color: Colors.white,
                              height: 50,
                              margin: EdgeInsets.only(top: 15),
                              width: 125,
                            )
                          ],
                        ),
                        Container(
                          child: Padding(
                            padding: EdgeInsets.only(left: 15),
                            child: Align(
                              child: Text(
                                capitalizeFirstLetter(
                                    datos[index]['descr'].toString()),
                                style: TextStyle(fontSize: 20),
                              ),
                              alignment: Alignment.centerLeft,
                            ),
                          ),
                          margin: EdgeInsets.only(left: 10),
                          height: 100,
                          color: Colors.white,
                        ),
                        Container(
                          child: Padding(
                            padding: EdgeInsets.only(left: 15),
                            child: Align(
                              child: Text(
                                capitalizeFirstLetter(
                                    datos[index]['categoria']),
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2096F3)),
                              ),
                              alignment: Alignment.centerLeft,
                            ),
                          ),
                          margin: EdgeInsets.only(left: 10),
                          height: 50,
                          color: Colors.white,
                        ),
                        Container(
                          child: Padding(
                            padding: EdgeInsets.only(left: 20, right: 20),
                            child: Row(
                              children: [
                                Expanded(
                                    child: TextField(
                                  controller: _precioController,
                                  decoration: InputDecoration(
                                      contentPadding: EdgeInsets.only(left: 10),
                                      labelText: 'Valor',
                                      border: OutlineInputBorder()),
                                  textAlign: TextAlign.center,
                                )),
                                Padding(
                                  padding: EdgeInsets.only(left: 100),
                                  child: Container(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        double? valor = double.tryParse(
                                            _precioController.text.trim());
                                        if (valor != null) {
                                          if ((valor >
                                                  double.parse(datos[index]
                                                          ['puja']
                                                      .toString())) &&
                                              (valor <= 9999)) {
                                            _actualizarDatos(
                                                valor, datos[index]['nombre']);
                                            _precioController.clear();
                                            FocusScope.of(context).unfocus();
                                          } else {
                                            showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    title: Text(
                                                        'Datos Incorrectos'),
                                                    content: Text(
                                                        'Está ingresando valores menores a la puja o mayores a 9999.'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                          },
                                                          child:
                                                              Text('Aceptar'))
                                                    ],
                                                  );
                                                });
                                          }
                                        } else {
                                          showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  title:
                                                      Text('Datos Incorrectos'),
                                                  content: Text(
                                                      'Está ingresando valores vacíos o cadenas de caracteres'),
                                                  actions: [
                                                    TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        child: Text('Aceptar'))
                                                  ],
                                                );
                                              });
                                        }
                                      },
                                      child: Text('Pujar'),
                                      style: ButtonStyle(
                                          padding: MaterialStatePropertyAll(
                                              EdgeInsets.all(15))),
                                    ),
                                    width: 150,
                                  ),
                                )
                              ],
                            ),
                          ),
                          height: 135,
                        )
                      ]),
                      color: Color(0xFFF2F2F6),
                    );
                  } else {
                    print(widget.valor);
                  }
                },
              );
            } else {
              return Text('No hay datos disponibles.');
            }
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          } else {
            return CircularProgressIndicator();
          }
        },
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
