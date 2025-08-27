import 'package:bidblitz/pages/eliminar.dart';

import 'interfaz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AgregarProductos extends StatefulWidget {
  const AgregarProductos({super.key});

  @override
  State<AgregarProductos> createState() => _AgregarProductosState();
}

class _AgregarProductosState extends State<AgregarProductos> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _categoriaController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();

  CollectionReference _productosCollection =
      FirebaseFirestore.instance.collection('producto');
  CollectionReference _subastaCollection =
      FirebaseFirestore.instance.collection('subasta');

  void _agregarProducto() async {
    try {
      // Obtiene los valores de los controladores
      String nombre = _nombreController.text.trim();
      String descripcion = _descripcionController.text.trim();
      String categoria = _categoriaController.text.trim();
      double? precio = double.tryParse(_precioController.text.trim());

      if (nombre.isNotEmpty) {
        if (descripcion.isNotEmpty) {
          if (categoria.isNotEmpty) {
            if (precio != null) {
              if ((precio > 0) && (precio <= 9999)) {
                String resultado = precio.toStringAsFixed(2);
                precio = double.parse(resultado);
                await _productosCollection.add({
                  'nombre': nombre,
                  'descr': descripcion,
                  'categoria': categoria,
                  'estado': 'Disponible'
                });
                await _subastaCollection.add({
                  'nombre': nombre,
                  'descr': descripcion,
                  'categoria': categoria,
                  'estado': 'Disponible',
                  'puja': precio,
                });
                showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text('Éxito'),
                        content:
                            Text('El producto se ha agregado correctamente'),
                        actions: [
                          TextButton(
                              onPressed: () {
                                _nombreController.clear();
                                _descripcionController.clear();
                                _categoriaController.clear();
                                _precioController.clear();
                                FocusScope.of(context).unfocus();
                                Navigator.of(context).pop();
                              },
                              child: Text('Aceptar'))
                        ],
                      );
                    });
              } else {
                showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text('Datos Incorrectos'),
                        content: Text(
                            'Está ingresando valores menores o iguales a 0 o mayores a 9999.'),
                        actions: [
                          TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text('Aceptar'))
                        ],
                      );
                    });
                _precioController.clear();
                FocusScope.of(context).unfocus();
              }
            } else {
              showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('Datos Incorrectos'),
                      content: Text(
                          'Está ingresando valores vacíos o cadenas de caracteres.'),
                      actions: [
                        TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: Text('Aceptar'))
                      ],
                    );
                  });
              _precioController.clear();
              FocusScope.of(context).unfocus();
            }
          } else {
            mostrarDialogo("La categoría", _categoriaController);
          }
        } else {
          mostrarDialogo("La descripción", _descripcionController);
        }
      } else {
        mostrarDialogo("El nombre", _nombreController);
      }
    } catch (e) {
      print('Error al agregar el producto: $e');
    }
  }

  void mostrarDialogo(String dato, TextEditingController _controller) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('$dato no tiene ningún dato'),
            actions: [
              TextButton(
                  onPressed: () {
                    _controller.clear();
                    FocusScope.of(context).unfocus();
                    Navigator.of(context).pop();
                  },
                  child: Text('Aceptar'))
            ],
          );
        });
  }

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
                      onPressed: () {},
                      icon: Icon(
                        Icons.add,
                        color: Colors.black,
                      )),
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
      body: Padding(
        padding: EdgeInsets.only(left: 25, right: 25),
        child: Column(
          children: [
            Container(
              child: Align(
                child: Text(
                  'Agregar Producto',
                  style: TextStyle(fontSize: 25, fontFamily: 'Baloo'),
                ),
                alignment: Alignment.centerLeft,
              ),
              padding: EdgeInsets.only(top: 20, bottom: 20),
            ),
            TextField(
              controller: _nombreController,
              decoration: InputDecoration(
                  labelText: 'Nombre', border: OutlineInputBorder()),
            ),
            SizedBox(
              height: 20,
            ),
            TextField(
              controller: _descripcionController,
              decoration: InputDecoration(
                  labelText: 'Descripción', border: OutlineInputBorder()),
            ),
            SizedBox(
              height: 20,
            ),
            TextField(
              controller: _categoriaController,
              decoration: InputDecoration(
                  labelText: 'Categoría', border: OutlineInputBorder()),
            ),
            SizedBox(
              height: 20,
            ),
            TextField(
              controller: _precioController,
              decoration: InputDecoration(
                  labelText: 'Precio', border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),
            Container(
              child: ElevatedButton(
                onPressed: _agregarProducto,
                child: Text(
                  'Agregar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              width: 400,
              height: 55,
            )
          ],
        ),
      ),
    );
  }
}
