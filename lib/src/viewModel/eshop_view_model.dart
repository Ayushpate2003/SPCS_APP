import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/cart.dart';
import 'package:flutter_healthcare_app/src/model/medicine.dart';
import 'package:flutter_healthcare_app/src/model/medicine_type.dart';
import 'package:flutter_healthcare_app/src/model/order.dart';
import 'package:flutter_healthcare_app/src/model/orderDetails.dart';
import 'package:flutter_healthcare_app/src/model/place_order.dart';
import 'package:flutter_healthcare_app/src/model/registration_response.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class EShopViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<List<Medicine>> getAllMedicine(String medicineId, String medCompany,
      String medType, String productCategoryId) async {
    try {
      var query = _supabase.from('medicines').select();

      if (medicineId.isNotEmpty) query = query.eq('Id', medicineId);
      if (medCompany.isNotEmpty) query = query.ilike('Medicinecompany', '%$medCompany%');
      if (medType.isNotEmpty) query = query.eq('Medicinetype', medType);
      if (productCategoryId.isNotEmpty) query = query.eq('Productcategory', productCategoryId);

      final List<dynamic> data = await query;
      return data.map((model) => Medicine.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<List<MedicineType>> getAllMedicineType() async {
    try {
      final List<dynamic> data = await _supabase.from('medicine_types').select();
      return data.map((model) => MedicineType.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<List<Cart>> getCart(String userId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('cart')
          .select()
          .eq('Createdby', userId)
          .eq('Cartstatus', 'active');
      
      return data.map((model) => Cart.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<RegistrationResponse> saveCart(
      String productId,
      String productName,
      String productCategoryId,
      String productCategoryName,
      String productPrice,
      String productQnty,
      String createdBy) async {
    try {
      await _supabase.from('cart').insert({
        'Productid': productId,
        'Productname': productName,
        'Productcategoryid': productCategoryId,
        'Productcategoryname': productCategoryName,
        'Productprice': productPrice,
        'Productqnty': productQnty,
        'Createdby': createdBy,
        'Cartstatus': 'active',
      });

      return RegistrationResponse(success: true, message: 'Item added to cart');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to add to cart: $e');
    }
  }

  Future<RegistrationResponse> updateCart(
      String cartid,
      String productId,
      String productName,
      String productCategoryId,
      String productCategoryName,
      String productPrice,
      String productQnty,
      String createdBy) async {
    try {
      await _supabase
          .from('cart')
          .update({
            'Productqnty': productQnty,
          })
          .eq('Id', cartid);

      return RegistrationResponse(success: true, message: 'Cart updated');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to update cart: $e');
    }
  }

  Future<RegistrationResponse> saveOrder(PlaceOrder placeOrder) async {
    try {
      // 1. Create the Order
      double totalAmount = 0;
      for (var item in placeOrder.productList ?? []) {
        totalAmount += double.parse(item.productprice ?? '0') * double.parse(item.productqnty ?? '0');
      }

      final orderResponse = await _supabase.from('orders').insert({
        'Userid': placeOrder.userId,
        'TotalAmount': totalAmount,
        'PaymentMethod': 'Cash', // Default for now
        'Status': 'pending',
      }).select().single();

      final String orderId = orderResponse['Id'];

      // 2. Create Order Details
      final orderDetails = (placeOrder.productList ?? []).map((item) => {
        'Orderid': orderId,
        'Productid': item.productid,
        'ProductName': item.productname,
        'ProductPrice': item.productprice,
        'ProductQnty': item.productqnty,
      }).toList();

      await _supabase.from('order_details').insert(orderDetails);

      // 3. Clear Cart (or mark as ordered)
      await _supabase
          .from('cart')
          .update({'Cartstatus': 'ordered'})
          .eq('Createdby', placeOrder.userId!)
          .eq('Cartstatus', 'active');

      return RegistrationResponse(success: true, message: 'Order placed successfully');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to place order: $e');
    }
  }

  Future<RegistrationResponse> removeCartItem(String cartid) async {
    try {
      await _supabase.from('cart').delete().eq('Id', cartid);
      return RegistrationResponse(success: true, message: 'Item removed from cart');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to remove item: $e');
    }
  }

  Future<List<Order>> getAllOrder(String userId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('orders')
          .select()
          .eq('Userid', userId)
          .order('Createdat', ascending: false);
      
      return data.map((model) => Order.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<OrderDetails> getOrderDetails(String userId, String orderId) async {
    try {
      final orderData = await _supabase
          .from('orders')
          .select('*, order_details(*)')
          .eq('Id', orderId)
          .single();
      
      return OrderDetails.fromJson(orderData);
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<RegistrationResponse> deleteOrder(String orderId, String userId) async {
    try {
      await _supabase.from('orders').delete().eq('Id', orderId).eq('Userid', userId);
      return RegistrationResponse(success: true, message: 'Order deleted');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to delete order: $e');
    }
  }
}
