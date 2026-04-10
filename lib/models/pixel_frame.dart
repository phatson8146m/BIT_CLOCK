class PixelFrame {
  String id;
  List<List<int>> pixels; // grid of color indices (0 = transparent)
  int gridWidth;
  int gridHeight;

  PixelFrame({
    required this.id,
    required this.gridWidth,
    required this.gridHeight,
    List<List<int>>? pixels,
  }) : pixels = pixels ??
            List.generate(
                gridHeight, (_) => List.filled(gridWidth, 0));

  PixelFrame copyWith({
    String? id,
    List<List<int>>? pixels,
    int? gridWidth,
    int? gridHeight,
  }) {
    return PixelFrame(
      id: id ?? this.id,
      gridWidth: gridWidth ?? this.gridWidth,
      gridHeight: gridHeight ?? this.gridHeight,
      pixels: pixels ??
          List.generate(
            this.gridHeight,
            (y) => List<int>.from(this.pixels[y]),
          ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gridWidth': gridWidth,
      'gridHeight': gridHeight,
      'pixels': pixels.map((row) => row.join(',')).toList(),
    };
  }

  factory PixelFrame.fromJson(Map<String, dynamic> json) {
    final int w = json['gridWidth'] as int;
    final int h = json['gridHeight'] as int;
    final List<dynamic> rawRows = json['pixels'] as List<dynamic>;
    final List<List<int>> parsedPixels = List.generate(h, (y) {
      if (y < rawRows.length) {
        final parts = (rawRows[y] as String).split(',');
        return List.generate(w, (x) {
          if (x < parts.length) return int.tryParse(parts[x]) ?? 0;
          return 0;
        });
      }
      return List.filled(w, 0);
    });
    return PixelFrame(
      id: json['id'] as String,
      gridWidth: w,
      gridHeight: h,
      pixels: parsedPixels,
    );
  }

  /// Returns a deep copy of the pixel grid
  List<List<int>> clonePixels() {
    return List.generate(gridHeight, (y) => List<int>.from(pixels[y]));
  }

  void clear() {
    for (int y = 0; y < gridHeight; y++) {
      for (int x = 0; x < gridWidth; x++) {
        pixels[y][x] = 0;
      }
    }
  }
}
