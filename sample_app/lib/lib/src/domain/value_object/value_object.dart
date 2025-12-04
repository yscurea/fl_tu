// import 'package:flutter/material.dart';

// MEMO:
//  ValueObjectとは、ドメイン駆動設計(DDD)における概念のひとつ
//  Value Objectは不変であることが一般的で、同じ属性を持つValue Objectは同一とみなす
//  識別子(ID)を持たず、その属性によってのみ識別されるオブジェクトのことを指す
//  逆に、IDが一致しているなら同一とみなすなら、それはエンティティとなる
//  ValueObjectの例として、住所や電話番号、DateTimeなどが考えられる

// @immutable
// class Address {
//   const Address({
//     required this.street,
//     required this.city,
//     required this.zipCode,
//   });
//   final String street;
//   final String city;
//   final String zipCode;
//   @override
//   bool operator ==(final Object other) {
//     if (identical(this, other)) return true;
//     return other is Address &&
//         other.street == street &&
//         other.city == city &&
//         other.zipCode == zipCode;
//   }
//   @override
//   int get hashCode => street.hashCode ^ city.hashCode ^ zipCode.hashCode;
// }
