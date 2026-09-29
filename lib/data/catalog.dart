import 'models.g.dart';

/// The three shelves the marketplace browses by (distinct from ListingType).
enum Segment { machinery, services, supplies }

/// Ids of the machinery-for-sale root and everything under it.
Set<int> machinerySaleIds(List<Category> categories) {
  final out = <int>{};
  void collect(Category c) {
    out.add(c.id);
    for (final k in c.children ?? const <Category>[]) {
      collect(k);
    }
  }

  void find(List<Category> list) {
    for (final c in list) {
      if (c.slug == 'machinery-sale') {
        collect(c);
      } else {
        find(c.children ?? const []);
      }
    }
  }

  find(categories);
  return out;
}

/// Whether a category belongs on the given shelf.
bool categoryInSegment(Category c, Segment segment, Set<int> saleIds) => switch (segment) {
      Segment.machinery => c.type == 'rental' || saleIds.contains(c.id),
      Segment.services => c.type == 'service',
      Segment.supplies => c.type == 'goods' && !saleIds.contains(c.id),
    };

/// Every node with its root-to-node path, depth first.
List<({Category node, List<Category> path})> flattenCategories(List<Category> roots) {
  final out = <({Category node, List<Category> path})>[];
  void walk(List<Category> nodes, List<Category> path) {
    for (final n in nodes) {
      final p = [...path, n];
      out.add((node: n, path: p));
      if (n.children?.isNotEmpty ?? false) walk(n.children!, p);
    }
  }

  walk(roots, const []);
  return out;
}

/// The root-to-node path of [id], or empty.
List<Category> categoryPath(List<Category> roots, int? id) {
  if (id == null) return const [];
  for (final e in flattenCategories(roots)) {
    if (e.node.id == id) return e.path;
  }
  return const [];
}
