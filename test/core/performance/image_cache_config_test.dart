import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/performance/image_cache_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('los límites quedan por debajo de los de Flutter', () {
    final defaults = ImageCache();

    expect(ImageCacheConfig.maximumSize, lessThan(defaults.maximumSize));
    expect(
      ImageCacheConfig.maximumSizeBytes,
      lessThan(defaults.maximumSizeBytes),
    );
  });

  test('apply sin argumentos limita la caché global', () {
    ImageCacheConfig.apply();

    final cache = PaintingBinding.instance.imageCache;
    expect(cache.maximumSize, 250);
    expect(cache.maximumSizeBytes, 32 * 1024 * 1024);
  });

  test('apply acepta otra caché', () {
    final cache = ImageCache();

    ImageCacheConfig.apply(cache);

    expect(cache.maximumSize, ImageCacheConfig.maximumSize);
    expect(cache.maximumSizeBytes, ImageCacheConfig.maximumSizeBytes);
  });
}
