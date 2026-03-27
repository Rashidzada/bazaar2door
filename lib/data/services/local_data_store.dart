import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_message_model.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

class LocalDataStore {
  LocalDataStore._();

  static final LocalDataStore instance = LocalDataStore._();
  static const _databaseName = 'bazaar2door_local.db';
  static const _currentUserKey = 'bazaar2door.current_user_id';
  static const _webUsersKey = 'bazaar2door.web.users';
  static const _webProductsKey = 'bazaar2door.web.products';
  static const _webOrdersKey = 'bazaar2door.web.orders';
  static const _webMessagesKey = 'bazaar2door.web.messages';
  static const _uuid = Uuid();
  static const Map<String, String> _demoProductImageUrls = {
    'product-rice':
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?auto=format&fit=crop&q=80&w=1200',
    'product-oil':
        'https://images.unsplash.com/photo-1572102407001-5746f0227d47?auto=format&fit=crop&q=80&w=1200',
    'product-soap':
        'https://images.pexels.com/photos/6621470/pexels-photo-6621470.jpeg?auto=compress&cs=tinysrgb&fit=crop&h=1200&w=800',
    'product-detergent':
        'https://images.unsplash.com/photo-1576503276236-71dd8ad5b0b9?auto=format&fit=crop&q=80&w=1200',
    'product-tea':
        'https://images.unsplash.com/photo-1769893854321-7b0951695080?auto=format&fit=crop&q=80&w=1200',
    'product-shampoo':
        'https://images.unsplash.com/photo-1701992679059-8631c83df108?auto=format&fit=crop&q=80&w=1200',
  };
  static const List<String> _staleDemoImageTokens = [
    'photo-1642044143305-9dbf0cd68773',
    'photo-1654870124169-f5d097fde4be',
  ];

  final StreamController<Object?> _authChanges =
      StreamController<Object?>.broadcast(sync: true);
  final StreamController<Object?> _userChanges =
      StreamController<Object?>.broadcast(sync: true);
  final StreamController<Object?> _productChanges =
      StreamController<Object?>.broadcast(sync: true);
  final StreamController<Object?> _orderChanges =
      StreamController<Object?>.broadcast(sync: true);
  final StreamController<String> _chatChanges =
      StreamController<String>.broadcast(sync: true);

  Database? _db;
  Future<void>? _initFuture;
  String? _currentUserId;
  SharedPreferences? _prefs;
  List<UserModel> _webUsers = [];
  List<ProductModel> _webProducts = [];
  List<OrderModel> _webOrders = [];
  List<ChatMessageModel> _webMessages = [];

  Future<void> ensureInitialized() => _initFuture ??= _initialize();

  Future<void> _initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _currentUserId = _prefs!.getString(_currentUserKey);

    if (kIsWeb) {
      _loadWebState();
      await _seedWebDataIfNeeded();
      await _refreshWebDemoProductImages();
      if (_currentUserId != null &&
          _webUsers.every((user) => user.id != _currentUserId)) {
        await _persistCurrentUserId(null);
      }
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = kIsWeb
        ? _databaseName
        : p.join(await databaseFactory.getDatabasesPath(), _databaseName);

    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createSchema,
    );

    await _seedDemoDataIfNeeded();
    await _refreshDemoProductImages();

    if (_currentUserId != null &&
        await _getUserById(_currentUserId!) == null) {
      await _persistCurrentUserId(null);
    }
  }

  Database get _database => _db!;

  void _loadWebState() {
    _webUsers = _decodeList(_webUsersKey, UserModel.fromMap);
    _webProducts = _decodeList(_webProductsKey, ProductModel.fromMap);
    _webOrders = _decodeList(_webOrdersKey, (map) {
      final rawItems = (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
      return OrderModel.fromMap(map).copyWith(items: rawItems);
    });
    _webMessages = _decodeList(
      _webMessagesKey,
      (map) => ChatMessageModel.fromMap(map['id'] as String? ?? '', map),
    );
  }

  List<T> _decodeList<T>(
    String key,
    T Function(Map<String, dynamic> map) fromMap,
  ) {
    final raw = _prefs!.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _persistWebState() async {
    if (!kIsWeb) return;
    await _prefs!.setString(
      _webUsersKey,
      jsonEncode(_webUsers.map((user) => user.toMap()).toList()),
    );
    await _prefs!.setString(
      _webProductsKey,
      jsonEncode(_webProducts.map((product) => product.toMap()).toList()),
    );
    await _prefs!.setString(
      _webOrdersKey,
      jsonEncode(
        _webOrders
            .map((order) => {
                  ...order.toMap(),
                  'items': order.items.map((item) => item.toMap()).toList(),
                })
            .toList(),
      ),
    );
    await _prefs!.setString(
      _webMessagesKey,
      jsonEncode(
        _webMessages
            .map((message) => {
                  ...message.toMap(),
                  'isRead': message.isRead ? 1 : 0,
                })
            .toList(),
      ),
    );
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        role TEXT NOT NULL,
        created_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        description TEXT,
        image_url TEXT,
        stock_count INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        driver_uid TEXT,
        total_price REAL NOT NULL,
        status TEXT NOT NULL,
        delivery_address TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE order_items (
        id TEXT PRIMARY KEY,
        order_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price_at_time REAL NOT NULL,
        product_name TEXT,
        product_image_url TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        orderId TEXT NOT NULL,
        senderId TEXT NOT NULL,
        senderRole TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_products_category_active ON products(category, is_active)',
    );
    await db.execute(
      'CREATE INDEX idx_orders_user_created_at ON orders(user_id, created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_orders_driver_created_at ON orders(driver_uid, created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_order_items_order_id ON order_items(order_id)',
    );
    await db.execute(
      'CREATE INDEX idx_chat_messages_order_time ON chat_messages(orderId, timestamp)',
    );
  }

  String _demoProductImage(String productId) => _demoProductImageUrls[productId]!;

  bool _needsDemoImageRefresh(String? imageUrl) {
    final trimmed = imageUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return true;
    return _staleDemoImageTokens.any(trimmed.contains);
  }

  List<ProductModel> _buildDemoProducts(DateTime now) {
    return [
      ProductModel(
        id: 'product-rice',
        name: 'Premium Rice 5kg',
        category: 'groceries',
        price: 560,
        description: 'Everyday kitchen staple for family meals.',
        imageUrl: _demoProductImage('product-rice'),
        stockCount: 42,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      ProductModel(
        id: 'product-oil',
        name: 'Cooking Oil 1L',
        category: 'groceries',
        price: 340,
        description: 'Light cooking oil for daily use.',
        imageUrl: _demoProductImage('product-oil'),
        stockCount: 36,
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      ProductModel(
        id: 'product-soap',
        name: 'Soap Bar',
        category: 'personal_care',
        price: 85,
        description: 'Gentle soap bar for daily hygiene.',
        imageUrl: _demoProductImage('product-soap'),
        stockCount: 120,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      ProductModel(
        id: 'product-detergent',
        name: 'Detergent 1kg',
        category: 'cleaning',
        price: 210,
        description: 'Strong cleaning detergent for household laundry.',
        imageUrl: _demoProductImage('product-detergent'),
        stockCount: 54,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      ProductModel(
        id: 'product-tea',
        name: 'Tea Pack',
        category: 'groceries',
        price: 260,
        description: 'Everyday black tea for home use.',
        imageUrl: _demoProductImage('product-tea'),
        stockCount: 75,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      ProductModel(
        id: 'product-shampoo',
        name: 'Shampoo 400ml',
        category: 'personal_care',
        price: 420,
        description: 'Hair care shampoo for daily freshness.',
        imageUrl: _demoProductImage('product-shampoo'),
        stockCount: 27,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  Future<void> _refreshDemoProductImages() async {
    await _database.transaction((txn) async {
      for (final entry in _demoProductImageUrls.entries) {
        final rows = await txn.query(
          'products',
          columns: ['image_url'],
          where: 'id = ?',
          whereArgs: [entry.key],
          limit: 1,
        );
        if (rows.isEmpty) continue;

        final currentImageUrl = rows.first['image_url'] as String?;
        if (!_needsDemoImageRefresh(currentImageUrl)) continue;

        await txn.update(
          'products',
          {'image_url': entry.value},
          where: 'id = ?',
          whereArgs: [entry.key],
        );
        await txn.update(
          'order_items',
          {'product_image_url': entry.value},
          where: 'product_id = ?',
          whereArgs: [entry.key],
        );
      }
    });
  }

  Future<void> _refreshWebDemoProductImages() async {
    var changed = false;

    _webProducts = _webProducts.map((product) {
      final imageUrl = _demoProductImageUrls[product.id];
      if (imageUrl == null || !_needsDemoImageRefresh(product.imageUrl)) {
        return product;
      }

      changed = true;
      return product.copyWith(imageUrl: imageUrl);
    }).toList();

    _webOrders = _webOrders.map((order) {
      var orderChanged = false;
      final updatedItems = order.items.map((item) {
        final imageUrl = _demoProductImageUrls[item.productId];
        if (imageUrl == null || !_needsDemoImageRefresh(item.productImageUrl)) {
          return item;
        }

        orderChanged = true;
        return OrderItemModel(
          id: item.id,
          orderId: item.orderId,
          productId: item.productId,
          quantity: item.quantity,
          priceAtTime: item.priceAtTime,
          productName: item.productName,
          productImageUrl: imageUrl,
        );
      }).toList();

      if (!orderChanged) return order;
      changed = true;
      return order.copyWith(items: updatedItems);
    }).toList();

    if (changed) {
      await _persistWebState();
    }
  }

  Future<void> _seedDemoDataIfNeeded() async {
    final usersCount = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM users'),
        ) ??
        0;
    final productsCount = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM products'),
        ) ??
        0;
    final ordersCount = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM orders'),
        ) ??
        0;
    final messagesCount = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM chat_messages'),
        ) ??
        0;

    final now = DateTime.now();

    await _database.transaction((txn) async {
      if (usersCount == 0) {
        final demoUsers = [
          UserModel(
            id: 'demo-admin',
            name: 'Admin User',
            email: 'admin@bazaar2door.local',
            passwordHash: _hashPassword('admin123'),
            phone: '0300-0000001',
            address: 'Head Office, Karachi',
            role: 'admin',
            createdAt: now.subtract(const Duration(days: 14)),
          ),
          UserModel(
            id: 'demo-driver',
            name: 'Driver User',
            email: 'driver@bazaar2door.local',
            passwordHash: _hashPassword('driver123'),
            phone: '0300-0000002',
            address: 'Gulshan-e-Iqbal, Karachi',
            role: 'driver',
            createdAt: now.subtract(const Duration(days: 10)),
          ),
          UserModel(
            id: 'demo-customer',
            name: 'Customer User',
            email: 'customer@bazaar2door.local',
            passwordHash: _hashPassword('customer123'),
            phone: '0300-0000003',
            address: 'Clifton Block 5, Karachi',
            role: 'customer',
            createdAt: now.subtract(const Duration(days: 8)),
          ),
        ];

        for (final user in demoUsers) {
          await txn.insert(
            'users',
            user.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      if (productsCount == 0) {
        final demoProducts = _buildDemoProducts(now);

        for (final product in demoProducts) {
          await txn.insert(
            'products',
            product.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      if (ordersCount == 0) {
        final seedOrders = [
          OrderModel(
            id: 'order-processing',
            userId: 'demo-customer',
            totalPrice: 900,
            deliveryAddress: 'Clifton Block 5, Karachi',
            createdAt: now.subtract(const Duration(hours: 8)),
            items: [
              OrderItemModel(
                id: 'order-processing-item-1',
                orderId: 'order-processing',
                productId: 'product-rice',
                quantity: 1,
                priceAtTime: 560,
                productName: 'Premium Rice 5kg',
                productImageUrl: _demoProductImage('product-rice'),
              ),
              OrderItemModel(
                id: 'order-processing-item-2',
                orderId: 'order-processing',
                productId: 'product-oil',
                quantity: 1,
                priceAtTime: 340,
                productName: 'Cooking Oil 1L',
                productImageUrl: _demoProductImage('product-oil'),
              ),
            ],
          ),
          OrderModel(
            id: 'order-delivering',
            userId: 'demo-customer',
            driverUid: 'demo-driver',
            totalPrice: 470,
            status: 'Out for Delivery',
            deliveryAddress: 'Clifton Block 5, Karachi',
            createdAt: now.subtract(const Duration(hours: 3)),
            updatedAt: now.subtract(const Duration(hours: 2)),
            items: [
              OrderItemModel(
                id: 'order-delivering-item-1',
                orderId: 'order-delivering',
                productId: 'product-detergent',
                quantity: 1,
                priceAtTime: 210,
                productName: 'Detergent 1kg',
                productImageUrl: _demoProductImage('product-detergent'),
              ),
              OrderItemModel(
                id: 'order-delivering-item-2',
                orderId: 'order-delivering',
                productId: 'product-tea',
                quantity: 1,
                priceAtTime: 260,
                productName: 'Tea Pack',
                productImageUrl: _demoProductImage('product-tea'),
              ),
            ],
          ),
          OrderModel(
            id: 'order-delivered',
            userId: 'demo-customer',
            driverUid: 'demo-driver',
            totalPrice: 505,
            status: 'Delivered',
            deliveryAddress: 'Clifton Block 5, Karachi',
            createdAt: now.subtract(const Duration(days: 1, hours: 4)),
            updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
            items: [
              OrderItemModel(
                id: 'order-delivered-item-1',
                orderId: 'order-delivered',
                productId: 'product-soap',
                quantity: 1,
                priceAtTime: 85,
                productName: 'Soap Bar',
                productImageUrl: _demoProductImage('product-soap'),
              ),
              OrderItemModel(
                id: 'order-delivered-item-2',
                orderId: 'order-delivered',
                productId: 'product-shampoo',
                quantity: 1,
                priceAtTime: 420,
                productName: 'Shampoo 400ml',
                productImageUrl: _demoProductImage('product-shampoo'),
              ),
            ],
          ),
        ];

        for (final order in seedOrders) {
          await txn.insert(
            'orders',
            order.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          for (final item in order.items) {
            await txn.insert(
              'order_items',
              item.toMap(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      if (messagesCount == 0) {
        final seedMessages = [
          ChatMessageModel(
            id: 'chat-1',
            orderId: 'order-delivering',
            senderId: 'demo-customer',
            senderRole: 'customer',
            message: 'Please call when you reach the gate.',
            timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
          ),
          ChatMessageModel(
            id: 'chat-2',
            orderId: 'order-delivering',
            senderId: 'demo-driver',
            senderRole: 'driver',
            message: 'Sure, I am about 15 minutes away.',
            timestamp: now.subtract(const Duration(hours: 2, minutes: 12)),
          ),
        ];

        for (final message in seedMessages) {
          await txn.insert(
            'chat_messages',
            {
              ...message.toMap(),
              'isRead': message.isRead ? 1 : 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<void> _seedWebDataIfNeeded() async {
    if (_webUsers.isNotEmpty &&
        _webProducts.isNotEmpty &&
        _webOrders.isNotEmpty &&
        _webMessages.isNotEmpty) {
      return;
    }

    final now = DateTime.now();

    if (_webUsers.isEmpty) {
      _webUsers = [
        UserModel(
          id: 'demo-admin',
          name: 'Admin User',
          email: 'admin@bazaar2door.local',
          passwordHash: _hashPassword('admin123'),
          phone: '0300-0000001',
          address: 'Head Office, Karachi',
          role: 'admin',
          createdAt: now.subtract(const Duration(days: 14)),
        ),
        UserModel(
          id: 'demo-driver',
          name: 'Driver User',
          email: 'driver@bazaar2door.local',
          passwordHash: _hashPassword('driver123'),
          phone: '0300-0000002',
          address: 'Gulshan-e-Iqbal, Karachi',
          role: 'driver',
          createdAt: now.subtract(const Duration(days: 10)),
        ),
        UserModel(
          id: 'demo-customer',
          name: 'Customer User',
          email: 'customer@bazaar2door.local',
          passwordHash: _hashPassword('customer123'),
          phone: '0300-0000003',
          address: 'Clifton Block 5, Karachi',
          role: 'customer',
          createdAt: now.subtract(const Duration(days: 8)),
        ),
      ];
    }

    if (_webProducts.isEmpty) {
      _webProducts = _buildDemoProducts(now);
    }

    if (_webOrders.isEmpty) {
      _webOrders = [
        OrderModel(
          id: 'order-processing',
          userId: 'demo-customer',
          totalPrice: 900,
          deliveryAddress: 'Clifton Block 5, Karachi',
          createdAt: now.subtract(const Duration(hours: 8)),
          items: [
            OrderItemModel(
              id: 'order-processing-item-1',
              orderId: 'order-processing',
              productId: 'product-rice',
              quantity: 1,
              priceAtTime: 560,
              productName: 'Premium Rice 5kg',
              productImageUrl: _demoProductImage('product-rice'),
            ),
            OrderItemModel(
              id: 'order-processing-item-2',
              orderId: 'order-processing',
              productId: 'product-oil',
              quantity: 1,
              priceAtTime: 340,
              productName: 'Cooking Oil 1L',
              productImageUrl: _demoProductImage('product-oil'),
            ),
          ],
        ),
        OrderModel(
          id: 'order-delivering',
          userId: 'demo-customer',
          driverUid: 'demo-driver',
          totalPrice: 470,
          status: 'Out for Delivery',
          deliveryAddress: 'Clifton Block 5, Karachi',
          createdAt: now.subtract(const Duration(hours: 3)),
          updatedAt: now.subtract(const Duration(hours: 2)),
          items: [
            OrderItemModel(
              id: 'order-delivering-item-1',
              orderId: 'order-delivering',
              productId: 'product-detergent',
              quantity: 1,
              priceAtTime: 210,
              productName: 'Detergent 1kg',
              productImageUrl: _demoProductImage('product-detergent'),
            ),
            OrderItemModel(
              id: 'order-delivering-item-2',
              orderId: 'order-delivering',
              productId: 'product-tea',
              quantity: 1,
              priceAtTime: 260,
              productName: 'Tea Pack',
              productImageUrl: _demoProductImage('product-tea'),
            ),
          ],
        ),
        OrderModel(
          id: 'order-delivered',
          userId: 'demo-customer',
          driverUid: 'demo-driver',
          totalPrice: 505,
          status: 'Delivered',
          deliveryAddress: 'Clifton Block 5, Karachi',
          createdAt: now.subtract(const Duration(days: 1, hours: 4)),
          updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
          items: [
            OrderItemModel(
              id: 'order-delivered-item-1',
              orderId: 'order-delivered',
              productId: 'product-soap',
              quantity: 1,
              priceAtTime: 85,
              productName: 'Soap Bar',
              productImageUrl: _demoProductImage('product-soap'),
            ),
            OrderItemModel(
              id: 'order-delivered-item-2',
              orderId: 'order-delivered',
              productId: 'product-shampoo',
              quantity: 1,
              priceAtTime: 420,
              productName: 'Shampoo 400ml',
              productImageUrl: _demoProductImage('product-shampoo'),
            ),
          ],
        ),
      ];
    }

    if (_webMessages.isEmpty) {
      _webMessages = [
        ChatMessageModel(
          id: 'chat-1',
          orderId: 'order-delivering',
          senderId: 'demo-customer',
          senderRole: 'customer',
          message: 'Please call when you reach the gate.',
          timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
        ),
        ChatMessageModel(
          id: 'chat-2',
          orderId: 'order-delivering',
          senderId: 'demo-driver',
          senderRole: 'driver',
          message: 'Sure, I am about 15 minutes away.',
          timestamp: now.subtract(const Duration(hours: 2, minutes: 12)),
        ),
      ];
    }

    await _persistWebState();
  }

  Stream<T> _watch<T>(
    StreamController<Object?> controller,
    Future<T> Function() loader,
  ) async* {
    await ensureInitialized();
    yield await loader();
    yield* controller.stream.asyncMap((_) => loader());
  }

  Stream<T> _watchChat<T>(
    String orderId,
    Future<T> Function() loader,
  ) async* {
    await ensureInitialized();
    yield await loader();
    yield* _chatChanges.stream
        .where((changedOrderId) => changedOrderId == orderId)
        .asyncMap((_) => loader());
  }

  Future<UserModel?> currentUser() async {
    await ensureInitialized();
    final currentUserId = _currentUserId;
    if (currentUserId == null) return null;
    return _getUserById(currentUserId);
  }

  Stream<UserModel?> watchCurrentUser() => _watch(_authChanges, currentUser);

  Future<UserModel?> signIn(String email, String password) async {
    await ensureInitialized();
    final normalizedEmail = _normalizeEmail(email);
    final user = kIsWeb
        ? _webUsers.cast<UserModel?>().firstWhere(
            (item) => item?.email == normalizedEmail,
            orElse: () => null,
          )
        : await (() async {
            final users = await _database.query(
              'users',
              where: 'email = ?',
              whereArgs: [normalizedEmail],
              limit: 1,
            );
            if (users.isEmpty) return null;
            return UserModel.fromMap(users.first);
          })();
    if (user == null) return null;

    if (user.passwordHash != _hashPassword(password)) {
      return null;
    }

    await _persistCurrentUserId(user.id);
    return user;
  }

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    await ensureInitialized();
    final normalizedEmail = _normalizeEmail(email);
    final exists = kIsWeb
        ? _webUsers.any((user) => user.email == normalizedEmail)
        : (await _database.query(
            'users',
            columns: ['id'],
            where: 'email = ?',
            whereArgs: [normalizedEmail],
            limit: 1,
          ))
            .isNotEmpty;
    if (exists) {
      throw StateError('An account already exists for $normalizedEmail.');
    }

    final user = UserModel(
      id: _uuid.v4(),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hashPassword(password),
      phone: phone.trim().isEmpty ? null : phone.trim(),
      role: role,
      createdAt: DateTime.now(),
    );

    if (kIsWeb) {
      _webUsers = [..._webUsers, user];
      await _persistWebState();
    } else {
      await _database.insert('users', user.toMap());
    }
    await _persistCurrentUserId(user.id);
    _userChanges.add(null);
    return user;
  }

  Future<void> signOut() => _persistCurrentUserId(null);

  Future<void> sendPasswordResetEmail(String email) async {
    await ensureInitialized();
    final normalizedEmail = _normalizeEmail(email);
    final exists = kIsWeb
        ? _webUsers.any((user) => user.email == normalizedEmail)
        : (await _database.query(
            'users',
            columns: ['id'],
            where: 'email = ?',
            whereArgs: [normalizedEmail],
            limit: 1,
          ))
            .isNotEmpty;
    if (!exists) {
      throw StateError('No account found for that email address.');
    }
  }

  Future<UserModel?> getUser(String uid) async {
    await ensureInitialized();
    return _getUserById(uid);
  }

  Future<void> upsertUser(UserModel user) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webUsers.indexWhere((item) => item.id == user.id);
      if (index >= 0) {
        _webUsers[index] = user;
      } else {
        _webUsers = [..._webUsers, user];
      }
      await _persistWebState();
    } else {
      await _database.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    _userChanges.add(null);
    if (_currentUserId == user.id) {
      _authChanges.add(null);
    }
  }

  Future<UserModel?> _getUserById(String uid) async {
    if (kIsWeb) {
      return _webUsers.cast<UserModel?>().firstWhere(
            (user) => user?.id == uid,
            orElse: () => null,
          );
    }
    final rows = await _database.query(
      'users',
      where: 'id = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Stream<List<UserModel>> watchUsers() => _watch(_userChanges, _loadUsers);

  Stream<List<UserModel>> watchDrivers() => _watch(_userChanges, () async {
        final users = await _loadUsers();
        return users.where((user) => user.role == 'driver').toList();
      });

  Future<List<UserModel>> _loadUsers() async {
    if (kIsWeb) {
      final users = [..._webUsers];
      users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return users;
    }
    final rows = await _database.query('users', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(UserModel.fromMap).toList();
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webUsers.indexWhere((user) => user.id == uid);
      if (index < 0) return;
      final existing = _webUsers[index];
      _webUsers[index] = existing.copyWith(
        name: data.containsKey('name')
            ? ((data['name'] as String?)?.trim() ?? '')
            : null,
        phone: data.containsKey('phone')
            ? ((data['phone'] as String?)?.trim().isEmpty == true
                ? null
                : (data['phone'] as String?)?.trim())
            : null,
        address: data.containsKey('address')
            ? ((data['address'] as String?)?.trim().isEmpty == true
                ? null
                : (data['address'] as String?)?.trim())
            : null,
        role: data['role'] as String?,
      );
      await _persistWebState();
      _userChanges.add(null);
      if (_currentUserId == uid) {
        _authChanges.add(null);
      }
      return;
    }

    final updateData = <String, Object?>{};
    if (data.containsKey('name')) {
      updateData['name'] = (data['name'] as String?)?.trim() ?? '';
    }
    if (data.containsKey('phone')) {
      final phone = (data['phone'] as String?)?.trim();
      updateData['phone'] = phone == null || phone.isEmpty ? null : phone;
    }
    if (data.containsKey('address')) {
      final address = (data['address'] as String?)?.trim();
      updateData['address'] = address == null || address.isEmpty ? null : address;
    }
    if (data.containsKey('role')) {
      updateData['role'] = data['role'] as String?;
    }

    if (updateData.isEmpty) return;

    await _database.update(
      'users',
      updateData,
      where: 'id = ?',
      whereArgs: [uid],
    );
    _userChanges.add(null);
    if (_currentUserId == uid) {
      _authChanges.add(null);
    }
  }

  Future<void> updateRole(String uid, String role) =>
      updateUser(uid, {'role': role});

  Future<void> updateFcmToken(String uid, String token) async {
    await ensureInitialized();
    if (_currentUserId == uid) {
      _authChanges.add(null);
    }
  }

  Stream<List<ProductModel>> watchProducts({String? category}) =>
      _watch(_productChanges, () => _loadProducts(category: category, activeOnly: true));

  Stream<List<ProductModel>> watchAllProducts() =>
      _watch(_productChanges, () => _loadProducts(activeOnly: false));

  Future<List<ProductModel>> _loadProducts({
    String? category,
    required bool activeOnly,
  }) async {
    if (kIsWeb) {
      final products = _webProducts.where((product) {
        if (activeOnly && !product.isActive) return false;
        if (category != null && category != 'all' && product.category != category) {
          return false;
        }
        return true;
      }).toList();
      products.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      return products;
    }

    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (activeOnly) {
      whereParts.add('is_active = 1');
    }
    if (category != null && category != 'all') {
      whereParts.add('category = ?');
      whereArgs.add(category);
    }

    final rows = await _database.query(
      'products',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'datetime(created_at) DESC, name COLLATE NOCASE ASC',
    );

    return rows.map(ProductModel.fromMap).toList();
  }

  Future<String> addProduct(ProductModel product) async {
    await ensureInitialized();
    final created = ProductModel(
      id: product.id.isEmpty ? _uuid.v4() : product.id,
      name: product.name.trim(),
      category: product.category,
      price: product.price,
      description: product.description?.trim().isEmpty == true
          ? null
          : product.description?.trim(),
      imageUrl: product.imageUrl?.trim().isEmpty == true
          ? null
          : product.imageUrl?.trim(),
      stockCount: product.stockCount,
      isActive: product.isActive,
      createdAt: product.createdAt ?? DateTime.now(),
      synced: product.synced,
    );

    if (kIsWeb) {
      _webProducts = [..._webProducts.where((item) => item.id != created.id), created];
      await _persistWebState();
    } else {
      await _database.insert(
        'products',
        created.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    _productChanges.add(null);
    return created.id;
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webProducts.indexWhere((product) => product.id == id);
      if (index < 0) return;
      final existing = _webProducts[index];
      _webProducts[index] = existing.copyWith(
        name: data.containsKey('name')
            ? ((data['name'] as String?)?.trim() ?? '')
            : null,
        category: data['category'] as String?,
        price: (data['price'] as num?)?.toDouble(),
        description: data.containsKey('description')
            ? ((data['description'] as String?)?.trim().isEmpty == true
                ? null
                : (data['description'] as String?)?.trim())
            : null,
        imageUrl: data.containsKey('imageUrl')
            ? ((data['imageUrl'] as String?)?.trim().isEmpty == true
                ? null
                : (data['imageUrl'] as String?)?.trim())
            : null,
        stockCount: data['stockCount'] as int?,
        isActive: data['isActive'] as bool?,
      );
      await _persistWebState();
      _productChanges.add(null);
      return;
    }

    final updateData = <String, Object?>{};
    if (data.containsKey('name')) {
      updateData['name'] = (data['name'] as String?)?.trim() ?? '';
    }
    if (data.containsKey('category')) {
      updateData['category'] = data['category'] as String?;
    }
    if (data.containsKey('price')) {
      updateData['price'] = (data['price'] as num?)?.toDouble();
    }
    if (data.containsKey('description')) {
      final description = (data['description'] as String?)?.trim();
      updateData['description'] =
          description == null || description.isEmpty ? null : description;
    }
    if (data.containsKey('imageUrl')) {
      final imageUrl = (data['imageUrl'] as String?)?.trim();
      updateData['image_url'] =
          imageUrl == null || imageUrl.isEmpty ? null : imageUrl;
    }
    if (data.containsKey('stockCount')) {
      updateData['stock_count'] = data['stockCount'] as int?;
    }
    if (data.containsKey('isActive')) {
      updateData['is_active'] = (data['isActive'] as bool? ?? true) ? 1 : 0;
    }

    if (updateData.isEmpty) return;

    await _database.update(
      'products',
      updateData,
      where: 'id = ?',
      whereArgs: [id],
    );
    _productChanges.add(null);
  }

  Future<void> deleteProduct(String id) async {
    await ensureInitialized();
    if (kIsWeb) {
      _webProducts = _webProducts.where((product) => product.id != id).toList();
      await _persistWebState();
    } else {
      await _database.delete('products', where: 'id = ?', whereArgs: [id]);
    }
    _productChanges.add(null);
  }

  Future<void> seedSampleProducts() async {
    await ensureInitialized();
    if (kIsWeb) {
      if (_webProducts.isEmpty) {
        await _seedWebDataIfNeeded();
        _productChanges.add(null);
      }
      return;
    }
    final count = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM products'),
        ) ??
        0;
    if (count == 0) {
      await _seedDemoDataIfNeeded();
      _productChanges.add(null);
    }
  }

  Stream<List<OrderModel>> watchOrdersByUser(String userId) =>
      _watch(_orderChanges, () => _loadOrders(userId: userId));

  Stream<List<OrderModel>> watchOrdersByDriver(String driverUid) =>
      _watch(_orderChanges, () => _loadOrders(driverUid: driverUid));

  Stream<List<OrderModel>> watchAllOrders() =>
      _watch(_orderChanges, _loadOrders);

  Stream<OrderModel?> watchOrder(String orderId) => _watch(_orderChanges, () async {
        final orders = await _loadOrders();
        for (final order in orders) {
          if (order.id == orderId) return order;
        }
        return null;
      });

  Future<String> createOrder(OrderModel order) async {
    await ensureInitialized();
    final orderId = order.id.isEmpty ? _uuid.v4() : order.id;
    final createdItems = order.items
        .map(
          (item) => OrderItemModel(
            id: item.id.isEmpty ? _uuid.v4() : item.id,
            orderId: orderId,
            productId: item.productId,
            quantity: item.quantity,
            priceAtTime: item.priceAtTime,
            productName: item.productName,
            productImageUrl: item.productImageUrl,
          ),
        )
        .toList();
    final createdOrder = OrderModel(
      id: orderId,
      userId: order.userId,
      driverUid: order.driverUid,
      totalPrice: order.totalPrice,
      status: order.status,
      deliveryAddress: order.deliveryAddress,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      items: createdItems,
      synced: order.synced,
    );

    if (kIsWeb) {
      _webOrders = [..._webOrders, createdOrder];
      for (final item in createdItems) {
        _decreaseWebProductStock(item.productId, item.quantity);
      }
      await _persistWebState();
    } else {
      await _database.transaction((txn) async {
        await txn.insert('orders', createdOrder.toMap());
        for (final item in createdItems) {
          await txn.insert('order_items', item.toMap());
          await _decreaseProductStock(txn, item.productId, item.quantity);
        }
      });
    }

    _orderChanges.add(null);
    _productChanges.add(null);
    return orderId;
  }

  Future<void> updateStatus(String orderId, String status) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webOrders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        _webOrders[index] = _webOrders[index].copyWith(
          status: status,
          updatedAt: DateTime.now(),
        );
        await _persistWebState();
      }
    } else {
      await _database.update(
        'orders',
        {
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [orderId],
      );
    }
    _orderChanges.add(null);
  }

  Future<void> assignDriver(String orderId, String driverUid) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webOrders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        _webOrders[index] = _webOrders[index].copyWith(
          driverUid: driverUid,
          status: 'Out for Delivery',
          updatedAt: DateTime.now(),
        );
        await _persistWebState();
      }
    } else {
      await _database.update(
        'orders',
        {
          'driver_uid': driverUid,
          'status': 'Out for Delivery',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [orderId],
      );
    }
    _orderChanges.add(null);
  }

  Future<List<OrderModel>> _loadOrders({
    String? userId,
    String? driverUid,
  }) async {
    if (kIsWeb) {
      final users = {for (final user in _webUsers) user.id: user};
      final orders = _webOrders.where((order) {
        if (userId != null && order.userId != userId) return false;
        if (driverUid != null && order.driverUid != driverUid) return false;
        return true;
      }).map((order) {
        final customer = users[order.userId];
        return order.copyWith(
          items: order.items,
          customerName: customer?.name,
          customerEmail: customer?.email,
        );
      }).toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    }

    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (userId != null) {
      whereParts.add('user_id = ?');
      whereArgs.add(userId);
    }
    if (driverUid != null) {
      whereParts.add('driver_uid = ?');
      whereArgs.add(driverUid);
    }

    final rows = await _database.query(
      'orders',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'datetime(created_at) DESC',
    );

    final users = await _loadUsersByIds(
      rows.map((row) => row['user_id'] as String).toSet().toList(),
    );

    final orders = <OrderModel>[];
    for (final row in rows) {
      final baseOrder = OrderModel.fromMap(row);
      final customer = users[baseOrder.userId];
      final items = await _loadOrderItems(baseOrder.id);
      orders.add(
        baseOrder.copyWith(
          items: items,
          customerName: customer?.name,
          customerEmail: customer?.email,
        ),
      );
    }
    return orders;
  }

  Future<Map<String, UserModel>> _loadUsersByIds(List<String> userIds) async {
    if (kIsWeb) {
      return {
        for (final user in _webUsers)
          if (userIds.contains(user.id)) user.id: user,
      };
    }
    if (userIds.isEmpty) return {};
    final placeholders = List.filled(userIds.length, '?').join(',');
    final rows = await _database.query(
      'users',
      where: 'id IN ($placeholders)',
      whereArgs: userIds,
    );
    return {
      for (final row in rows) (row['id'] as String): UserModel.fromMap(row),
    };
  }

  Future<List<OrderItemModel>> _loadOrderItems(String orderId) async {
    if (kIsWeb) {
      return _webOrders
              .cast<OrderModel?>()
              .firstWhere((order) => order?.id == orderId, orElse: () => null)
              ?.items ??
          [];
    }
    final rows = await _database.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
    return rows.map(OrderItemModel.fromMap).toList();
  }

  Future<void> _decreaseProductStock(
    Transaction txn,
    String productId,
    int quantity,
  ) async {
    final rows = await txn.query(
      'products',
      columns: ['stock_count'],
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final currentStock = rows.first['stock_count'] as int? ?? 0;
    final nextStock = currentStock - quantity;
    await txn.update(
      'products',
      {'stock_count': nextStock < 0 ? 0 : nextStock},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  void _decreaseWebProductStock(String productId, int quantity) {
    final index = _webProducts.indexWhere((product) => product.id == productId);
    if (index < 0) return;
    final product = _webProducts[index];
    final nextStock = product.stockCount - quantity;
    _webProducts[index] = product.copyWith(stockCount: nextStock < 0 ? 0 : nextStock);
  }

  Stream<List<ChatMessageModel>> watchMessages(String orderId) =>
      _watchChat(orderId, () => _loadMessages(orderId));

  Future<void> sendMessage(ChatMessageModel message) async {
    await ensureInitialized();
    final savedMessage = ChatMessageModel(
      id: message.id.isEmpty ? _uuid.v4() : message.id,
      orderId: message.orderId,
      senderId: message.senderId,
      senderRole: message.senderRole,
      message: message.message.trim(),
      timestamp: message.timestamp,
      isRead: message.isRead,
    );
    if (kIsWeb) {
      _webMessages = [..._webMessages, savedMessage];
      await _persistWebState();
    } else {
      await _database.insert('chat_messages', {
        ...savedMessage.toMap(),
        'isRead': savedMessage.isRead ? 1 : 0,
      });
    }
    _chatChanges.add(savedMessage.orderId);
  }

  Future<List<ChatMessageModel>> _loadMessages(String orderId) async {
    if (kIsWeb) {
      final messages =
          _webMessages.where((message) => message.orderId == orderId).toList();
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    }
    final rows = await _database.query(
      'chat_messages',
      where: 'orderId = ?',
      whereArgs: [orderId],
      orderBy: 'timestamp ASC',
    );
    return rows
        .map((row) => ChatMessageModel.fromMap(row['id'] as String, row))
        .toList();
  }

  Future<void> markRead(String orderId, String messageId) async {
    await ensureInitialized();
    if (kIsWeb) {
      final index = _webMessages.indexWhere(
        (message) => message.id == messageId && message.orderId == orderId,
      );
      if (index >= 0) {
        final message = _webMessages[index];
        _webMessages[index] = ChatMessageModel(
          id: message.id,
          orderId: message.orderId,
          senderId: message.senderId,
          senderRole: message.senderRole,
          message: message.message,
          timestamp: message.timestamp,
          isRead: true,
        );
        await _persistWebState();
      }
    } else {
      await _database.update(
        'chat_messages',
        {'isRead': 1},
        where: 'id = ? AND orderId = ?',
        whereArgs: [messageId, orderId],
      );
    }
    _chatChanges.add(orderId);
  }

  Future<void> _persistCurrentUserId(String? userId) async {
    _currentUserId = userId;
    if (userId == null) {
      await _prefs!.remove(_currentUserKey);
    } else {
      await _prefs!.setString(_currentUserKey, userId);
    }
    _authChanges.add(null);
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();
}
