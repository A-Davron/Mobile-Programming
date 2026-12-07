import 'package:flutter/material.dart';

/// 10 · Animated list — items animate in and out (4.3, T14).
class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>(); // 5. the way into its state
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++); // 6. data first, then tell the list
    _listKey.currentState!
        .insertItem(0, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      // 7. the item is gone from _items but must stay on screen while it leaves
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(int item, Animation<double> animation,
      {bool removing = false}) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          IconButton(
            tooltip: 'Shopping list',
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingListDemo()),
            ),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      ),
      floatingActionButton:
          FloatingActionButton(onPressed: _add, child: const Icon(Icons.add)),
    );
  }
}

/// One row of the shopping list: the id keeps rows distinct while they leave.
class ShoppingItem {
  const ShoppingItem(this.id, this.name);
  final int id;
  final String name;
}

/// T14 · the shopping list from the figure.
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _controller = TextEditingController();
  final _items = <ShoppingItem>[];
  int _nextId = 1;
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, ShoppingItem(_nextId++, name)));
    _listKey.currentState!
        .insertItem(0, duration: const Duration(milliseconds: 300));
    _controller.clear();
  }

  void _removeAt(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildRow(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  /// 3. one row at a time, about 80 ms apart, not all at once.
  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty) {
      _removeAt(_items.length - 1); // last row first: no index shifting
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
    }
    _clearing = false;
  }

  Widget _buildRow(ShoppingItem item, Animation<double> animation,
      {bool removing = false}) {
    // 1. new rows slide in from the right; 2. leaving rows fade and shrink.
    final slide = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: slide,
          child: Card(
            child: ListTile(
              title: Text(item.name),
              subtitle: Text(removing ? 'removing…' : 'just added'),
              trailing: removing
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _removeAt(
                        _items.indexWhere((e) => e.id == item.id),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
          IconButton(
            tooltip: 'Same list as a grid',
            icon: const Icon(Icons.grid_view),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingGridDemo()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            // The AnimatedList always stays in the tree: taking it out would
            // throw away the state _listKey points at, and the first Add would
            // then fail on a null currentState.
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _buildRow(_items[index], animation),
                ),
                // 4. an empty list says so instead of showing rows.
                if (_items.isEmpty)
                  const Center(child: Text('Nothing to buy yet')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('${_items.length} items'),
          ),
        ],
      ),
    );
  }
}

/// T14.5 · the same screen with AnimatedGrid in two columns.
class ShoppingGridDemo extends StatefulWidget {
  const ShoppingGridDemo({super.key});

  @override
  State<ShoppingGridDemo> createState() => _ShoppingGridDemoState();
}

class _ShoppingGridDemoState extends State<ShoppingGridDemo> {
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  final _items = <ShoppingItem>[];
  int _nextId = 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, ShoppingItem(_nextId++, name)));
    _gridKey.currentState!
        .insertItem(0, duration: const Duration(milliseconds: 300));
    _controller.clear();
  }

  void _removeAt(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    _gridKey.currentState!.removeItem(
      index,
      (context, animation) => _buildCell(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  /// A grid cell cannot shrink its height, so it scales instead of SizeTransition.
  Widget _buildCell(ShoppingItem item, Animation<double> animation,
      {bool removing = false}) {
    return ScaleTransition(
      scale: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.name),
                if (!removing)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        _removeAt(_items.indexWhere((e) => e.id == item.id)),
                  )
                else
                  const Text('removing…'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping grid')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedGrid(
                  key: _gridKey,
                  initialItemCount: _items.length,
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index, animation) =>
                      _buildCell(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Nothing to buy yet')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('${_items.length} items'),
          ),
        ],
      ),
    );
  }
}
